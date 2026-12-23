#include <QCoreApplication>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlPropertyMap>
#include <QQuickStyle>
#include <QUrl>
#include <QIcon>

#include "MusicLibraryService.h"

int main(int argc, char *argv[])
{
    // ETAP 23 desktops use X11; avoid a stale/invalid Wayland platform override.
    const QByteArray requestedPlatform = qgetenv("QT_QPA_PLATFORM").trimmed();
    if (requestedPlatform.isEmpty() || requestedPlatform.contains(' ') || requestedPlatform.contains('\t'))
        qputenv("QT_QPA_PLATFORM", "xcb");

    QGuiApplication app(argc, argv);

    QGuiApplication::setApplicationName(QStringLiteral("Stellar Music"));
    QGuiApplication::setApplicationVersion(QStringLiteral("1.2.1"));
    QGuiApplication::setOrganizationName(QStringLiteral("TechyTR"));
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/qt/qml/StellarMusic/Assets/Icon.png")));

    QQuickStyle::setStyle(QStringLiteral("Basic"));

    MusicLibraryService musicService;
    QQmlPropertyMap qmlDiagnostics;
    qmlDiagnostics.insert(QStringLiteral("lastError"), QStringLiteral(""));
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("musicService"), &musicService);
    engine.rootContext()->setContextProperty(QStringLiteral("qmlDiagnostics"), &qmlDiagnostics);

    QObject::connect(
        &engine,
        &QQmlEngine::warnings,
        &app,
        [&qmlDiagnostics](const QList<QQmlError> &warnings) {
            QStringList messages;
            for (const QQmlError &warning : warnings)
                messages.append(warning.toString());
            if (!messages.isEmpty())
                qmlDiagnostics.insert(QStringLiteral("lastError"), messages.join(QLatin1Char('\n')));
        }
    );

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
