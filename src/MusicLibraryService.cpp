#include "MusicLibraryService.h"

#include <QCoreApplication>
#include <QGuiApplication>
#include <QIcon>
#include <QFont>
#include <QLinearGradient>
#include <QPainter>
#include <QPixmap>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QIODevice>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkReply>
#include <QImage>
#include <QColor>
#include <QFileInfo>
#include <QNetworkRequest>
#include <QRegularExpression>
#include <QRandomGenerator>
#include <QSaveFile>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>
#include <QUrlQuery>
#include <QVariantMap>
#include <utility>

namespace {
constexpr auto kJamendoTracksUrl = "https://api.jamendo.com/v3.0/tracks/";
constexpr auto kJamendoTrackFileUrl = "https://api.jamendo.com/v3.0/tracks/file/";
constexpr qint64 kMaxSingleFileBytes = 80LL * 1024LL * 1024LL;
constexpr qint64 kMaxPackBytes = 512LL * 1024LL * 1024LL;

QString safeFileStem(const QString &value)
{
    QString result = value;
    result.replace(QRegularExpression(QStringLiteral("[^A-Za-z0-9._-]+")), QStringLiteral("_"));
    result = result.trimmed();
    while (result.startsWith('.'))
        result.remove(0, 1);
    return result.isEmpty() ? QStringLiteral("track") : result.left(72);
}

bool isCreativeCommonsUrl(const QString &url)
{
    return url.startsWith(QStringLiteral("https://creativecommons.org/licenses/"))
        || url.startsWith(QStringLiteral("http://creativecommons.org/licenses/"));
}

QString creativeCommonsLabel(const QString &url)
{
    const QStringList parts = QUrl(url).path().split(QLatin1Char('/'), Qt::SkipEmptyParts);
    if (parts.size() >= 3 && parts.at(0) == QStringLiteral("licenses"))
        return QStringLiteral("CC %1 %2").arg(parts.at(1).toUpper(), parts.at(2));
    if (isCreativeCommonsUrl(url))
        return QStringLiteral("Creative Commons");
    return url.isEmpty() ? QStringLiteral("Lisans bilgisi yok")
                         : QStringLiteral("Jamendo Pro / özel lisans");
}
}

MusicLibraryService::MusicLibraryService(QObject *parent)
    : QObject(parent)
{
    QCoreApplication::setOrganizationName(QStringLiteral("TechyTR"));
    QCoreApplication::setApplicationName(QStringLiteral("Stellar Music"));

    QSettings settings;
    m_clientId = settings.value(QStringLiteral("music/jamendoClientId")).toString();
    m_preferredTags = settings.value(QStringLiteral("music/preferredTags"),
                                     QStringList{QStringLiteral("electronic"),
                                                 QStringLiteral("ambient")}).toStringList();
    if (m_preferredTags.isEmpty())
        m_preferredTags = {QStringLiteral("electronic"), QStringLiteral("ambient")};

    m_libraryPath = QDir(QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation))
                        .filePath(QStringLiteral("OfflineLibrary"));
    QDir().mkpath(m_libraryPath);

    m_volume = qBound<qreal>(0.0, settings.value(QStringLiteral("music/volume"), 0.72).toReal(), 1.0);
    m_audioOutput.setVolume(m_volume);
    m_player.setAudioOutput(&m_audioOutput);

    connect(&m_player, &QMediaPlayer::playbackStateChanged, this, [this]() {
        emit playingChanged();
    });
    connect(&m_player, &QMediaPlayer::positionChanged, this, [this](qint64) {
        emit positionChanged();
    });
    connect(&m_player, &QMediaPlayer::durationChanged, this, [this](qint64) {
        emit durationChanged();
    });
    connect(&m_player, &QMediaPlayer::mediaStatusChanged, this,
            [this](QMediaPlayer::MediaStatus status) {
        if (status != QMediaPlayer::EndOfMedia)
            return;
        if (m_loopEnabled) {
            m_player.setPosition(0);
        } else if (m_playbackQueue.size() > 1) {
            nextTrack();
        }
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
QVariantList MusicLibraryService::currentCoverColors() const { return m_currentCoverColors; }
bool MusicLibraryService::playing() const
{
    return m_player.playbackState() == QMediaPlayer::PlayingState;
}
qreal MusicLibraryService::volume() const { return m_volume; }

void MusicLibraryService::setVolume(qreal value)
{
    const qreal bounded = qBound<qreal>(0.0, value, 1.0);
    if (qFuzzyCompare(m_volume + 1.0, bounded + 1.0))
        return;
    m_volume = bounded;
    m_audioOutput.setVolume(m_volume);
    QSettings settings;
    settings.setValue(QStringLiteral("music/volume"), m_volume);
    emit volumeChanged();
}
qint64 MusicLibraryService::position() const { return m_player.position(); }
qint64 MusicLibraryService::duration() const { return m_player.duration(); }
bool MusicLibraryService::loopEnabled() const { return m_loopEnabled; }
bool MusicLibraryService::shuffleEnabled() const { return m_shuffleEnabled; }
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

QStringList MusicLibraryService::preferredTags() const
{
    return m_preferredTags;
}

void MusicLibraryService::setPreferredTags(const QStringList &tags)
{
    QStringList cleaned;
    for (const QString &tag : tags) {
        const QString value = tag.trimmed().toLower();
        if (!value.isEmpty() && !cleaned.contains(value))
            cleaned.append(value);
    }
    if (cleaned.isEmpty())
        return;
    if (m_preferredTags == cleaned)
        return;

    m_preferredTags = cleaned;
    QSettings settings;
    settings.setValue(QStringLiteral("music/preferredTags"), m_preferredTags);
    emit preferredTagsChanged();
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
    if (m_busy) {
        setStatus(QStringLiteral("Başka bir müzik işlemi devam ediyor."));
        return;
    }

    QStringList selectedTags;
    for (const QString &tag : tags) {
        const QString cleaned = tag.trimmed().toLower();
        if (!cleaned.isEmpty() && !selectedTags.contains(cleaned))
            selectedTags.append(cleaned);
    }

    if (selectedTags.isEmpty()) {
        setStatus(QStringLiteral("Önce en az bir müzik tarzı seç."));
        return;
    }

    setPreferredTags(selectedTags);
    m_packTags = selectedTags;
    if (m_clientId.trimmed().isEmpty()) {
        setStatus(QStringLiteral("Jamendo Client ID gerekli. Ayarlar bölümüne ekleyebilirsin."));
        return;
    }

    m_downloadTarget = qBound(1, trackCount, 80);
    m_downloadedCount = 0;
    m_packBytes = 0;
    m_packTagIndex = 0;
    m_packCandidates.clear();
    m_downloadQueue.clear();

    setBusy(true);
    requestNextPackTag();
}

void MusicLibraryService::requestNextPackTag()
{
    if (m_packTagIndex >= m_packTags.size()) {
        buildPackDownloadQueue();
        return;
    }

    const QString tag = m_packTags.at(m_packTagIndex);
    setStatus(QStringLiteral("%1 türünde açık lisanslı müzik aranıyor…").arg(tag));
    requestCatalog(QString(), {tag}, true, 200);
}

void MusicLibraryService::handlePackTagFailure(const QString &message)
{
    if (m_packTagIndex + 1 < m_packTags.size()) {
        ++m_packTagIndex;
        setBusy(false);
        requestNextPackTag();
        return;
    }

    if (!m_packCandidates.isEmpty()) {
        setStatus(QStringLiteral("Bazı türler aranamadı; bulunan parçalarla paket hazırlanıyor."));
        buildPackDownloadQueue();
        return;
    }

    m_preparingPack = false;
    setBusy(false);
    setStatus(message);
}

void MusicLibraryService::requestCatalog(const QString &query, const QStringList &tags,
                                         bool preparePack, int limit)
{
    if (m_clientId.trimmed().isEmpty()) {
        setStatus(QStringLiteral("Jamendo Client ID gerekli. Ayarlar bölümüne ekleyebilirsin."));
        return;
    }
    if (m_busy && !preparePack) {
        setStatus(QStringLiteral("Başka bir müzik işlemi devam ediyor."));
        return;
    }

    m_preparingPack = preparePack;
    if (!preparePack)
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
    parameters.addQueryItem(QStringLiteral("imagesize"), QStringLiteral("300"));
    parameters.addQueryItem(QStringLiteral("include"), QStringLiteral("licenses musicinfo"));
    parameters.addQueryItem(QStringLiteral("type"), QStringLiteral("single albumtrack"));

    if (!query.trimmed().isEmpty())
        parameters.addQueryItem(QStringLiteral("search"), query.trimmed());
    if (!tags.isEmpty())
        parameters.addQueryItem(QStringLiteral("fuzzytags"), tags.join(QLatin1Char(' ')));
    if (preparePack) {
        parameters.addQueryItem(QStringLiteral("groupby"), QStringLiteral("artist_id"));
    }

    url.setQuery(parameters);

    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("StellarMusic/1.0.0 (open-source music discovery)"));
    QNetworkReply *reply = m_network.get(request);

    connect(reply, &QNetworkReply::finished, this, [this, reply, tags]() {
        const QByteArray payload = reply->readAll();
        const auto networkError = reply->error();
        const QString networkMessage = reply->errorString();
        reply->deleteLater();

        if (networkError != QNetworkReply::NoError) {
            if (m_preparingPack) {
                handlePackTagFailure(QStringLiteral("Müzik kataloğuna ulaşılamadı: %1")
                                         .arg(networkMessage));
            } else {
                setBusy(false);
                setStatus(QStringLiteral("Müzik kataloğuna ulaşılamadı: %1").arg(networkMessage));
            }
            return;
        }

        const QJsonDocument document = QJsonDocument::fromJson(payload);
        if (!document.isObject()) {
            if (m_preparingPack) {
                handlePackTagFailure(QStringLiteral("Müzik kataloğundan geçersiz yanıt alındı."));
            } else {
                setBusy(false);
                setStatus(QStringLiteral("Müzik kataloğundan geçersiz yanıt alındı."));
            }
            return;
        }

        const QJsonObject response = document.object();
        const QJsonObject headers = response.value(QStringLiteral("headers")).toObject();
        if (headers.value(QStringLiteral("status")).toString() != QStringLiteral("success")) {
            const QString error = headers.value(QStringLiteral("error_message")).toString(
                QStringLiteral("Müzik kataloğu isteği başarısız."));
            if (m_preparingPack)
                handlePackTagFailure(error);
            else {
                setBusy(false);
                setStatus(error);
            }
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

            QString coverUrl = item.value(QStringLiteral("album_image")).toString();
            if (coverUrl.isEmpty())
                coverUrl = item.value(QStringLiteral("image")).toString();
            track.insert(QStringLiteral("coverUrl"), coverUrl);
            track.insert(QStringLiteral("coverSource"), coverUrl);

            track.insert(QStringLiteral("streamUrl"), item.value(QStringLiteral("audio")).toString());
            const QString downloadUrl = item.value(QStringLiteral("audiodownload")).toString();
            const QString licenseUrl = item.value(QStringLiteral("license_ccurl")).toString();
            const bool hasCreativeCommonsLicense = isCreativeCommonsUrl(licenseUrl);

            track.insert(QStringLiteral("downloadUrl"), downloadUrl);
            track.insert(QStringLiteral("downloadAllowed"),
                          item.value(QStringLiteral("audiodownload_allowed")).toBool()
                              && !downloadUrl.isEmpty()
                              && hasCreativeCommonsLicense);
            track.insert(QStringLiteral("licenseUrl"), licenseUrl);
            track.insert(QStringLiteral("licenseLabel"), creativeCommonsLabel(licenseUrl));
            track.insert(QStringLiteral("shareUrl"), item.value(QStringLiteral("shareurl")).toString());
            track.insert(QStringLiteral("source"), QStringLiteral("Jamendo"));
            track.insert(QStringLiteral("downloaded"),
                          isDownloaded(track.value(QStringLiteral("id")).toString()));
            if (m_preparingPack)
                track.insert(QStringLiteral("matchedTag"), tags.value(0));
            found.append(track);
        }

        if (!m_preparingPack) {
            m_searchResults = found;
            emit searchResultsChanged();
            setBusy(false);
            setStatus(QStringLiteral("%1 parça bulundu. İndirme izni olan parçalar çevrimdışı kaydedilebilir.")
                          .arg(found.size()));
            return;
        }

        for (const QVariant &value : found) {
            const QVariantMap track = value.toMap();
            const QString id = track.value(QStringLiteral("id")).toString();
            if (id.isEmpty())
                continue;

            bool alreadyAdded = false;
            for (const QVariant &candidate : std::as_const(m_packCandidates)) {
                if (candidate.toMap().value(QStringLiteral("id")).toString() == id) {
                    alreadyAdded = true;
                    break;
                }
            }
            if (!alreadyAdded)
                m_packCandidates.append(track);
        }

        if (m_packTagIndex + 1 < m_packTags.size()) {
            ++m_packTagIndex;
            setBusy(false);
            requestNextPackTag();
            return;
        }

        buildPackDownloadQueue();
    });
}

void MusicLibraryService::buildPackDownloadQueue()
{
    QHash<QString, QList<QVariantMap>> candidatesByTag;
    for (const QVariant &value : std::as_const(m_packCandidates)) {
        const QVariantMap track = value.toMap();
        if (!track.value(QStringLiteral("downloadAllowed")).toBool())
            continue;
        if (isDownloaded(track.value(QStringLiteral("id")).toString()))
            continue;

        const QString tag = track.value(QStringLiteral("matchedTag")).toString();
        candidatesByTag[tag].append(track);
    }

    m_downloadQueue.clear();
    int round = 0;
    bool addedInRound = true;

    while (m_downloadQueue.size() < m_downloadTarget && addedInRound) {
        addedInRound = false;
        for (const QString &tag : std::as_const(m_packTags)) {
            const QList<QVariantMap> tracks = candidatesByTag.value(tag);
            if (round >= tracks.size())
                continue;

            m_downloadQueue.append(tracks.at(round));
            addedInRound = true;
            if (m_downloadQueue.size() >= m_downloadTarget)
                break;
        }
        ++round;
    }

    m_searchResults = m_packCandidates;
    emit searchResultsChanged();

    if (m_downloadQueue.isEmpty()) {
        m_preparingPack = false;
        setBusy(false);
        setStatus(QStringLiteral("Seçtiğin türlerde yeni indirilebilir parça bulunamadı."));
        return;
    }

    setStatus(QStringLiteral("%1 türden %2 parçalık dengeli paket indiriliyor…")
                  .arg(m_packTags.size())
                  .arg(m_downloadQueue.size()));
    startNextDownload();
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

    m_packTags.clear();
    m_packCandidates.clear();
    m_downloadQueue = {track};
    m_downloadTarget = 1;
    m_downloadedCount = 0;
    m_packBytes = 0;
    m_preparingPack = true;
    setBusy(true);
    startNextDownload();
}

void MusicLibraryService::cacheArtwork(const QVariantMap &track)
{
    const QUrl imageUrl(track.value(QStringLiteral("coverUrl")).toString());
    if (imageUrl.scheme() != QStringLiteral("https")
        || imageUrl.host() != QStringLiteral("usercontent.jamendo.com")) {
        return;
    }

    QNetworkRequest request(imageUrl);
    request.setHeader(QNetworkRequest::UserAgentHeader,
                      QStringLiteral("StellarMusic/0.2 (open-source music discovery)"));

    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::downloadProgress, this,
            [reply](qint64 received, qint64) {
        if (received > 8LL * 1024LL * 1024LL)
            reply->abort();
    });

    connect(reply, &QNetworkReply::finished, this, [this, reply, track]() {
        const QByteArray bytes = reply->readAll();
        const auto networkError = reply->error();
        reply->deleteLater();

        if (networkError != QNetworkReply::NoError || bytes.isEmpty()
            || bytes.size() > 8LL * 1024LL * 1024LL) {
            return;
        }

        const QString trackId = track.value(QStringLiteral("id")).toString();
        if (trackId.isEmpty())
            return;

        const QString coverFileName = trackId + QStringLiteral("_cover.jpg");
        const QString coverPath = QDir(m_libraryPath).filePath(coverFileName);
        QSaveFile imageFile(coverPath);
        if (!imageFile.open(QIODevice::WriteOnly)
            || imageFile.write(bytes) != bytes.size()
            || !imageFile.commit()) {
            return;
        }

        for (qsizetype index = 0; index < m_offlineTracks.size(); ++index) {
            QVariantMap stored = m_offlineTracks.at(index).toMap();
            if (stored.value(QStringLiteral("id")).toString() != trackId)
                continue;
            stored.insert(QStringLiteral("coverFileName"), coverFileName);
            stored.insert(QStringLiteral("coverPath"), coverPath);
            stored.insert(QStringLiteral("coverSource"), QUrl::fromLocalFile(coverPath).toString());
            m_offlineTracks[index] = stored;
            break;
        }

        for (qsizetype index = 0; index < m_searchResults.size(); ++index) {
            QVariantMap result = m_searchResults.at(index).toMap();
            if (result.value(QStringLiteral("id")).toString() != trackId)
                continue;
            result.insert(QStringLiteral("coverFileName"), coverFileName);
            result.insert(QStringLiteral("coverPath"), coverPath);
            result.insert(QStringLiteral("coverSource"), QUrl::fromLocalFile(coverPath).toString());
            m_searchResults[index] = result;
            break;
        }

        saveManifest();
        emit offlineTracksChanged();
        emit searchResultsChanged();
    });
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
            || m_packBytes + bytes.size() > kMaxPackBytes) {
            m_downloadQueue.clear();
            setStatus(QStringLiteral("Çevrimdışı paket 512 MB sınırına ulaştı."));
            finishDownloadQueue();
            return;
        }

        const QString trackId = m_activeTrack.value(QStringLiteral("id")).toString();
        const QString title = safeFileStem(m_activeTrack.value(QStringLiteral("title")).toString());
        const QString filePath = QDir(m_libraryPath).filePath(trackId + QStringLiteral("_") + title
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
        stored.insert(QStringLiteral("fileName"), QFileInfo(filePath).fileName());
        stored.insert(QStringLiteral("downloaded"), true);
        stored.insert(QStringLiteral("fileSize"), bytes.size());
        m_offlineTracks.append(stored);
        cacheArtwork(stored);
        m_packBytes += bytes.size();
        ++m_downloadedCount;

        if (!saveManifest())
            setStatus(QStringLiteral("Parça kaydedildi ancak kütüphane listesi yazılamadı."));

        for (qsizetype index = 0; index < m_searchResults.size(); ++index) {
            QVariantMap result = m_searchResults.at(index).toMap();
            if (result.value(QStringLiteral("id")).toString() == trackId) {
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
    for (const QVariant &value : m_offlineTracks) {
        QVariantMap portableTrack = value.toMap();
        portableTrack.remove(QStringLiteral("filePath"));
        portableTrack.remove(QStringLiteral("coverPath"));
        portableTrack.remove(QStringLiteral("coverSource"));
        entries.append(QJsonObject::fromVariantMap(portableTrack));
    }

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
    if (!document.isArray())
        return;

    for (const QJsonValue &value : document.array()) {
        QVariantMap track = value.toObject().toVariantMap();
        const QString fileName = track.value(QStringLiteral("fileName")).toString();
        QString path;

        if (!fileName.isEmpty() && QFileInfo(fileName).fileName() == fileName) {
            path = QDir(m_libraryPath).filePath(fileName);
        } else {
            // Backward compatibility with manifests written by early 0.2 builds.
            path = track.value(QStringLiteral("filePath")).toString();
        }

        if (!QFileInfo::exists(path))
            continue;

        track.insert(QStringLiteral("filePath"), path);
        if (fileName.isEmpty())
            track.insert(QStringLiteral("fileName"), QFileInfo(path).fileName());

        const QString coverFileName = track.value(QStringLiteral("coverFileName")).toString();
        const QString coverPath = QDir(m_libraryPath).filePath(coverFileName);
        if (!coverFileName.isEmpty() && QFileInfo::exists(coverPath)) {
            track.insert(QStringLiteral("coverPath"), coverPath);
            track.insert(QStringLiteral("coverSource"), QUrl::fromLocalFile(coverPath).toString());
        } else {
            track.insert(QStringLiteral("coverSource"), track.value(QStringLiteral("coverUrl")).toString());
        }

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

    const QString trackId = track.value(QStringLiteral("id")).toString();
    const QString trackPath = track.value(QStringLiteral("filePath")).toString();
    m_currentTrackIndex = -1;
    for (qsizetype i = 0; i < m_playbackQueue.size(); ++i) {
        const QVariantMap candidate = m_playbackQueue.at(i).toMap();
        if ((!trackId.isEmpty() && candidate.value(QStringLiteral("id")).toString() == trackId)
            || (!trackPath.isEmpty() && candidate.value(QStringLiteral("filePath")).toString() == trackPath)) {
            m_currentTrackIndex = static_cast<int>(i);
            break;
        }
    }
    if (m_currentTrackIndex < 0 && !m_offlineTracks.isEmpty()) {
        m_playbackQueue = m_offlineTracks;
        for (qsizetype i = 0; i < m_playbackQueue.size(); ++i) {
            const QVariantMap candidate = m_playbackQueue.at(i).toMap();
            if ((!trackId.isEmpty() && candidate.value(QStringLiteral("id")).toString() == trackId)
                || (!trackPath.isEmpty() && candidate.value(QStringLiteral("filePath")).toString() == trackPath)) {
                m_currentTrackIndex = static_cast<int>(i);
                break;
            }
        }
    }
    m_activeTrack = track;
    m_currentTitle = track.value(QStringLiteral("title")).toString();
    m_currentArtist = track.value(QStringLiteral("artist")).toString();
    updateCoverPalette(track);
    emit currentTrackChanged();

    m_player.setSource(source);
    m_player.play();
    setStatus(QStringLiteral("Çalınıyor: %1").arg(m_currentTitle));
}


void MusicLibraryService::updateCoverPalette(const QVariantMap &track)
{
    const QString trackId = track.value(QStringLiteral("id")).toString();
    const QString sourceText = track.value(QStringLiteral("coverSource")).toString().isEmpty()
        ? track.value(QStringLiteral("coverUrl")).toString()
        : track.value(QStringLiteral("coverSource")).toString();
    m_currentCoverColors.clear();

    auto applyImage = [this, trackId](const QImage &sourceImage) {
        if (sourceImage.isNull() || m_activeTrack.value(QStringLiteral("id")).toString() != trackId)
            return;
        const QImage image = sourceImage.convertToFormat(QImage::Format_RGB32).scaled(
            96, 96, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
        const qreal positions[] = {0.12, 0.32, 0.50, 0.68, 0.88};
        for (qreal x : positions) {
            const int px = qBound(0, qRound(x * (image.width() - 1)), image.width() - 1);
            m_currentCoverColors.append(image.pixelColor(px, image.height() / 2));
        }
        emit currentTrackChanged();
    };

    if (sourceText.isEmpty()) {
        emit currentTrackChanged();
        return;
    }

    const QUrl source(sourceText);
    if (source.isLocalFile()) {
        applyImage(QImage(source.toLocalFile()));
        return;
    }
    if (source.scheme() != QStringLiteral("https")
        || source.host() != QStringLiteral("usercontent.jamendo.com")) {
        emit currentTrackChanged();
        return;
    }

    QNetworkRequest request(source);
    request.setHeader(QNetworkRequest::UserAgentHeader, QStringLiteral("StellarMusic/1.1"));
    QNetworkReply *reply = m_network.get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply, applyImage]() {
        const QByteArray bytes = reply->readAll();
        if (reply->error() == QNetworkReply::NoError) {
            QImage image;
            image.loadFromData(bytes);
            applyImage(image);
        }
        reply->deleteLater();
    });
}

void MusicLibraryService::togglePlayback()
{
    if (m_player.playbackState() == QMediaPlayer::PlayingState)
        m_player.pause();
    else if (!m_player.source().isEmpty())
        m_player.play();
}

void MusicLibraryService::playTrackFromList(const QVariantMap &track, const QVariantList &playlist)
{
    m_playbackQueue = playlist;
    playTrack(track);
}

void MusicLibraryService::seekTo(qint64 position)
{
    if (m_player.duration() > 0)
        m_player.setPosition(qBound<qint64>(0, position, m_player.duration()));
}

void MusicLibraryService::nextTrack()
{
    if (m_playbackQueue.isEmpty())
        return;
    const int count = static_cast<int>(m_playbackQueue.size());
    int next = m_currentTrackIndex < 0 ? 0 : (m_currentTrackIndex + 1) % count;
    if (m_shuffleEnabled && count > 1) {
        if (m_currentTrackIndex >= 0 && m_currentTrackIndex < count) {
            next = QRandomGenerator::global()->bounded(count - 1);
            if (next >= m_currentTrackIndex)
                ++next;
        } else {
            next = QRandomGenerator::global()->bounded(count);
        }
    }
    playTrack(m_playbackQueue.at(next).toMap());
}

void MusicLibraryService::previousTrack()
{
    if (m_playbackQueue.isEmpty())
        return;
    const int previous = m_currentTrackIndex < 0
        ? 0 : (m_currentTrackIndex + m_playbackQueue.size() - 1) % m_playbackQueue.size();
    playTrack(m_playbackQueue.at(previous).toMap());
}

void MusicLibraryService::toggleLoop()
{
    m_loopEnabled = !m_loopEnabled;
    m_player.setLoops(m_loopEnabled ? QMediaPlayer::Infinite : QMediaPlayer::Once);
    emit loopEnabledChanged();
}

void MusicLibraryService::toggleShuffle()
{
    m_shuffleEnabled = !m_shuffleEnabled;
    emit shuffleEnabledChanged();
}

void MusicLibraryService::setApplicationIcon(const QString &style)
{
    QPixmap pixmap(128, 128);
    pixmap.fill(Qt::transparent);

    QPainter painter(&pixmap);
    painter.setRenderHint(QPainter::Antialiasing, true);
    painter.setPen(Qt::NoPen);
    painter.setBrush(QColor(QStringLiteral("#101A18")));
    painter.drawRoundedRect(QRectF(3, 3, 122, 122), 30, 30);

    QLinearGradient gradient(16, 16, 112, 112);
    gradient.setColorAt(0.0, QColor(QStringLiteral("#8BE0AA")));
    gradient.setColorAt(1.0, QColor(QStringLiteral("#245B43")));
    painter.setBrush(gradient);
    painter.drawEllipse(QRectF(17, 17, 94, 94));

    QString glyph = QStringLiteral("✳");
    if (style == QStringLiteral("Orbit"))
        glyph = QStringLiteral("◉");
    else if (style == QStringLiteral("Comet"))
        glyph = QStringLiteral("☄");
    else if (style == QStringLiteral("Wave"))
        glyph = QStringLiteral("≋");

    painter.setPen(QColor(QStringLiteral("#F4FFF7")));
    QFont font;
    font.setPixelSize(68);
    font.setBold(true);
    painter.setFont(font);
    painter.drawText(QRectF(17, 17, 94, 94), Qt::AlignCenter, glyph);
    painter.end();

    QGuiApplication::setWindowIcon(QIcon(pixmap));
}
