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
    property int index_PNG: 0
    property int index_JPEG: 1
    property int index_DOCX: 2
    property int index_PDF: 3

    property var theFileExamplesModel: ["Image (PNG)","Image (JPEG)", "Document (DOCX)", "PDF"]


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
                text: qsTr("Welcome to ekke's QML FileDialog Example App")
                wrapMode: Label.WordWrap
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: infoLabel
                text: qsTr("Swipe through Pages or TabBar to Select or Save Files")
                wrapMode: Label.WordWrap
                anchors.top: titleLabel.bottom
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: dialogLabel
                text: qsTr("FileDialog from QML.\n")
                color: Material.primaryColor
                wrapMode: Label.WordWrap
                anchors.top: infoLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
        } // HomePage

        Page {
            id: pageSelectFiles
            Button {
                id: selectButton
                text: qsTr("Import Files (OpenFiles)")
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                width: 240
                onClicked: importDialog.open()
            }
            // Image {
            //     id: image1
            //     anchors.top: parent.top
            //     anchors.right: parent.right
            //     sourceSize.width: 160
            //     MouseArea {
            //         anchors.fill: parent
            //         onClicked:  {
            //             image1.source = ""
            //         }
            //     }
            // }
        }

        Page {
            id: pageSaveFiles
            ComboBox {
                id: selectFileSwitch
                model: theFileExamplesModel
                currentIndex: 0
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                width: 240

            }

            Button {
                id: saveButton
                text: qsTr("Save File")
                anchors.top: selectFileSwitch.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                width: 240
                property string fileName
                onClicked: {
                    // Set FileName before Open
                    fileName = "my-logo.png"

                    // Wenn ein letzter Ordner bekannt ist, diesen als Basis nutzen
                    if (appSettings.lastExportFolder.toString() !== "") {
                        exportDialog.currentFolder = appSettings.lastExportFolder
                        // WICHTIG: Bei gesetztem currentFolder den Dateinamen sauber anhängen
                        let folderStr = appSettings.lastExportFolder.toString()
                        if (!folderStr.endsWith("/")) {
                            folderStr += "/"
                        }
                        exportDialog.selectedFile = folderStr + encodeURIComponent(fileName)
                    } else {
                        exportDialog.selectedFile = fileName
                    }

                    exportDialog.open()
                }
            } // saveButton

        } // pageSaveFiles

        Page {
            id: pageFolder

            Button {
                id: folderButton
                text: qsTr("QML FolderDialog")

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                width: 240
                onClicked: {
                    onClicked: folderDialog.open()
                }
            } // folderButton

            Label {
                id: lastExportFolderLabel
                anchors.top: folderButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                text: qsTr("Last Export Folder: ")+appSettings.lastExportFolder
            } // lastExportFolderLabel

            Label {
                id: lastImportFolderLabel
                anchors.top: lastExportFolderLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                text: qsTr("Last Export Folder: ")+appSettings.lastImportFolder
            } // lastImportFolderLabel

            Button {
                id: resetFolderSettings
                text: qsTr("reset Folder Settings")

                anchors.top: lastImportFolderLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 48
                width: 240
                onClicked: {
                    onClicked: {
                        appSettings.lastExportFolder = ""
                        appSettings.lastImportFolder = ""
                    }

                }
            } // resetFolderSettings
        } // pageFolder

    } // swipeView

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
            model: [qsTr("Home"), qsTr("Select"), qsTr("Save"),qsTr("Folder")]
                TabButton {
                    text: modelData
                    width: tabBar.width/(tabButtonRepeater.model.length)
                }
        } // tab repeater
    } // footer

    Settings {
        id: appSettings
        category: "FileDialogs"
        property url lastExportFolder
        property url lastImportFolder
    }

    // --- WORKFLOW 1: Mehrere Dateien öffnen & intern speichern ---  
    FileDialog {
            id: importDialog
            title: "Dateien auswählen"
            fileMode: FileDialog.OpenFiles
            // we dont need filters
            // nameFilters: ["Bilder & Dokumente (*.png *.jpg *.pdf)", "Alle Dateien (*)"]
            currentFolder: appSettings.lastImportFolder

            onAccepted: {
                // Ordner für das nächste Mal merken
                if (currentFolder.toString() !== "") {
                    appSettings.lastImportFolder = currentFolder
                }
                // selectedFiles ist eine Liste von QUrl-Objekten
                fileHelper.importFilesToAppStorage(selectedFiles)
            }
        }

    // --- WORKFLOW 2: Interne Datei exportieren (SaveFile) ---
    FileDialog {
            id: exportDialog
            title: "Datei speichern unter"
            fileMode: FileDialog.SaveFile

            onAccepted: {
                if (currentFolder.toString() !== "") {
                    appSettings.lastExportFolder = currentFolder
                }
                // selectedFile ist die Ziel-URL (auf Android meist content://..., auf iOS file://...)
                fileHelper.exportInternalFile("/pfad/zur/internen/my-logo.png", selectedFile)
            }
        }

    // --- NOT really used yet - helpful to go thru folder tree or create folders ----
    FolderDialog {
        id:folderDialog
        title: "Folder"
        onAccepted: {
            //
        }
    }

    // Fehler-Listener für C++ FileHelper
        Connections {
            target: fileHelper

            function onFileOperationFailed(title, message) {
                errorDialog.title = title
                errorDialog.text = message
                errorDialog.open()
            }
        }

        // Native Fehlermeldung (nutzt unter Android/iOS den System-Alert)
        MessageDialog {
            id: errorDialog
            buttons: MessageDialog.Ok
        }

}