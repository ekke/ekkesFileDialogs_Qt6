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
#include <QRegularExpression>

FileHelper::FileHelper(QObject *parent) : QObject(parent) {}

void FileHelper::setAppDataFilesPath(const QString &appDataFilesPath)
{
    // In ApplicationUI we copied 4 files from assets: png, jpeg, pdf, docx
    // these files are used as example HowTo export from FileDialog

    // also when files are imported from FileDialog,
    // these files are added into appDataFilesPath

    // existing files will be overwritten

    // in this example added files are not deleted !
    mAppDataFilesPath = appDataFilesPath;
    qDebug() << "Internal appDataFiles path" << appDataFilesPath;

    // check what's in there
    QDir myFilesDir(mAppDataFilesPath);
    QStringList myFilesList = myFilesDir.entryList(
        { "*.*" },
        QDir::Files | QDir::Readable,
        QDir::Name | QDir::IgnoreCase
        );
    qDebug() << "SIZE mAppDataFilesPath: " << QDir(mAppDataFilesPath) << ": #" << myFilesList.size();
    qDebug() << "... the names:";
    for (const QString &fileName : myFilesList) {
        qDebug() << myFilesDir.filePath(fileName);
    }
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

// if first selected file to be imported is an image - show image in QML
bool FileHelper::isImageFile(const QString fileName)
{
    if(fileName.endsWith("PNG", Qt::CaseInsensitive)) {
        return true;
    }
    if(fileName.endsWith("JPG", Qt::CaseInsensitive)) {
        return true;
    }
    if(fileName.endsWith("JPEG", Qt::CaseInsensitive)) {
        return true;
    }
    if(fileName.endsWith("HEIC", Qt::CaseInsensitive)) {
        return true;
    }
    return false;
}

void FileHelper::importFilesToAppStorage(const QList<QUrl> &sourceUrls)
{
    // Targetfolder: App-internal Data storage (works on Android & iOS without extra permissions)
    // QString mAppDataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(mAppDataFilesPath);
    qDebug() << "IMPORT FILES (" << sourceUrls.size() << ") to mAppDataFilesPath:" << mAppDataFilesPath;

    QMimeDatabase mimeDb;

    QStringList importedFileNames;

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
        qDebug() << "NORMALIZED FileName: " << fileName;

        // In theory, it is possible for there to be a slash in the file name
        fileName.replace(QLatin1Char('/'), QLatin1Char('_'));
        qDebug() << "checked for SLASHES in FileName" << fileName;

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

        QString destPath = mAppDataFilesPath + QDir::separator() + fileName;
        qDebug() << "destination path:" << destPath;

        // for this Example App we always overwrite imported destination files, if exists
        // in real life apps, you'll probably ask user (similar to exporting)
        // Files from internal appData, can be overwritten without permissions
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
        importedFileNames.append(fileName);
        //
        // imported files - as example:
        // "/data/user/0/org.ekkescorner.examples.filedialogs/files/my_files/qt-logo.png"
        QDir myImportedFilesDir(mAppDataFilesPath + QDir::separator());
        qDebug() << "imported files dir: " << myImportedFilesDir;
        QStringList myImportedFilesList = myImportedFilesDir.entryList(
            { "*.*" },
            QDir::Files | QDir::Readable,
            QDir::Name | QDir::IgnoreCase
            );
        qDebug() << "SIZE Imported Files: " << ": #" << myImportedFilesList.size();
        for (const QString &fileName : myImportedFilesList) {
            qDebug() << myImportedFilesDir.filePath(fileName);
        }
    } // for sourceUrls
    // SUCCESS Message if minimum 1 file was successfully imported
    if (!importedFileNames.isEmpty()) {
        emit filesImported(importedFileNames.size(), importedFileNames);
    }
}

bool FileHelper::exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl)
{
    qDebug() << "exportInternalFile: ";
    qDebug() << "from internal sourcepath:" << internalSourcePath;
    qDebug() << "to target url:" << targetUrl;

    // Before exporting the file, we try to correct wrong typed target FileNames
    // The user is given a suggested file name, but can change it
    // However, errors can creep in during this process
    // To avoid a general QFile WriteError, we’ll try to detect this
    // and correct the filename, then display it to the user in a new FileDialog
    // per ex. file was "test.txt":

    qDebug() << "--- CHECK FILENAME CORRECT ---";

    QFileInfo sourceInfo(internalSourcePath);

    // per ex. "txt"
    const QString expectedSuffix = sourceInfo.suffix();
    qDebug() << "expectedSuffix: " << expectedSuffix;

    QString targetPath = urlToQtFilePath(targetUrl);
    qDebug() << "target path: " << targetPath;

    // 1. Determine the actual file name (works in Qt 6.12 for file:// and content://)
    qDebug() << "--- 1. ACTUAL FILENAME ---";
    QFileInfo targetInfo{targetPath};
    QString actualFileName = targetInfo.fileName();
    qDebug() << "actualFileName from targetInfo.fileName: " << actualFileName;
    if (actualFileName.isEmpty()) {
        actualFileName = targetUrl.fileName();
        qDebug() << "actualFileName from targetInfo was empty. ";
        qDebug() << "actualFileName from url: " << actualFileName;
    }
    actualFileName = QUrl::fromPercentEncoding(actualFileName.toUtf8());
    qDebug() << "actualFileName encoded: " << actualFileName;

    // 2. Check for Android name collisions: ‘test.txt (1)’ -> ends with ‘.ext (number)’
    qDebug() << "--- 2. ANDROID NAME COLLISIONS (1) ---";
    static const QRegularExpression androidDupRegex(
        QStringLiteral(R"(^(.+)\.([a-zA-Z0-9]+)\s*\((\d+)\)$)")
        );

    QRegularExpressionMatch dupMatch = androidDupRegex.match(actualFileName);
    qDebug() << "dupMatch hasMatch ? " << dupMatch.hasMatch();

    if (dupMatch.hasMatch()) {
        // Android has already created an empty file -> delete it!
        qDebug() << "dupMatch - now removing empty file";
        if (QFile::exists(targetPath)) {
            QFile::remove(targetPath);
        }

        QString baseName = dupMatch.captured(1); // "test"
        QString ext      = dupMatch.captured(2); // "txt"
        QString number   = dupMatch.captured(3); // "1"
        QString suggested = QStringLiteral("%1_%2.%3").arg(baseName, number, ext);
        qDebug() << "suggested: " << suggested << "emit exportFileNameInvalid";
        qDebug() << "emit exportFileNameInvalid and back to QML";

        emit exportFileNameInvalid(
            suggested,
            tr("The file name “%1” is invalid because the number is after the file extension.\n\nPlease save the file under the corrected name “%2”.")
                .arg(actualFileName, suggested)
            );
        return false;
    }

    // 3. Check for spaces at start/end of the filename OR right before the suffix (e.g. "test .txt")
    qDebug() << "--- 3. CHECK SPACES ANDROID + IOS ---";  
    QFileInfo nameInfo(actualFileName);
    QString cleanBase = nameInfo.completeBaseName().trimmed();
    QString cleanExt  = nameInfo.suffix().trimmed();

    QString cleanedFileName = cleanExt.isEmpty()
                                  ? cleanBase
                                  : QStringLiteral("%1.%2").arg(cleanBase, cleanExt);

    qDebug() << "cleanedFileName: " << cleanedFileName;
    bool hasInvalidSpaces = (cleanedFileName != actualFileName);
    qDebug() << "hasInvalidSpaces ? " << hasInvalidSpaces;

    // 4. Check for missing or accidentally deleted suffixes (particularly on Android)
    qDebug() << "--- 4. MISSING OR REMOVED SUFFIX ---";
    bool missingSuffix = !expectedSuffix.isEmpty() &&
                         (cleanExt.compare(expectedSuffix, Qt::CaseInsensitive) != 0);
    qDebug() << "missingSuffix: " << missingSuffix;
    qDebug() << "hasInvalidSpaces ? " << hasInvalidSpaces;

    if (hasInvalidSpaces || missingSuffix) {
        qDebug() << "remove empty file";
        if (QFile::exists(targetPath)) {
            QFile::remove(targetPath);
        }

        QString suggested = cleanedFileName;
        if (missingSuffix) {
            suggested = cleanBase + QStringLiteral(".") + expectedSuffix;
        }
        qDebug() << "suggested: " << suggested;

        QString reason = missingSuffix
                             ? tr("The file extension “.%1” is missing or has been changed.\n\nPlease use the corrected name “%2”.")
                                   .arg(expectedSuffix, suggested)
                             : tr("The file name contains spaces at the beginning or end.\n\nPlease use the corrected name “%1”.")
                                   .arg(suggested);

        qDebug() << "emit exportFileNameInvalid and back to QML";
        emit exportFileNameInvalid(suggested, reason);
        return false;
    }


    // All Checks done ! Now doing our work to export the file
    qDebug() << "--- ALL FILENAME CHECKS DONE - GO ON ---";

    QFile sourceFile(internalSourcePath);
    if (!sourceFile.open(QIODevice::ReadOnly)) {
        qDebug() << "Open Sourcefile - read failed " << sourceFile.errorString();
        emit fileOperationFailed(
            QStringLiteral("Export failed"),
            QStringLiteral("Couldn't read source file from app (%1).").arg(sourceFile.errorString())
            );
        return false;
    }

    // old stuff QString targetPath = urlToQtFilePath(targetUrl);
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

    emit fileExported(sourceInfo.fileName(), cleanedFileName);


    return true;
}