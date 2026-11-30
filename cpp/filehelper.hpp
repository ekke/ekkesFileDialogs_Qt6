#pragma once

#include <QObject>
#include <QUrl>
#include <QList>
#include <QString>

class FileHelper : public QObject
{
    Q_OBJECT
public:
    explicit FileHelper(QObject *parent = nullptr);

    // Workflow 1: Mehrere Dateien in den App-Speicher kopieren
    Q_INVOKABLE void importFilesToAppStorage(const QList<QUrl> &sourceUrls);

    // Workflow 2: Interne Datei an den vom Nutzer gewählten Ort schreiben
    Q_INVOKABLE bool exportInternalFile(const QString &internalSourcePath, const QUrl &targetUrl);

private:
    // Hilfsfunktion für Qt 6.12 (Android content:// vs. iOS/Desktop file://)
    QString urlToQtFilePath(const QUrl &url) const;
};