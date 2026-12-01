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

    // S I Z E   A N D   O R I E N T A T I O N
    // QML Singleton AppState has no access to Screen.orientation
    // or ApplicationWindow width and height
    // We need these values from other Pages, Popups,...
    // So we watch it here and set the corresponding values in AppState
    onWidthChanged: {
        AppState.appWidth = width
    }
    onHeightChanged: {
        AppState.appHeight = height
    }
    // Portrait Qt.PortraitOrientation: 1
    // Landscape Qt.LandscapeOrientation: 2
    // Portrait Invers Qt.InvertedPortraitOrientation: 4
    // Landscape Invers Qt.InvertedLandscapeOrientation: 8
    // Hint: on iOS inverted is only working on 6.9.2+
    // see QTBUG-137249
    Screen.onOrientationChanged: {
        console.log("appWindow Screen.Orientation Changed: ",
                            Screen.orientation)
        AppState.appOrientation = Screen.orientation
    }
    // F L A G S
    // NoTitleBarBackgroundHint needed for macOS
    // don't forget to set QT.Window
    // see discussions at QTBUG-135808
    flags: Qt.Window | Qt.ExpandedClientAreaHint | Qt.NoTitleBarBackgroundHint

    // S A F E    A R E A
    // see also discussions about Expanded Client Areas: QTBUG-135808
    onSafeAreaMarginsChanged: {
        console.log("appWindow onSafeAreaMarginsChanged")
        safeAreaTimer.start()
    }
    // without using the timer we won't get correct SafeArea margins
    // when rotating the device on Android or iOS
    Timer {
        id: safeAreaTimer
        repeat: false
        interval: 200
        onTriggered: {
            appWindow.updateSafeArea()
        }
    } // safeAreaTimer

    // C O N F I G   A N D   S E T T I N G S

    property int myStatusbarCholorScheme : Qt.ColorScheme.Dark

    // COLORIZE non safe areas
    // Hint: header toolbar uses default background Material.primaryColor
    // see below headerToolbarBackground HowTo set Toolbar different to StatusBar

    // nonSafeAreaStatusBarColor only is in-use if you don't have a header Toolbar
    // per ex. with TabBar or custom toolbars or 'none'
    // with ToolBar in header we can set background different to StatusBar
    property color headerToolBarColor: Qt.lighter(Material.primaryColor, 1.1)

    // Our defaults will colorize all non Safe Areas same:
    property color nonSafeAreaStatusBarColor: Material.primaryColor
    property color nonSafeAreaBottomColor: Material.primaryColor
    property color nonSafeAreaLeftColor: Material.primaryColor
    property color nonSafeAreaRightColor: Material.primaryColor

    // TOOLBAR, TABBAR or nothing
    // a simple switch to test different situations / configurations
    // perhaps later we'll add more...
    // see headerLoader and footerLoader below
    // "none" | "toolbar" | "tabbar"
    property string headerType: "none" // "toolbar"// "toolbar" // "tabbar" //
    // "none" | "toolbar"
    property string footerType: "toolbar" // "none"

    // PADDINGS
    // set one or more paddings to 0,
    // if you need access to the non safe areas
    // then you're responsible to respect non safe areas ...
    // if you rely on all values from SafeArea without changes
    // you can leave the paddings as-is
    // if you adjust the reported values as I do in AppState (QML Singleton)
    // calculate the paddings:
    topPadding: AppState.safeAreaTop +
                ( headerType === "toolbar" ? 48
                                           : headerType === "tabbar" ? 48
                                                                     : 0 )
    bottomPadding: AppState.safeAreaBottom +
                   ( footerType === "toolbar" ? 48
                                              : 0 )
    leftPadding: AppState.safeAreaLeft
    rightPadding: AppState.safeAreaRight

    // Hint: In Android Portrait the NavigationBar is part of SafeAreaBottom
        // and in Landscape SafeAreaLeft or Right
        // ATM no special handling here

    // B A C K G R O U N D
    // we don't need to do anything with the background,
    // if a TabBar Control is used and the System StatusBar
    // should be colorized and use same background.

    // expandedClientAreasBackground is the background of
    // the expanded area covering StatusBar, headerToolBar
    // and all non-Safe-Areas on Left, Right, Bottom
    background: Rectangle {
        id: expandedClientAreasBackground

        // non-safe area: System StatusBar
        // you must colorize System StatusBar by yourself if no headerToolBar used
        // using a ToolBar in header the ToolBar is responsible
        // to colorize ToolBar and SystemStatusBar (see headerToolbarBackground)
        // Hint: on ios in Landscape there's no SystemStatusBar
        Rectangle {
            id: nonSafeStatusBarBackground
            width: parent.width
            height: AppState.safeAreaTop
            color: appWindow.nonSafeAreaStatusBarColor
        } // nonSafeStatusBarBackground

        // bottom non-safe area
        // probably not on Android in Landscape
        // Android in Portrait shows virtual keys
        // on ios at bottom: always the line to drag the App
        Rectangle {
            id: nonSafeBottomBackground
            anchors.bottom: parent.bottom
            width: parent.width
            height: AppState.safeAreaBottom
            color: appWindow.nonSafeAreaBottomColor
        } // nonSafeBottomBackground

        // left side non-safe area
        // normally only visible in landscape
        Rectangle {
            id: nonSafeLeftBackground
            anchors.top: parent.top
            anchors.topMargin: AppState.safeAreaTop
            anchors.left: parent.left
            width: AppState.safeAreaLeft
            height: parent.height //- AppState.safeAreaTop - AppState.safeAreaBottom
            color: appWindow.nonSafeAreaLeftColor
        } // nonSafeLeftBackground

        // right side non-safe area
        // normally only visible in landscape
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


    // switching styleHint doesn't work reliable without the timer
    // curios: switch from Dark (white text) to Light (black text)
    // works well for Statusbar and ToolBar
    // switch from Light to Black
    // Statusbar gets white text again, Toolbar not ????
    // Hiding/showing ToolBar fixes this
    // so as workaround switch to 'none' and back to 'toolbar'
    // there's a short flicker TODO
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
        console.log("safe TBLR",AppState.safeAreaTop,AppState.safeAreaBottom,AppState.safeAreaLeft,AppState.safeAreaRight)
        console.log("appWindow padding TBLR",appWindow.topPadding, appWindow.bottomPadding, appWindow.leftPadding, appWindow.rightPadding)
    }

    Component.onCompleted: {
            console.log("appWindow Component onCompleted, init size, orientation, SafeArea")
            // set initial values for size, orientation, SafeArea and colorScheme in AppState Singleton
            initSizeAndOrientation()
            // our default Material.primary color is Teal,
            // used as background for System StatusBar
            // Teal needs white textcolor, so ColorScheme Dark is set
            // see materialButton and myMaterialMenu to test other colors
            // Qt 6.10.1: without the Timer it seems to work on Android,
            // but not always on iOS to set the colorScheme
            // Application.styleHints.colorScheme = appWindow.myStatusbarCholorScheme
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
    // ######## end of SafeAreas #######

    property int index_PNG: 0
    property int index_JPEG: 1
    property int index_DOCX: 2
    property int index_PDF: 3

    property var theModel: ["Image (PNG)","Image (JPEG)", "Document (DOCX)", "PDF"]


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
                text: qsTr("use the native FileDialog from QML.\n")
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
            // ComboBox {
            //     id: sendSwitch
            //     model: theModel
            //     currentIndex: 0
            //     anchors.top: parent.top // Qt.platform.os === "android"? sendJNISwitch.bottom : parent.top
            //     anchors.left: parent.left
            //     anchors.leftMargin: 24
            //     anchors.topMargin: appWindow.useAltImpl? 32 : 12
            //     anchors.right: sendButtonWResult.right
            // }

            Button {
                id: saveButton
                text: qsTr("Save File")
                anchors.top: parent.top
                anchors.leftMargin: 24
                anchors.topMargin: 24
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