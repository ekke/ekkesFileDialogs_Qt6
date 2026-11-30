// (c) 2026 Ekkehard Gentz (ekke) @ekkescorner
// my blog about Qt for mobile: http://ekkes-apps.org
// see also /COPYRIGHT and /LICENSE

#ifndef APPLICATIONUI_HPP
#define APPLICATIONUI_HPP

#include <QObject>

#include <QtQml>
#include "cpp/filehelper.hpp"

class ApplicationUI : public QObject
{
    Q_OBJECT

public:
     ApplicationUI(QObject *parent = 0);

     void addContextProperty(QQmlContext* context);

#ifdef Q_OS_ANDROID
     void disableNavigationBarScrim();
#endif

     Q_INVOKABLE
     void copyAssetsToAPPData();

     Q_INVOKABLE
     QString filePathDocumentsLocation(const int requestId);

     Q_INVOKABLE
     QString filePathDesktopServicesDocumentsLocation(const int requestId);

     Q_INVOKABLE
     bool deleteFromDocumentsLocation(const int requestId);

     Q_INVOKABLE
     bool updateFileFromDocumentsLocation(const int requestId);

    Q_INVOKABLE
     void openUrl(const int requestId);


signals:
     void noDocumentsWorkLocation();

public slots:
#if defined(Q_OS_ANDROID)
     void onApplicationStateChanged(Qt::ApplicationState applicationState);
#endif

private:
     FileHelper* mFileHelper;
     bool mPendingIntentsChecked;

     QString mAppDataFilesPath;
     QString mDocumentsWorkPath;
     QString mDesktopServicesPath;

     bool copyAssetFile(const QString sourceFilePath, const QString destinationFilePath);
};

#endif // APPLICATIONUI_HPP
