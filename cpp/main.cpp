// (c) 2026 Ekkehard Gentz (ekke) @ekkescorner
// my blog about Qt for mobile: http://ekkes-apps.org
// see also /COPYRIGHT and /LICENSE

#include <QGuiApplication>
#include <QQmlApplicationEngine>

#include <QQmlContext>

#include <QQuickStyle>

#include "applicationui.hpp"

int main(int argc, char *argv[])
{
    QQuickStyle::setStyle("Material");
    QGuiApplication app(argc, argv);

    app.setOrganizationName("ekkes-corner");
    app.setOrganizationDomain("org.ekkescorner.example.filedialogs");

    ApplicationUI appui;

    QQmlApplicationEngine engine;

    // from QML we have access to ApplicationUI as myApp
    QQmlContext* context = engine.rootContext();
    // context properties
    appui.addContextProperty(context);

#ifdef Q_OS_ANDROID
    void disableNavigationBarScrim();
#endif

#if defined(Q_OS_ANDROID)
    QObject::connect(&app, &QGuiApplication::applicationStateChanged, &appui, &ApplicationUI::onApplicationStateChanged );
#endif
    engine.load(QUrl(QLatin1String("qrc:/qml/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
