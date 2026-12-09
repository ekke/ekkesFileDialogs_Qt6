// (c) 2026 Ekkehard Gentz (ekke) - Independent - Rosenheim Germany
// Qt Champion 2016 | 2024
// @ekkescorner.bsky.social
// @ekkescorner (X - aka Twitter)
// @ekke (Qt Discord Server)
// LinkedIn: http://linkedin.com/in/ekkehard/
// GitHub: https://github.com/ekke
// Qt6 blog: https://ekkesapps.wordpress.com/

// requires Qt 6.12.1+

#include <QObject>
#include <QUrl>
#include <QList>
#include <QString>
#include <QFileDevice>

class FileHelper : public QObject
{
    Q_OBJECT
public:
    explicit FileHelper(QObject *parent = nullptr);

    // Workflow 1: copy one or more files to internal appData
    Q_INVOKABLE void importFilesToAppStorage(const QList<QUrl> &sourceUrls);

    // Workflow 2: Internal file writing to path user has selected
    Q_INVOKABLE bool exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl);

    // appData for my_files (with 4 files to start testing)
    void setAppDataFilesPath(const QString &appDataFilesPath);
    Q_INVOKABLE QString mySourceFile4Export(const QString &fileName);

    Q_INVOKABLE bool isImageFile(const QString fileName);


signals:

    // FAILURE
    // Triggered when a read/write operation fails (e.g. due to an MDM policy)
    void fileOperationFailed(const QString &title, const QString &message);

    // Is fired when...
    //     Android appends ‘(n)’ to duplicate file names
    //     Android + iOS – Spaces at the end caused by user input
    //     Android – the suffix is missing – the user forgot to enter it when overwriting
    void exportFileNameInvalid(const QString &suggestedFileName, const QString &reason);

    // SUCCESS
    void filesImported(int count, const QStringList &fileNames);
    void fileExported(const QString &sourceFileName, const QString &targetFileName);


private:
    // Help function for Qt 6.12 (Android `content://` vs. iOS/Desktop `file://`)
    QString urlToQtFilePath(const QUrl &url) const;

    QString formatFileError(const QFileDevice &file, bool isWriteOperation) const;

    QString mAppDataFilesPath;
};