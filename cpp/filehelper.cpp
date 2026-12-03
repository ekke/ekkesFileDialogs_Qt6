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

// TESTING with 4 files, copied from assets to appData
QString FileHelper::mySourceFile4Export(const QString &fileName)
{
    qDebug() << "the SourceFile to be exported:";
    qDebug() << "1. FileName from QML ComboBox: " << fileName;

    QString sourceFilePath= mAppDataFilesPath+fileName;

    qDebug() << "2. from C++ constructed SourceFilePath for FileDialog: " << sourceFilePath;

    return sourceFilePath;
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
                   ? QStringLiteral("Writing / Saving data not allowed. A device policy (MDM) may restrict access to this location.")
                   : QStringLiteral("Reading data not allowed. A device policy (MDM) may restrict access to this file.");

    case QFileDevice::ResourceError:
        return QStringLiteral("Insufficient storage space or destination medium not available.");

    case QFileDevice::OpenError:
    default:
        // On Android SAF, an ‘OpenError’ is often reported instead of a ‘PermissionsError’ when the provider is blocked
        return QStringLiteral("File access failed (%1). Please check whether the storage location is permitted under your IT policy.")
            .arg(file.errorString());
    }
}

void FileHelper::importFilesToAppStorage(const QList<QUrl> &sourceUrls)
{
    // Targetfolder: App-internal Data storage (works on Android & iOS without extra permissions)
    QString appDataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(appDataDir);
    qDebug() << "IMPORT FILES (" << sourceUrls.size() << ") to appDataDir:" << appDataDir;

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

        // In my own appData, existing files can be overwritten without permissions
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
        qDebug() << "Starting stream based COPY from SOURCE to DEST";
        while (!sourceFile.atEnd()) {
            destFile.write(sourceFile.read(65536));
        }

        destFile.close();
        sourceFile.close();
        qDebug() << "SUCCESS IMPORT ! all imported files copied, destFile and sourceFile closed";
    }
}

bool FileHelper::exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl)
{
    qDebug() << "exportInternalFile: ";
    qDebug() << "from internal sourcepath:" << internalSourcePath;
    qDebug() << "to target url:" << targetUrl;

    QFile sourceFile(internalSourcePath);
    if (!sourceFile.open(QIODevice::ReadOnly)) {
        qDebug() << "Open Sourcefile - read failed " << sourceFile.errorString();
        emit fileOperationFailed(
            QStringLiteral("Export failed"),
            QStringLiteral("Couldn't read source file from app (%1).").arg(sourceFile.errorString())
            );
        return false;
    }

    QString targetPath = urlToQtFilePath(targetUrl);
    QFile targetFile(targetPath);

    // IMPORTANT for ANDROID & iOS:
    // 1. NO QFile::remove(targetPath)! On Android, this revokes write permissions for the URI.
    // 2. QIODevice::WriteOnly | QIODevice::Truncate overwrites the content directly.

    qDebug() << "Open target to WRITE";
    if (!targetFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        qWarning() << "Export-Write-Error: - targetpath: " << targetPath << " error: " << targetFile.error() << targetFile.errorString();
        emit fileOperationFailed(
            QStringLiteral("cannot save file"),
            formatFileError(targetFile, true)
            );
        sourceFile.close();
        return false;
    }

    qDebug() << "read and write chunks";
    while (!sourceFile.atEnd()) {
        QByteArray chunk = sourceFile.read(65536);
        if (targetFile.write(chunk) != chunk.size()) {
            qWarning() << "Writing data interrupted";
            emit fileOperationFailed(
                QStringLiteral("Writing data interrupted"),
                formatFileError(targetFile, true)
                );
            targetFile.close();
            sourceFile.close();
            return false;
        }
    }

    qDebug() << "exporting file done - now closing source and target";
    targetFile.close();
    sourceFile.close();
    qDebug() << "Export successfull to:" << targetPath;

    return true;
}