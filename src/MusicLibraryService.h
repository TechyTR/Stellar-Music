#pragma once

#include <QObject>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QNetworkAccessManager>
#include <QVariantList>
#include <QVariantMap>
#include <QList>
#include <QStringList>

class MusicLibraryService final : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(QString clientId READ clientId WRITE setClientId NOTIFY clientIdChanged)
    Q_PROPERTY(QStringList preferredTags READ preferredTags WRITE setPreferredTags NOTIFY preferredTagsChanged)
    Q_PROPERTY(QString libraryPath READ libraryPath CONSTANT)
    Q_PROPERTY(QVariantList searchResults READ searchResults NOTIFY searchResultsChanged)
    Q_PROPERTY(QVariantList offlineTracks READ offlineTracks NOTIFY offlineTracksChanged)
    Q_PROPERTY(QString currentTitle READ currentTitle NOTIFY currentTrackChanged)
    Q_PROPERTY(QString currentArtist READ currentArtist NOTIFY currentTrackChanged)
    Q_PROPERTY(QVariantList currentCoverColors READ currentCoverColors NOTIFY currentTrackChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(qreal volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(bool loopEnabled READ loopEnabled NOTIFY loopEnabledChanged)
    Q_PROPERTY(bool shuffleEnabled READ shuffleEnabled NOTIFY shuffleEnabledChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(int downloadedCount READ downloadedCount NOTIFY downloadProgressChanged)
    Q_PROPERTY(int downloadTarget READ downloadTarget NOTIFY downloadProgressChanged)

public:
    explicit MusicLibraryService(QObject *parent = nullptr);

    QString status() const;
    QString clientId() const;
    void setClientId(const QString &value);
    QStringList preferredTags() const;
    void setPreferredTags(const QStringList &tags);
    QString libraryPath() const;
    QVariantList searchResults() const;
    QVariantList offlineTracks() const;
    QString currentTitle() const;
    QString currentArtist() const;
    QVariantList currentCoverColors() const;
    bool playing() const;
    qreal volume() const;
    void setVolume(qreal value);
    qint64 position() const;
    qint64 duration() const;
    bool loopEnabled() const;
    bool shuffleEnabled() const;
    bool busy() const;
    int downloadedCount() const;
    int downloadTarget() const;

    Q_INVOKABLE void search(const QString &query, const QStringList &tags);
    Q_INVOKABLE void prepareOfflinePack(const QStringList &tags, int trackCount);
    Q_INVOKABLE void downloadTrack(const QVariantMap &track);
    Q_INVOKABLE void playTrack(const QVariantMap &track);
    Q_INVOKABLE void playTrackFromList(const QVariantMap &track, const QVariantList &playlist);
    Q_INVOKABLE void togglePlayback();
    Q_INVOKABLE void seekTo(qint64 position);
    Q_INVOKABLE void nextTrack();
    Q_INVOKABLE void previousTrack();
    Q_INVOKABLE void toggleLoop();
    Q_INVOKABLE void toggleShuffle();
    Q_INVOKABLE void refreshOfflineLibrary();
    Q_INVOKABLE void setApplicationIcon(const QString &style);

signals:
    void statusChanged();
    void clientIdChanged();
    void preferredTagsChanged();
    void searchResultsChanged();
    void offlineTracksChanged();
    void currentTrackChanged();
    void playingChanged();
    void volumeChanged();
    void positionChanged();
    void durationChanged();
    void loopEnabledChanged();
    void shuffleEnabledChanged();
    void busyChanged();
    void downloadProgressChanged();

private:
    void requestCatalog(const QString &query, const QStringList &tags,
                        bool preparePack, int limit);
    void requestNextPackTag();
    void handlePackTagFailure(const QString &message);
    void buildPackDownloadQueue();
    void cacheArtwork(const QVariantMap &track);
    void updateCoverPalette(const QVariantMap &track);
    void startNextDownload();
    void finishDownloadQueue();
    bool isDownloaded(const QString &trackId) const;
    bool saveManifest() const;
    void loadManifest();
    void setStatus(const QString &message);
    void setBusy(bool value);

    QNetworkAccessManager m_network;
    QMediaPlayer m_player;
    QAudioOutput m_audioOutput;

    QString m_status;
    QString m_clientId;
    QStringList m_preferredTags;
    QString m_libraryPath;
    QString m_currentTitle;
    QString m_currentArtist;
    QVariantList m_currentCoverColors;

    QVariantList m_searchResults;
    QVariantList m_offlineTracks;
    QList<QVariantMap> m_downloadQueue;
    QVariantList m_packCandidates;
    QStringList m_packTags;
    int m_packTagIndex = 0;
    QVariantMap m_activeTrack;
    QVariantList m_playbackQueue;
    int m_currentTrackIndex = -1;
    bool m_loopEnabled = false;
    bool m_shuffleEnabled = false;
    qreal m_volume = 0.72;

    bool m_busy = false;
    bool m_preparingPack = false;
    int m_downloadTarget = 0;
    int m_downloadedCount = 0;
    qint64 m_packBytes = 0;
};
