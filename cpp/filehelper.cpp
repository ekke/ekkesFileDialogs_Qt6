// (c) 2026 Ekkehard Gentz (ekke) - Independent - Rosenheim Germany
// Qt Champion 2016 | 2024
// @ekkescorner.bsky.social
// @ekkescorner (X - aka Twitter)
// @ekke (Qt Discord Server)
// LinkedIn: http://linkedin.com/in/ekkehard/
// GitHub: https://github.com/ekke
// Qt6 blog: https://ekkesapps.wordpress.com/

// requires Qt 6.12.1+

#include "filehelper.hpp"

#include <QQmlFile>
#include <QFile>
#include <QFileInfo>
#include <QDir>
#include <QStandardPaths>
#include <QMimeDatabase>
#include <QMimeType>
#include <QDebug>

FileHelper::FileHelper(QObject *parent) : QObject(parent) {}

void FileHelper::setAppDataFilesPath(const QString &appDataFilesPath)
{
    mAppDataFilesPath = appDataFilesPath;
    qDebug() << "our appDataFiles path" << appDataFilesPath;
}

QString FileHelper::myTestFile()
{
    return mAppDataFilesPath+"/qt-logo.png";
}

QString FileHelper::urlToQtFilePath(const QUrl &url) const
{
    // Qt 6.12 Standard for file:// and qrc://
    if (url.isLocalFile() || url.scheme() == QLatin1String("qrc")) {
        return QQmlFile::urlToLocalFileOrQrc(url);
    }
    // For ANDROID content://-URIs provides urlToLocalFileOrQrc() an empty String.
    // QFile opens content://-URIs directly using toString().
    return url.toString();
}


QString FileHelper::formatFileError(const QFileDevice &file, bool isWriteOperation) const
{
    switch (file.error()) {
    case QFileDevice::PermissionsError:
        return isWriteOperation
                   ? QStringLiteral("Speichern nicht erlaubt. Möglicherweise schränkt eine Geräterichtlinie (MDM) den Zugriff auf diesen Speicherort ein.")
                   : QStringLiteral("Lesen nicht erlaubt. Möglicherweise schränkt eine Geräterichtlinie (MDM) den Zugriff auf diese Datei ein.");

    case QFileDevice::ResourceError:
        return QStringLiteral("Nicht genügend Speicherplatz oder Zielmedium nicht verfügbar.");

    case QFileDevice::OpenError:
    default:
        // Auf Android SAF wird bei geblocktem Provider oft OpenError statt PermissionsError gemeldet
        return QStringLiteral("Dateizugriff fehlgeschlagen (%1). Bitte prüfen Sie, ob der Speicherort durch Ihre IT-Richtlinie freigegeben ist.")
            .arg(file.errorString());
    }
}

void FileHelper::importFilesToAppStorage(const QList<QUrl> &sourceUrls)
{
    // Targetfolder: App-internal Data storage (works on Android & iOS without extra permissions)
    QString appDataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(appDataDir);
    qDebug() << "importFilesToAppStorage - " << "appDataDir:" << appDataDir;

    QMimeDatabase mimeDb;

    for (const QUrl &url : sourceUrls) {
        QString sourcePath = urlToQtFilePath(url);
        QFile sourceFile(sourcePath);

        qDebug() << "incoming sourceUrls:";
        qDebug() << "url: " << url;
        qDebug() << "sourcePath: " << sourcePath;

        if (!sourceFile.open(QIODevice::ReadOnly)) {
            qWarning() << "Import-Read-Error:" << sourcePath << sourceFile.error() << sourceFile.errorString();
            emit fileOperationFailed(
                QStringLiteral("Import Error"),
                formatFileError(sourceFile, false)
                );
            continue;
        }

        // Detect FileNames:
        // From Android QFileInfo(content://...).fileName() not always gives us the real name,
        // Qt's QFile::fileName() however for content:// it resoves the DisplayName via the ContentResolver!

        QFileInfo fileInfo(sourceFile.fileName());
        QString fileName = fileInfo.fileName();
        if (fileName.isEmpty()) {
            fileName = QStringLiteral("imported_file");
        }

        // iOS NFD -> Standard NFC Normalisierung (for Umlauts & special characters)
        fileName = fileName.normalized(QString::NormalizationForm_C);
        qDebug() << "normalized FileName: " << fileName;

        // Check, if suffix is missed (typical for some Android Content-Provider)
        if (QFileInfo(fileName).suffix().isEmpty()) {
            qDebug() << "suffix missed";
            // Reads only the File Header and resets the Stream back at Position 0
            QMimeType mimeType = mimeDb.mimeTypeForData(&sourceFile);
            if (mimeType.isValid() && !mimeType.isDefault()) {
                QString preferredExt = mimeType.preferredSuffix(); // z. B. "jpg", "pdf", "zip"
                if (!preferredExt.isEmpty()) {
                    fileName += QLatin1Char('.') + preferredExt;
                }
            }
        }

        QString destPath = appDataDir + QDir::separator() + fileName;
        qDebug() << "destination path:" << destPath;

        // In my own appData, existing files can be overwritten
        if (QFile::exists(destPath)) {
            qDebug() << "destPath exists and will be removed";
            QFile::remove(destPath);
        }

        QFile destFile(destPath);
        if (!destFile.open(QIODevice::WriteOnly)) {
            qWarning() << "Import-Error:" << destPath << destFile.error() << destFile.errorString();
            emit fileOperationFailed(
                QStringLiteral("Internal Memory error"),
                formatFileError(destFile, true)
                );
            sourceFile.close();
            continue;
        }

        // Stream-based Copy (needs less RAM for large files on mobile devices)
        while (!sourceFile.atEnd()) {
            destFile.write(sourceFile.read(65536));
        }

        destFile.close();
        sourceFile.close();
        qDebug() << "all imported files copied, destFile and sourceFile closed";
    }
}

bool FileHelper::exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl)
{
    QFile sourceFile(internalSourcePath);
    if (!sourceFile.open(QIODevice::ReadOnly)) {
        emit fileOperationFailed(
            QStringLiteral("Export fehlgeschlagen"),
            QStringLiteral("Die Quelldatei in der App konnte nicht gelesen werden (%1).").arg(sourceFile.errorString())
            );
        return false;
    }

    QString targetPath = urlToQtFilePath(targetUrl);
    QFile targetFile(targetPath);

    // WICHTIG FÜR ANDROID & iOS:
    // 1. KEIN QFile::remove(targetPath) ausführen! Unter Android entzieht das die Schreibrechte für die URI.
    // 2. QIODevice::WriteOnly | QIODevice::Truncate überschreibt den Inhalt direkt.

    if (!targetFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        qWarning() << "Export-Schreibfehler:" << targetPath << targetFile.error() << targetFile.errorString();
        emit fileOperationFailed(
            QStringLiteral("Speichern nicht möglich"),
            formatFileError(targetFile, true)
            );
        sourceFile.close();
        return false;
    }

    while (!sourceFile.atEnd()) {
        QByteArray chunk = sourceFile.read(65536);
        if (targetFile.write(chunk) != chunk.size()) {
            emit fileOperationFailed(
                QStringLiteral("Schreibvorgang unterbrochen"),
                formatFileError(targetFile, true)
                );
            targetFile.close();
            sourceFile.close();
            return false;
        }
    }

    targetFile.close();
    sourceFile.close();
    qDebug() << "Export erfolgreich nach:" << targetPath;

    return true;
}