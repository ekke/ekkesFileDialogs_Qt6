// (c) 2026 Ekkehard Gentz (ekke) - Independent - Rosenheim Germany
// Qt Champion 2016 | 2024
// @ekkescorner.bsky.social
// @ekkescorner (X - aka Twitter)
// @ekke (Qt Discord Server)
// LinkedIn: http://linkedin.com/in/ekkehard/
// GitHub: https://github.com/ekke
// Qt6 blog: https://ekkesapps.wordpress.com/

// requires Qt 6.12.1+
// see also /COPYRIGHT and /LICENSE

#include "applicationui.hpp"

#include <QtQml>
#include <QGuiApplication>

#include <QFile>
#include <QDir>

#include <QDebug>

#include <QDesktopServices>

const QString IMAGE_DATA_FILE = "/qt-logo.png";
const QString IMAGE_ASSETS_FILE_PATH = ":/data_assets/qt-logo.png";

const QString JPEG_DATA_FILE = "/crete.jpg";
const QString JPEG_ASSETS_FILE_PATH = ":/data_assets/crete.jpg";

const QString DOCX_DATA_FILE = "/test.docx";
const QString DOCX_ASSETS_FILE_PATH = ":/data_assets/test.docx";

const QString PDF_DATA_FILE = "/share_file.pdf";
const QString PDF_ASSETS_FILE_PATH = ":/data_assets/share_file.pdf";

ApplicationUI::ApplicationUI(QObject *parent) : QObject(parent), mFileHelper(new FileHelper(this))
{
    // this is a demo application where we deal with an Image (png), JPEG, Docx, PDF as examples
    // These assets are delivered as qrc:/ resources at /data_assets
    // to start the tests as first we must copy these test files from assets into APP DATA
    // so we can start simulating HowTo save files from inside your APP DATA to other APPs on Android/iOS
    // in a real life app you'll have your own workflows
    // I made copyAssetsToAPPData() INVOKABLE to be able to reset to origin files
    copyAssetsToAPPData();
}

void ApplicationUI::addContextProperty(QQmlContext *context)
{
    // ApplicationUI*
    context->setContextProperty("myApp", this);
    context->setContextProperty("fileHelper", mFileHelper);
}

void ApplicationUI::copyAssetsToAPPData() {
    // Android: HomeLocation works, iOS: not writable - so I'm using always QStandardPaths::AppDataLocation
    // Android: AppDataLocation works out of the box, iOS you must create the DIR first !!
    QString appDataRoot = QStandardPaths::standardLocations(QStandardPaths::AppDataLocation).value(0);
    qDebug() << "QStandardPaths::AppDataLocation: " << appDataRoot;

#if defined (Q_OS_IOS)
    if (!QDir(appDataRoot).exists()) {
        if (QDir("").mkpath(appDataRoot)) {
            qDebug() << "Created app data directory. " << appDataRoot;
        } else {
            qWarning() << "Failed to create app data directory. " << appDataRoot;
            return;
        }
    }
#endif
    // as next we create a /my_files subdirectory to store our example files from assets
    mAppDataFilesPath = appDataRoot.append("/my_files");
    if (!QDir(mAppDataFilesPath).exists()) {
        if (QDir("").mkpath(mAppDataFilesPath)) {
            qDebug() << "Created app data /files directory. " << mAppDataFilesPath;
        } else {
            qWarning() << "Failed to create app data /files directory. " << mAppDataFilesPath;
            return;
        }
    }

    // provide the path with examples to filehelper
    mFileHelper->setAppDataFilesPath(mAppDataFilesPath);

    // now copy files from assets to APP DATA /my_files
    // if not existing
    // in real-world app you would download files from a server or so
    if(!QFile::exists(mAppDataFilesPath+IMAGE_DATA_FILE)) {
        bool copied = copyAssetFile(IMAGE_ASSETS_FILE_PATH, mAppDataFilesPath+IMAGE_DATA_FILE);
        if(!copied) {
            return;
        }
        qDebug() << "copied the Image (PNG) from Assets to APP DATA";
    }
    if(!QFile::exists(mAppDataFilesPath+JPEG_DATA_FILE)) {
        bool copied = copyAssetFile(JPEG_ASSETS_FILE_PATH, mAppDataFilesPath+JPEG_DATA_FILE);
        if(!copied) {
            return;
        }
        qDebug() << "copied the Image (JPEG) from Assets to APP DATA";
    }
    if(!QFile::exists(mAppDataFilesPath+DOCX_DATA_FILE)) {
        bool copied = copyAssetFile(DOCX_ASSETS_FILE_PATH, mAppDataFilesPath+DOCX_DATA_FILE);
        if(!copied) {
            return;
        }
        qDebug() << "copied the Document (DOCX) from Assets to APP DATA";
    }
    if(!QFile::exists(mAppDataFilesPath+PDF_DATA_FILE)) {
        bool copied = copyAssetFile(PDF_ASSETS_FILE_PATH, mAppDataFilesPath+PDF_DATA_FILE);
        if(!copied) {
            return;
        }
        qDebug() << "copied the PDF from Assets to APP DATA";
    }

    // now create the working dir if not exists
#if defined (Q_OS_IOS)
    QString docLocationRoot = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation).value(0);
    qDebug() << "iOS: QStandardPaths::DocumentsLocation: " << docLocationRoot;
#elif defined(Q_OS_ANDROID)
    QString docLocationRoot = QStandardPaths::standardLocations(QStandardPaths::AppDataLocation).value(0);
    qDebug() << "Android: QStandardPaths::AppDataLocation: " << docLocationRoot;
#else
    QString docLocationRoot = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation).value(0);
#endif

}

bool ApplicationUI::copyAssetFile(const QString sourceFilePath, const QString destinationFilePath) {
    if (QFile::exists(destinationFilePath))
    {
        bool removed = QFile::remove(destinationFilePath);
        if(!removed) {
            qWarning() << "Failed to remove " << destinationFilePath;
            return false;
        }
    }
    bool copied = QFile::copy(sourceFilePath, destinationFilePath);
    if(!copied) {
        qWarning() << "Failed to copy " << sourceFilePath << " to " << destinationFilePath;
        return false;
    }
    // because files are copied from assets it's a good idea to set r/w permissions
    bool permissionsSet = QFile(destinationFilePath).setPermissions(QFileDevice::ReadUser | QFileDevice::WriteUser);
    if(!permissionsSet) {
        qDebug() << "cannot set Permissions to read / write settings for " << destinationFilePath;
        return false;
    }
    return true;
}

#ifdef Q_OS_ANDROID
// see QTBUG 143911
// without this, the NavigationBar won't be colorized
Q_DECLARE_JNI_CLASS(Window, "android/view/Window")
void ApplicationUI::disableNavigationBarScrim()
{
    using namespace QtJniTypes;
    using namespace QNativeInterface;

    auto *androidApp = qGuiApp->nativeInterface<QAndroidApplication>();
    androidApp->runOnAndroidMainThread([=]() {
        auto window = androidApp->context().callMethod<Window>("getWindow");
        window.callMethod("setNavigationBarContrastEnforced", false);
    });
}
#endif