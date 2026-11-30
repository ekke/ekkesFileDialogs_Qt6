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
#include <QDebug>

FileHelper::FileHelper(QObject *parent) : QObject(parent) {}

QString FileHelper::urlToQtFilePath(const QUrl &url) const
{
    // Qt 6.12 Standard für file:// und qrc://
    if (url.isLocalFile() || url.scheme() == QLatin1String("qrc")) {
        return QQmlFile::urlToLocalFileOrQrc(url);
    }
    // Für Android content://-URIs liefert urlToLocalFileOrQrc() einen leeren String.
    // QFile öffnet content://-URIs direkt über toString().
    return url.toString();
}

void FileHelper::importFilesToAppStorage(const QList<QUrl> &sourceUrls)
{
    // Zielordner: App-interner Datenspeicher (funktioniert auf Android & iOS ohne extra Rechte)
    QString appDataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(appDataDir);

    for (const QUrl &url : sourceUrls) {
        QString sourcePath = urlToQtFilePath(url);
        QFile sourceFile(sourcePath);

        if (!sourceFile.open(QIODevice::ReadOnly)) {
            qWarning() << "Konnte Quelldatei nicht öffnen:" << sourcePath << sourceFile.errorString();
            continue;
        }

        // Dateinamen ermitteln:
        // Auf Android gibt QFileInfo(content://...).fileName() nicht immer den echten Namen zurück,
        // Qt's QFile::fileName() löst bei content:// jedoch den DisplayName über den ContentResolver auf!
        QString fileName = QFileInfo(sourceFile.fileName()).fileName();
        if (fileName.isEmpty()) {
            fileName = QStringLiteral("importierte_datei");
        }

        QString destPath = appDataDir + QDir::separator() + fileName;

        // Da wir hier in unseren eigenen App-Ordner schreiben, dürfen wir bestehende Dateien löschen
        if (QFile::exists(destPath)) {
            QFile::remove(destPath);
        }

        QFile destFile(destPath);
        if (destFile.open(QIODevice::WriteOnly)) {
            // Stream-basiertes Kopieren (schont RAM bei großen Dateien auf Mobilgeräten)
            while (!sourceFile.atEnd()) {
                destFile.write(sourceFile.read(65536));
            }
            destFile.close();
            qDebug() << "Erfolgreich importiert nach:" << destPath;
        } else {
            qWarning() << "Fehler beim Schreiben in App-Speicher:" << destFile.errorString();
        }

        sourceFile.close();
    }
}

bool FileHelper::exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl)
{
    QFile sourceFile(internalSourcePath);
    if (!sourceFile.open(QIODevice::ReadOnly)) {
        qWarning() << "Interne Quelldatei nicht gefunden:" << internalSourcePath;
        return false;
    }

    QString targetPath = urlToQtFilePath(targetUrl);
    QFile targetFile(targetPath);

    // WICHTIG FÜR ANDROID & iOS:
    // 1. KEIN QFile::remove(targetPath) ausführen! Unter Android entzieht das die Schreibrechte für die URI.
    // 2. QIODevice::WriteOnly | QIODevice::Truncate überschreibt den Inhalt direkt.
    if (!targetFile.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        qWarning() << "Konnte Zieldatei nicht zum Schreiben öffnen:" << targetPath << targetFile.errorString();
        sourceFile.close();
        return false;
    }

    while (!sourceFile.atEnd()) {
        targetFile.write(sourceFile.read(65536));
    }

    targetFile.close();
    sourceFile.close();
    qDebug() << "Export erfolgreich nach:" << targetPath;
    return true;
}