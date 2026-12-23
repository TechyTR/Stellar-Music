#include "MusicLibraryService.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QIODevice>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>
#include <QUrlQuery>
#include <QVariantMap>

namespace {
constexpr auto kJamendoTracksUrl = "https://api.jamendo.com/v3.0/tracks/";
constexpr auto kJamendoTrackFileUrl = "https://api.jamendo.com/v3.0/tracks/file/";
constexpr qint64 kMaxSingleFileBytes = 80LL * 1024LL * 1024LL;

QString safeFileStem(const QString &value)
{
    QString result = value;
    result.replace(QRegularExpression(QStringLiteral("[^A-Za-z0-9._-]+")), QStringLiteral("_"));
    result = result.trimmed();
    while (result.startsWith('.'))
        result.remove(0, 1);
    return result.isEmpty() ? QStringLiteral("track") : result.left(72);
}
}

MusicLibraryService::MusicLibraryService(QObject *parent)
    : QObject(parent)
{
    QCoreApplication::setOrganizationName(QStringLiteral("TechyTR"));
    QCoreApplication::setApplicationName(QStringLiteral("Stellar Music"));

    QSettings settings;
    m_clientId = settings.value(QStringLiteral("music/jamendoClientId")).toString();

    m_libraryPath = QDir(QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation))
                        .filePath(QStringLiteral("OfflineLibrary"));
    QDir().mkpath(m_libraryPath);

    m_audioOutput.setVolume(0.72);
    m_player.setAudioOutput(&m_audioOutput);

    connect(&m_player, &QMediaPlayer::playbackStateChanged, this, [this]() {
        emit playingChanged();
    });

    connect(&m_player, &QMediaPlayer::errorOccurred, this,
            [this](QMediaPlayer::Error, const QString &errorString) {
        setStatus(QStringLiteral("Oynatma hatası: %1").arg(errorString));
    });

    loadManifest();
    setStatus(m_offlineTracks.isEmpty()
                  ? QStringLiteral("Çevrimdışı kütüphane henüz boş.")
                  : QStringLiteral("%1 parça çevrimdışı hazır.").arg(m_offlineTracks.size()));
}

QString MusicLibraryService::status() const { return m_status; }
QString MusicLibraryService::clientId() const { return m_clientId; }
QString MusicLibraryService::libraryPath() const { return m_libraryPath; }
QVariantList MusicLibraryService::searchResults() const { return m_searchResults; }
QVariantList MusicLibraryService::offlineTracks() const { return m_offlineTracks; }
QString MusicLibraryService::currentTitle() const { return m_currentTitle; }
QString MusicLibraryService::currentArtist() const { return m_currentArtist; }
bool MusicLibraryService::playing() const
{
    return m_player.playbackState() == QMediaPlayer::PlayingState;
}
bool MusicLibraryService::busy() const { return m_busy; }
int MusicLibraryService::downloadedCount() const { return m_downloadedCount; }
int MusicLibraryService::downloadTarget() const { return m_downloadTarget; }

void MusicLibraryService::setClientId(const QString &value)
{
    const QString trimmed = value.trimmed();
    if (m_clientId == trimmed)
        return;

    m_clientId = trimmed;
    QSettings settings;
    settings.setValue(QStringLiteral("music/jamendoClientId"), m_clientId);
    emit clientIdChanged();
}

void MusicLibraryService::setStatus(const QString &message)
{
    if (m_status == message)
        return;
    m_status = message;
    emit statusChanged();
}

void MusicLibraryService::setBusy(bool value)
{
    if (m_busy == value)
        return;
    m_busy = value;
    emit busyChanged();
}

void MusicLibraryService::search(const QString &query, const QStringList &tags)
{
    requestCatalog(query, tags, false, 60);
}

void MusicLibraryService::prepareOfflinePack(const QStringList &tags, int trackCount)
{
    if (tags.isEmpty()) {
        setStatus(QStringLiteral("Önce en az bir müzik tarzı seç."));
        return;
    }

    const int boundedCount = qBound(1, trackCount, 80);
    m_downloadTarget = boundedCount;
    m_downloadedCount = 0;
    m_packBytes = 0;
    requestCatalog(QString(), tags, true, 200);
}

void MusicLibraryService::requestCatalog(const QString &query, const QStringList &tags,
                                         bool preparePack, int limit)
{
    if (m_clientId.trimmed().isEmpty()) {
        setStatus(QStringLiteral("Jamendo Client ID gerekli. Ayarlar bölümüne ekleyebilirsin."));
        return;
    }
    if (m_busy) {
        setStatus(QStringLiteral("Başka bir müzik işlemi devam ediyor."));
        return;
    }

    m_preparingPack = preparePack;
    m_downloadQueue.clear();
    setBusy(true);
    setStatus(QStringLiteral("Açık lisanslı müzik kataloğu aranıyor…"));

    QUrl url(QString::fromLatin1(kJamendoTracksUrl));
    QUrlQuery parameters;
    parameters.addQueryItem(QStringLiteral("client_id"), m_clientId);
    parameters.addQueryItem(QStringLiteral("format"), QStringLiteral("json"));
    parameters.addQueryItem(QStringLiteral("limit"), QString::number(qBound(1, limit, 200)));
    parameters.addQueryItem(QStringLiteral("audioformat"), QStringLiteral("mp32"));
    parameters.addQueryItem(QStringLiteral("audiodlformat"), QStringLiteral("mp32"));
    parameters.addQueryItem(QStringLiteral("include"), QStringLiteral("licenses musicinfo"));
    parameters.addQueryItem(QStringLiteral("type"), QStringLiteral("single albumtrack"));

    if (!query.trimmed().isEmpty())
        parameters.addQueryItem(QStringLiteral("search"), query.trimmed());
    if (!tags.isEmpty())
        parameters.addQueryItem(QStringLiteral("fuzzytags"), tags.join(QLatin1Char(' ')));

    url.setQuery(parameters);

    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("StellarMusic/0.2 (open-source music discovery)"));
    QNetworkReply *reply = m_network.get(request);

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        const QByteArray payload = reply->readAll();
        const auto networkError = reply->error();
        const QString networkMessage = reply->errorString();
        reply->deleteLater();

        if (networkError != QNetworkReply::NoError) {
            setBusy(false);
            m_preparingPack = false;
            setStatus(QStringLiteral("Müzik kataloğuna ulaşılamadı: %1").arg(networkMessage));
            return;
        }

        const QJsonDocument document = QJsonDocument::fromJson(payload);
        if (!document.isObject()) {
            setBusy(false);
            m_preparingPack = false;
            setStatus(QStringLiteral("Müzik kataloğundan geçersiz yanıt alındı."));
            return;
        }

        const QJsonObject response = document.object();
        const QJsonObject headers = response.value(QStringLiteral("headers")).toObject();
        if (headers.value(QStringLiteral("status")).toString() != QStringLiteral("success")) {
            setBusy(false);
            m_preparingPack = false;
            setStatus(headers.value(QStringLiteral("error_message")).toString(
                QStringLiteral("Müzik kataloğu isteği başarısız.")));
            return;
        }

        QVariantList found;
        const QJsonArray results = response.value(QStringLiteral("results")).toArray();
        for (const QJsonValue &value : results) {
            const QJsonObject item = value.toObject();
            QVariantMap track;
            track.insert(QStringLiteral("id"), item.value(QStringLiteral("id")).toString());
            track.insert(QStringLiteral("title"), item.value(QStringLiteral("name")).toString());
            track.insert(QStringLiteral("artist"), item.value(QStringLiteral("artist_name")).toString());
            track.insert(QStringLiteral("album"), item.value(QStringLiteral("album_name")).toString());
            track.insert(QStringLiteral("duration"), item.value(QStringLiteral("duration")).toInt());
            track.insert(QStringLiteral("coverUrl"), item.value(QStringLiteral("album_image")).toString());
            track.insert(QStringLiteral("streamUrl"), item.value(QStringLiteral("audio")).toString());
            const QString downloadUrl = item.value(QStringLiteral("audiodownload")).toString();
            const QString licenseUrl = item.value(QStringLiteral("license_ccurl")).toString();
            const bool hasCreativeCommonsLicense =
                licenseUrl.startsWith(QStringLiteral("https://creativecommons.org/licenses/"))
                || licenseUrl.startsWith(QStringLiteral("http://creativecommons.org/licenses/"));

            track.insert(QStringLiteral("downloadUrl"), downloadUrl);
            track.insert(QStringLiteral("downloadAllowed"),
                          item.value(QStringLiteral("audiodownload_allowed")).toBool()
                              && !downloadUrl.isEmpty()
                              && hasCreativeCommonsLicense);
            track.insert(QStringLiteral("licenseUrl"), licenseUrl);
            track.insert(QStringLiteral("shareUrl"), item.value(QStringLiteral("shareurl")).toString());
            track.insert(QStringLiteral("source"), QStringLiteral("Jamendo"));
            track.insert(QStringLiteral("downloaded"), isDownloaded(track.value(QStringLiteral("id")).toString()));
            found.append(track);
        }

        m_searchResults = found;
        emit searchResultsChanged();

        if (!m_preparingPack) {
            setBusy(false);
            setStatus(QStringLiteral("%1 parça bulundu. İndirme izni olan parçalar çevrimdışı kaydedilebilir.")
                          .arg(found.size()));
            return;
        }

        for (const QVariant &value : found) {
            const QVariantMap track = value.toMap();
            const QString id = track.value(QStringLiteral("id")).toString();
            if (!track.value(QStringLiteral("downloadAllowed")).toBool() || isDownloaded(id))
                continue;
            m_downloadQueue.append(track);
            if (m_downloadQueue.size() >= m_downloadTarget)
                break;
        }

        if (m_downloadQueue.isEmpty()) {
            finishDownloadQueue();
            setStatus(QStringLiteral("Bu seçimlerde indirilebilir yeni parça bulunamadı."));
            return;
        }

        startNextDownload();
    });
}

void MusicLibraryService::downloadTrack(const QVariantMap &track)
{
    if (m_busy) {
        setStatus(QStringLiteral("Başka bir müzik işlemi devam ediyor."));
        return;
    }
    if (m_clientId.trimmed().isEmpty()) {
        setStatus(QStringLiteral("İndirme için Jamendo Client ID gerekli."));
        return;
    }
    if (!track.value(QStringLiteral("downloadAllowed")).toBool()) {
        setStatus(QStringLiteral("Bu parça için sanatçı indirmeye izin vermemiş."));
        return;
    }

    const QString id = track.value(QStringLiteral("id")).toString();
    if (id.isEmpty() || isDownloaded(id)) {
        setStatus(QStringLiteral("Bu parça zaten çevrimdışı arşivinde."));
        return;
    }

    m_downloadQueue = {track};
    m_downloadTarget = 1;
    m_downloadedCount = 0;
    m_packBytes = 0;
    m_preparingPack = true;
    setBusy(true);
    startNextDownload();
}

void MusicLibraryService::startNextDownload()
{
    if (m_downloadQueue.isEmpty()) {
        finishDownloadQueue();
        return;
    }

    m_activeTrack = m_downloadQueue.takeFirst();
    const QString id = m_activeTrack.value(QStringLiteral("id")).toString();

    QUrl url(QString::fromLatin1(kJamendoTrackFileUrl));
    QUrlQuery parameters;
    parameters.addQueryItem(QStringLiteral("client_id"), m_clientId);
    parameters.addQueryItem(QStringLiteral("id"), id);
    parameters.addQueryItem(QStringLiteral("audioformat"), QStringLiteral("mp32"));
    parameters.addQueryItem(QStringLiteral("action"), QStringLiteral("download"));
    url.setQuery(parameters);

    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                         QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("StellarMusic/0.2 (open-source music discovery)"));

    setStatus(QStringLiteral("İndiriliyor: %1 — %2")
                  .arg(m_activeTrack.value(QStringLiteral("artist")).toString(),
                       m_activeTrack.value(QStringLiteral("title")).toString()));

    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::downloadProgress, this,
            [this](qint64 received, qint64 total) {
        if (total > 0) {
            setStatus(QStringLiteral("Parça indiriliyor… %1 MB / %2 MB")
                          .arg(received / 1048576.0, 0, 'f', 1)
                          .arg(total / 1048576.0, 0, 'f', 1));
        }
    });

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        const QByteArray bytes = reply->readAll();
        const auto networkError = reply->error();
        const QString networkMessage = reply->errorString();
        reply->deleteLater();

        if (networkError != QNetworkReply::NoError || bytes.isEmpty()) {
            setStatus(QStringLiteral("Parça indirilemedi: %1").arg(networkMessage));
            startNextDownload();
            return;
        }

        if (bytes.size() > kMaxSingleFileBytes
            || m_packBytes + bytes.size() > m_maxPackBytes) {
            m_downloadQueue.clear();
            setStatus(QStringLiteral("Çevrimdışı paket 512 MB sınırına ulaştı."));
            finishDownloadQueue();
            return;
        }

        const QString id = m_activeTrack.value(QStringLiteral("id")).toString();
        const QString title = safeFileStem(m_activeTrack.value(QStringLiteral("title")).toString());
        const QString filePath = QDir(m_libraryPath).filePath(id + QStringLiteral("_") + title
                                                               + QStringLiteral(".mp3"));
        QSaveFile output(filePath);
        if (!output.open(QIODevice::WriteOnly) || output.write(bytes) != bytes.size()
            || !output.commit()) {
            setStatus(QStringLiteral("İndirilen parça diske kaydedilemedi."));
            startNextDownload();
            return;
        }

        QVariantMap stored = m_activeTrack;
        stored.insert(QStringLiteral("filePath"), filePath);
        stored.insert(QStringLiteral("downloaded"), true);
        stored.insert(QStringLiteral("fileSize"), bytes.size());
        m_offlineTracks.append(stored);
        m_packBytes += bytes.size();
        ++m_downloadedCount;

        saveManifest();

        for (qsizetype index = 0; index < m_searchResults.size(); ++index) {
            QVariantMap result = m_searchResults.at(index).toMap();
            if (result.value(QStringLiteral("id")).toString() == id) {
                result.insert(QStringLiteral("downloaded"), true);
                m_searchResults[index] = result;
            }
        }

        emit searchResultsChanged();
        emit offlineTracksChanged();
        emit downloadProgressChanged();

        startNextDownload();
    });
}

void MusicLibraryService::finishDownloadQueue()
{
    m_downloadQueue.clear();
    m_preparingPack = false;
    setBusy(false);

    if (m_downloadedCount > 0) {
        setStatus(QStringLiteral("%1 parça çevrimdışı arşive kaydedildi.")
                      .arg(m_downloadedCount));
    }
    emit downloadProgressChanged();
}

bool MusicLibraryService::isDownloaded(const QString &trackId) const
{
    for (const QVariant &value : m_offlineTracks) {
        if (value.toMap().value(QStringLiteral("id")).toString() == trackId)
            return true;
    }
    return false;
}

bool MusicLibraryService::saveManifest() const
{
    QJsonArray entries;
    for (const QVariant &value : m_offlineTracks)
        entries.append(QJsonObject::fromVariantMap(value.toMap()));

    QSaveFile file(QDir(m_libraryPath).filePath(QStringLiteral("library.json")));
    if (!file.open(QIODevice::WriteOnly))
        return false;

    file.write(QJsonDocument(entries).toJson(QJsonDocument::Indented));
    return file.commit();
}

void MusicLibraryService::loadManifest()
{
    m_offlineTracks.clear();
    const QString manifestPath = QDir(m_libraryPath).filePath(QStringLiteral("library.json"));
    QFile file(manifestPath);
    if (!file.open(QIODevice::ReadOnly))
        return;

    const QJsonDocument document = QJsonDocument::fromJson(file.readAll());
    for (const QJsonValue &value : document.array()) {
        QVariantMap track = value.toObject().toVariantMap();
        const QString path = track.value(QStringLiteral("filePath")).toString();
        if (QFileInfo::exists(path))
            m_offlineTracks.append(track);
    }
}

void MusicLibraryService::refreshOfflineLibrary()
{
    loadManifest();
    emit offlineTracksChanged();
    setStatus(QStringLiteral("%1 çevrimdışı parça hazır.").arg(m_offlineTracks.size()));
}

void MusicLibraryService::playTrack(const QVariantMap &track)
{
    const QString path = track.value(QStringLiteral("filePath")).toString();
    QUrl source;

    if (!path.isEmpty() && QFileInfo::exists(path)) {
        source = QUrl::fromLocalFile(path);
    } else {
        const QString streamUrl = track.value(QStringLiteral("streamUrl")).toString();
        if (streamUrl.isEmpty()) {
            setStatus(QStringLiteral("Bu parçanın dinlenebilir bir kaynağı yok."));
            return;
        }
        source = QUrl(streamUrl);
    }

    m_currentTitle = track.value(QStringLiteral("title")).toString();
    m_currentArtist = track.value(QStringLiteral("artist")).toString();
    emit currentTrackChanged();

    m_player.setSource(source);
    m_player.play();
    setStatus(QStringLiteral("Çalınıyor: %1").arg(m_currentTitle));
}

void MusicLibraryService::togglePlayback()
{
    if (m_player.playbackState() == QMediaPlayer::PlayingState)
        m_player.pause();
    else if (!m_player.source().isEmpty())
        m_player.play();
}
