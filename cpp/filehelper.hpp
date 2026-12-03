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


signals:
    // Wird ausgelöst, wenn ein Lese-/Schreibvorgang fehlschlägt (z. B. durch MDM-Policy)
    void fileOperationFailed(const QString &title, const QString &message);

private:
    // Hilfsfunktion für Qt 6.12 (Android content:// vs. iOS/Desktop file://)
    QString urlToQtFilePath(const QUrl &url) const;
    QString formatFileError(const QFileDevice &file, bool isWriteOperation) const;
    QString mAppDataFilesPath;
};