# ekkesFileDialogs_Qt6
Qt QML FileDialogs to select and save files on Android and iOS

## QML FileDialog Examples for Android & iOS (Qt 6.12+)

A mobile reference and developer example application demonstrating how to properly use **Qt Quick `FileDialog`** (`OpenFiles` and `SaveFile`) on **Android** and **iOS** without requiring legacy storage permissions.

[AUTHOR ( ekke )](AUTHOR.md)

[AI](AI.md)

This app is part of ekke's blog series about mobile x-platform development

!!! This app is not production ready - only an Example App !!!

...more about ekke's mobile business apps and examples:

[EKKE'S APPS](EKKES_APPS.md)


## Why this Example App?

While Qt provides the `QtQuick.Dialogs` module (`FileDialog`, `FolderDialog`, `MessageDialog`), there is a lack of platform-specific documentation explaining how native file pickers behave under the hood on mobile operating systems:

* **Android** uses the **Storage Access Framework (SAF)** and returns `content://` URIs instead of traditional file paths.
* **iOS** uses **`UIDocumentPickerViewController`** and returns security-scoped `file://` URLs with NFD Unicode normalization and sandboxed temporary access.

This app bridges that gap by providing real-world **Import** and **Export** workflows, handling platform quirks, and outputting extensive `qDebug()` logs so developers can trace every step on real devices.

---

## ekkes File Dialogs Example

This App demonstrates

* HowTo select one or more files from Android or iOS and import them into the internal App Data (there's a checkbox to toggle between selecting 1 or many Files)
* HowTo save files from App Data into a folder on Android or iOS device
* HowTo use FolderDialog to navigate thru Folder tree and to Create Folder

There's a SwipeView to easy select between Import / Export and also demonstrating FolderDialog

## Core Workflows

### 1. Import Files (`FileDialog.OpenFile`, `FileDialog.OpenFiles`) 
Select one or multiple files from the device (e.g., Downloads, iCloud Drive, Google Drive, Photos/Files) and copy them into the app's private internal storage (`QStandardPaths::AppDataLocation` + `/my_files`).

**Platform specifics handled in C++ (`FileHelper::importFilesToAppStorage`):**
* **No Storage Permissions needed:** Access is granted temporarily by the OS picker via user interaction.
* **`content://` vs. `file://`:** Uses `QQmlFile::urlToLocalFileOrQrc()` for `file://`/`qrc://` and passes `url.toString()` directly to `QFile` on Android (which resolves the display name via `ContentResolver`).
* **Unicode Normalization (iOS):** Converts iOS NFD filenames to standard NFC (`QString::NormalizationForm_C`) so umlauts (e.g., `München`) and special characters work reliably.
* **Missing File Extensions:** Uses `QMimeDatabase::mimeTypeForData()` to detect and append missing file extensions from certain Android content providers.
* **FileType Filter:** As default the App shows and accepts all types of files. You can also filter types - as an example there's a filter only to show Images (png,jpg,jpeg,heic) 
* **Stream-based Copying:** Copies files in 64 KB chunks to keep memory usage low on mobile devices.
* **User Feedback:** Displays a native `MessageDialog` confirming the imported files (or reporting MDM/permission errors). Normaly ekke is using Material Popups for messages. In this app the native-based MessageDialog is used, so it looks the same as from inside native FileDialog - per ex. Duplicates detected.

### 2. Export File (`FileDialog.SaveFile`)
Export a file from internal app storage (`png`, `jpg`, `docx`, `pdf` bundled as test assets) to any user-selected location on the mobile device.

**Platform specifics handled in C++ (`FileHelper::exportInternalFile`):**
* **Pre-filling `selectedFile`:** Sets the suggested filename before opening `FileDialog`. Attention: `currentFolder` property from FileDialog is NOT in-use for native Android and native iOS FileDialogs - it's always empty !(the OS itself remembers the last used location automatically).
* **Handling User Input & OS Naming Quirks:**
  * **0-Byte Files:** When accepting the target folder and FileName on Android and iOS, the mobile OS will create a placeholder File with 0 Bytes first. (The behaviour differs between Android and iOS) You are responsible to delete these files, if something went wrong or User canceled. Take a look into the code to see how we watch this.
  * **Android Name Collisions:** Detects when Android appends ` (1)` *after* the file extension (e.g., `test.docx (1)` / URL-encoded `test.docx%20%281%29`), removes the 0-byte placeholder created by SAF, suggests `test_1.docx`, and re-opens the dialog.
  * **Trailing / Leading Spaces (Android & iOS):** Detects spaces before or after the filename or right before the extension (e.g., `test .txt` on iOS), cleans the filename, and prompts the user via `MessageDialog`.
  * **Missing or Altered Extensions (Android vs iOS):** Detects when the user accidentally deletes or modifies the file extension in the editable Filename field and restores the expected suffix.
  * **Editable FileName Field - Android vs iOS** Please note: the editable FileName field on Android always includes the suffix, where on iOS the file Name is without suffix - iOS always appends the suffix automatically. There are many situations (per ex handling duplicates) where the user on Android forgets to enter the suffix or on iOS enters the suffix by mistake.
* **Safe Overwriting on Android:** Never calls `QFile::remove()` on an existing target URI (which would revoke SAF write permissions), using `QIODevice::WriteOnly | QIODevice::Truncate` instead. 
* **User Feedback:** Displays a native `MessageDialog` once the export succeeds or fails.

### 3. Navigate Folders, Create Folders (`FolderDialog`)
...not used yet 

---

## Requirements & Project Notes

* **Qt Version:** Qt 6.12.1 or newer.
* **Target Platforms:** Android (API 28+) & iOS 26+.
* **No Extra Permissions:** Neither `AndroidManifest.xml` nor `Info.plist` requires storage or photo library permissions for these workflows.
* **Developer Logging:** Built with verbose `qDebug()` output to inspect URLs, resolved paths, MIME detection, and filename sanitization in Qt Creator's Application Output.
* **Build System Note:** Currently this App uses QMake and old concepts like `setContextProperty` - Transformation to CMake as Build System and modernizing the App with `QML_ELEMENT` / `QML_SINGLETON` etc is coming soon. Last months ekke transformed all of his mobile business apps from Qt 5.15 to 6.12 - next months ekke will transform all his apps from QMake to CMake.

---

## Issues

* **Import 1 or more Files:** On Android, `FileDialog.OpenFile` doesn't work - you can always select multiple files, just as with `FileDialog.OpenFiles`. On iOS all is working well. ekke created an Issue: [QTBUG-153645](https://qt-project.atlassian.net/browse/QTBUG-153645) 

---

2026-12-15 *ekke*