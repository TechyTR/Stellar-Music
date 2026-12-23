#include <QCoreApplication>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>
#include <QIcon>

#include "MusicLibraryService.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QGuiApplication::setApplicationName(QStringLiteral("Stellar Music"));
    QGuiApplication::setApplicationVersion(QStringLiteral("1.2.0"));
    QGuiApplication::setOrganizationName(QStringLiteral("TechyTR"));
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/qt/qml/StellarMusic/Assets/Icon.png")));

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    MusicLibraryService musicService;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("musicService"), &musicService);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(EXIT_FAILURE); },
        Qt::QueuedConnection
    );

    engine.addImportPath(QStringLiteral("qrc:/qt/qml"));
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/StellarMusic/Main.qml")));

    return app.exec();
}
