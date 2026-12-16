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
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Dialogs
// For StandardPaths and Settings
import QtCore

// this app has some support of SafeAreas
// to learn more about Qt and SafeAreas:
// https://github.com/ekke/ekkesTestStatusBar

ApplicationWindow {
    id: appWindow
    visible: true
    width: 640
    height: 480
    title: qsTr("QML FileDialog Examples")

    // ########################################
    // ######## begin of SafeArea stuff #######
    // this app supports Qt SafeAreas / iOS notches / Android edge-to-edge
    // see all the datails and examples in ekkesTestStatusBar app
    onWidthChanged: {
        AppState.appWidth = width
    }
    onHeightChanged: {
        AppState.appHeight = height
    }
    Screen.onOrientationChanged: {
        console.log("appWindow Screen.Orientation Changed: ",
                            Screen.orientation)
        AppState.appOrientation = Screen.orientation
    }
    flags: Qt.Window | Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint
    onSafeAreaMarginsChanged: {
        console.log("appWindow onSafeAreaMarginsChanged")
        safeAreaTimer.start()
    }
    Timer {
        id: safeAreaTimer
        repeat: false
        interval: 200
        onTriggered: {
            appWindow.updateSafeArea()
        }
    } // safeAreaTimer
    property color headerToolBarColor: Qt.lighter(Material.primaryColor, 1.1)
    // Our defaults will colorize all non Safe Areas same:
    property color nonSafeAreaStatusBarColor: Material.primaryColor
    property color nonSafeAreaBottomColor: Material.primaryColor
    property color nonSafeAreaLeftColor: Material.primaryColor
    property color nonSafeAreaRightColor: Material.primaryColor
    property string headerType: "none" // "toolbar" // "tabbar"
    property string footerType: "toolbar" // "none"

    topPadding: AppState.safeAreaTop +
                ( headerType === "toolbar" ? 48
                                           : headerType === "tabbar" ? 48
                                                                     : 0 )
    bottomPadding: AppState.safeAreaBottom +
                   ( footerType === "toolbar" ? 48
                                              : 0 )
    leftPadding: AppState.safeAreaLeft
    rightPadding: AppState.safeAreaRight
    background: Rectangle {
        id: expandedClientAreasBackground
        Rectangle {
            id: nonSafeStatusBarBackground
            width: parent.width
            height: AppState.safeAreaTop
            color: appWindow.nonSafeAreaStatusBarColor
        } // nonSafeStatusBarBackground
        Rectangle {
            id: nonSafeBottomBackground
            anchors.bottom: parent.bottom
            width: parent.width
            height: AppState.safeAreaBottom
            color: appWindow.nonSafeAreaBottomColor
        } // nonSafeBottomBackground
        Rectangle {
            id: nonSafeLeftBackground
            anchors.top: parent.top
            anchors.topMargin: AppState.safeAreaTop
            anchors.left: parent.left
            width: AppState.safeAreaLeft
            height: parent.height //- AppState.safeAreaTop - AppState.safeAreaBottom
            color: appWindow.nonSafeAreaLeftColor
        } // nonSafeLeftBackground
        Rectangle {
            id: nonSafeRightBackground
            anchors.top: parent.top
            anchors.topMargin: AppState.safeAreaTop
            anchors.right: parent.right
            width: AppState.safeAreaRight
            height: parent.height - AppState.safeAreaTop - AppState.safeAreaBottom
            color: appWindow.nonSafeAreaRightColor
        } // nonSafeRightBackground
        // adjust position, size and colors of Rectangles above to fit into your design
    } // expandedClientAreasBackground rectangles
    Timer {
        id: styleHintsTimer
        repeat: false
        interval: 200
        onTriggered: {
            Application.styleHints.colorScheme = appWindow.myStatusbarCholorScheme
            if(appWindow.headerType === "toolbar") {
                appWindow.headerType = "none"
                appWindow.headerType = "toolbar"
            }
        }
    } // styleHintsTimer
    // SETS SIZE AND ORIENTATION in AppState (QML SINGLETON)
    function initSizeAndOrientation() {
        console.log("appWindow initSizeAndOrientation")
        AppState.appWidth = width
        AppState.appHeight = height
        AppState.appOrientation = Screen.orientation
        AppState.screenSize = myScreenSize
    }
    // SETS NON SAFE AREAS in AppState (QML SINGLETON)
        // SafeArea values belong to ApplicationWindow
    function updateSafeArea() {
        console.log("appWindow updateSafeArea")
        let m = SafeArea.margins
        AppState.safeAreaTopOrigin = m.top
        AppState.safeAreaLeftOrigin = m.left
        AppState.safeAreaRightOrigin = m.right
        AppState.safeAreaBottomOrigin = m.bottom
        //
        // console.log("safe TBLR",AppState.safeAreaTop,AppState.safeAreaBottom,AppState.safeAreaLeft,AppState.safeAreaRight)
        // console.log("appWindow padding TBLR",appWindow.topPadding, appWindow.bottomPadding, appWindow.leftPadding, appWindow.rightPadding)
    }
    Component.onCompleted: {
            initSizeAndOrientation()
            styleHintsTimer.start()
            updateSafeArea()
        } // onCompleted

    readonly property real myScreenSize: {
            const widthPx  = Screen.width  * Screen.devicePixelRatio
            const heightPx = Screen.height * Screen.devicePixelRatio
            const ppi      = Screen.pixelDensity * Screen.devicePixelRatio * 25.4
            // Diagonal in inches, rounded to one decimal place
            return Math.round(
                        Math.sqrt(widthPx * widthPx + heightPx * heightPx) / ppi * 10
                        ) / 10
        }
        onMyScreenSizeChanged: {
            AppState.screenSize = myScreenSize
        }
    // ######## end of SafeArea stuff #######
    // ######################################


    // there are already some files delivered with this example app
    // in real life apps you will get files from REST servers or so
    property var theFileExamplesModel: ["/qt-logo.png","/crete.jpg", "/test.docx", "/share_file.pdf"]


    SwipeView {
        id: swipeView
        anchors.fill: parent
        currentIndex: tabBar.currentIndex

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: AppState.isLandscape ? 6 : 0
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: AppState.isTabletInLandscape? AppState.drawerWidth : 0

        Page {
            id: homePage
            Label {
                id: titleLabel
                font.pixelSize: 48
                text: qsTr("Welcome to ekke's QML FileDialog Example App")
                wrapMode: Label.WordWrap
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 48
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                color: Material.primaryColor
            } // titleLabel
            Label {
                id: infoLabel
                font.pixelSize: 24
                text: qsTr("Swipe through Pages or tap on TabBar to Import or Export Files")
                wrapMode: Label.WordWrap
                anchors.top: titleLabel.bottom
                anchors.left: parent.left
                anchors.topMargin: 48
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                color: Material.accentColor
            } // infoLabel
            Label {
                id: landscapeLabel
                font.pixelSize: 16
                text: qsTr("This is a FileDialog Example App\nbest use in Portrait mode\nnot optimized yet for SwipeView in Landscape mode\n...normaly using StackView ;-)\nHAVE FUN - ekke :)")
                wrapMode: Label.WordWrap
                anchors.top: infoLabel.bottom
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                maximumLineCount: 6
            } // landscapeLabel
        } // HomePage

        Page {
            id: pageImportFiles
            Label {
                id: importInfoLabel
                font.pixelSize: 24
                text: qsTr("Import one or more file(s)")
                wrapMode: Label.WordWrap
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 48
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                color: Material.accentColor
            } // importInfoLabel
            // #### IMPORT BUTTON ####
            Button {
                id: importButton
                text: qsTr("Import Files (OpenFiles)")
                anchors.top: importInfoLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                width: 240
                onClicked: importDialog.open()
            } // importButton

            CheckBox {
                id: onlyImages
                text: qsTr("Only Images")
                anchors.top: importButton.top
                anchors.left: importButton.right
                anchors.leftMargin: 12
                // if checked, only images can be selected
                // default is false to see all files
                checked: false
            } // onlyImages

            // ATTENTION ! On Android only 1 file doesn't work
            // so never set checked until bug is fixed
            CheckBox {
                id: onlyOneFile
                enabled: Qt.platform.os !== "android"
                text: qsTr("Only 1 File")
                anchors.top: onlyImages.bottom
                anchors.topMargin: 6
                anchors.left: onlyImages.left
                // if checked, only one file can be selected
                // default is false to select more files
                checked: false
            } // onlyOneFile

            Label {
                id: importedImageLabel
                anchors.top: importButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: 36
                text: image1.source
                wrapMode: Text.WrapAnywhere
                maximumLineCount: 3
            } // importedImageLabel


            // will be shown if first selected and imported file was an image
            Image {
                id: image1
                anchors.top: importedImageLabel.bottom
                anchors.topMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: 48
                sourceSize.width: 160
            }
        } // pageImportFiles

        Page {
            id: pageExportFiles
            Label {
                id: exportInfoLabel
                font.pixelSize: 24
                text: qsTr("Export one selected file")
                wrapMode: Label.WordWrap
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 48
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                color: Material.accentColor
            } // exportInfoLabel

            ComboBox {
                id: fileSwitch
                // we only select 1 of the 4 examples coming from assets
                // you can adapt this and show all files from internal appData /my_files
                model: appWindow.theFileExamplesModel
                currentIndex: 0
                anchors.top: exportInfoLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                width: 240
            } // fileSwitch
            // #### EXPORT BUTTON ####
            Button {
                id: exportButton
                text: qsTr("Export (Save) File")
                anchors.top: fileSwitch.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                width: 240
                // we know and display the new fileName
                // FileName must be set as selectedFile before Open Dialog
                // fileName example (current index 0 Combo): /qt-logo.png
                onClicked: {
                    console.log("Combo Box, index: ",fileSwitch.currentIndex,": ",fileSwitch.currentValue)

                    exportDialog.selectedFile = appWindow.theFileExamplesModel[fileSwitch.currentIndex]
                    console.log("the selected file",exportDialog.selectedFile)

                    exportDialog.sourcepath = fileHelper.mySourceFile4Export(fileSwitch.currentValue)

                    exportDialog.open()
                }
            } // exportButton
        } // pageExportFiles

        Page {
            id: pageFolder

            Label {
                id: folderInfoLabel
                font.pixelSize: 24
                text: qsTr("Navigate or create folders")
                wrapMode: Label.WordWrap
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 48
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                color: Material.accentColor
            } // folderInfoLabel
            // #### FOLDER BUTTON ####
            Button {
                id: folderButton
                text: qsTr("OPEN QML FolderDialog")
                anchors.top: folderInfoLabel.bottom
                anchors.right: parent.right
                anchors.rightMargin: 24
                anchors.topMargin: 24
                width: 240
                onClicked: {
                    folderDialog.open()
                }
            } // folderButton
        } // pageFolder
    } // swipeView

    // F O O T E R    T A B S
    footer: TabBar {
        id: tabBar
        currentIndex: swipeView.currentIndex
        anchors.left: parent.left
        anchors.leftMargin: AppState.safeAreaLeft
        anchors.right: parent.right
        anchors.rightMargin: AppState.safeAreaRight
        bottomPadding: AppState.safeAreaBottom

        Repeater {
            id: tabButtonRepeater
            model: [qsTr("Home"), qsTr("Import"), qsTr("Export"),qsTr("Folder")]
                TabButton {
                    text: modelData
                    width: tabBar.width/(tabButtonRepeater.model.length)
                }
        } // tab repeater
    } // footer tabBar

    // *** D I A L O G E ***

    // Hint: property currentFolder on mobile
    // On mobile platforms, the iOS UIDocumentPicker and the Android Storage Access Framework
    // handle the task of remembering the most recently opened folder (e.g. iCloud Drive,
    // Downloads or Google Drive) entirely automatically at system level.
    // Apps iares only granted temporary access to the selected file
    // (content:// on Android or the security-scoped URL on iOS), and in the SaveFile dialogue,
    // it is sufficient simply to specify the desired default filename
    // (e.g. selectedFile: ‘my-logo.png’).

    // --- WORKFLOW 1: Open multi files & save on internal appData ---
    // I M P O R T   D I A L O G
    FileDialog {
            id: importDialog
            title: qsTr("Select and import one or more Files")

            // ATTENTION: Found an error, created Issue [QTBUG-153645](https://qt-project.atlassian.net/browse/QTBUG-153645)
            // on ANDROID fileMode OpenFile doesn't work -
            // allways uses FileDialog.OpenFiles instead of FileDialog.OpenFile

            // never check the checkbox 'onlyOneFile' or use OpenFile before bug fixed !
            fileMode: Qt.platform.os === "android" || !onlyOneFile.checked? FileDialog.OpenFiles : FileDialog.OpenFile

            // currentFolder: not used ! see hint above

            // default of this nexample:
            //   we dont need nameFilters for apps like filemanager
            // could make sense to find only images in some kind of app
            // there's a checkbox where you can easy switch behaviour
            nameFilters: onlyImages.checked? ["Photos (*.png *.jpg *.jpeg *.heic)"] : undefined

            onAccepted: {
                if(fileHelper.isImageFile(selectedFile)) {
                    image1.source = selectedFile
                    console.log("Show the image file")
                } else {
                    image1.source = ""
                    console.log("this is no image file")
                }

                //
                // selectedFiles is a list of QUrl-Objects
                fileHelper.importFilesToAppStorage(selectedFiles)
            }
        }

    // --- WORKFLOW 2: Export internal file (SaveFile to mobile device) ---
    // E X P O R T   D I A LO G
    FileDialog {
            id: exportDialog
            title: qsTr("Save File to...")
            fileMode: FileDialog.SaveFile

            // the file which should be copied to selected target
            property string sourcepath

            onAccepted: {
                // selectedFile FileName set from Button before open exportDialog
                // from inside-FileDialog selectedFile gets the Target-URL
                // (on Android normaly content://..., on iOS file://...)

                // from cpp
                // verify the fileName and selectedFile
                // user can edit fileName in Dialog
                // on Android we can loose suffix or get entered spaces at the end
                // on iOS we can have spaces at end, too - suffix remains same as before

                fileHelper.exportInternalFile(sourcepath, selectedFile)
            }
        } // exportDialog

    // --- NOT really used yet - helpful to go thru folder tree or create folders ----
    // F O L D E R   D I A L O G
    FolderDialog {
        id:folderDialog
        title: qsTr("Folder")
        onAccepted: {
            //
        }
    }

    // S U C C E S S
    // Success-Listener for C++ FileHelper
    Connections {
        target: fileHelper
        function onFilesImported(count, fileNames) {
            successDialog.title = qsTr("Import successful")
            successDialog.text = qsTr("%1 file(s) imported to app storage:\n\n%2")
                                 .arg(count).arg(fileNames.join("\n"))
            successDialog.open()
        }
        function onFileExported(sourceFileName, targetFileName) {
            successDialog.title = qsTr("Export successful")
            successDialog.text = qsTr("File “%1” was successfully exported as “%2”.")
                                 .arg(sourceFileName, targetFileName)
            successDialog.open()
        }
    } // connections

    MessageDialog {
        id: successDialog
        buttons: MessageDialog.Ok
    } // successDialog


    // E R R O R   H A N D L I N G
    // --------------------------------
    // Error-Listener for C++ FileHelper
        Connections {
            target: fileHelper
            function onFileOperationFailed(title, message) {
                errorDialog.title = title
                errorDialog.text = message
                errorDialog.open()
            }
        } // connections

        // Native Error Message (uses on Android/iOS native System-Alert)
        MessageDialog {
            id: errorDialog
            buttons: MessageDialog.Ok
        } // errorDialog
    // --------------------------------

    // Listener for C++ - Invalid FileNames corrected
        Connections {
            target: fileHelper
            function onExportFileNameInvalid(suggestedFileName, reason) {
                invalidNameDialog.text = reason
                invalidNameDialog.correctedFileName = suggestedFileName
                invalidNameDialog.open()
            }
        } // Connections
        MessageDialog {
            id: invalidNameDialog
            title: qsTr("File name updated")
            buttons: MessageDialog.Ok

            property string correctedFileName: ""

            onAccepted: {
                // Simply pre-set it again directly via selectedFile
                exportDialog.selectedFile = correctedFileName
                exportDialog.open()
            }
        } // invalidNameDialog


}