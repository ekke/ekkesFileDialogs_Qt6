// (c) 2026 Ekkehard Gentz (ekke) @ekkescorner
// my blog about Qt for mobile: http://ekkes-apps.org
// see also /COPYRIGHT and /LICENSE
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Dialogs
import QtCore // Für StandardPaths

// this app has some support of SafeAreas, but wasn't much time spent for
// to learn more about Qt and SafeAreas:
// https://github.com/ekke/ekkesTestStatusBar

ApplicationWindow {
    width: 400
    height: 300
    visible: true

    id: appWindow
    visible: true
    width: 640
    height: 480
    title: qsTr("Share Examples")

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

    // some request ids to test
    // in real-life apps you would use customerNumber, orderId, workflowId or similoar values to identify the context when getting a value back
    property int request_NO_RESPONSE_IMAGE: 0;
    property int request_NO_RESPONSE_PDF: -1;
    property int request_NO_RESPONSE_JPEG: -2;
    property int request_NO_RESPONSE_DOCX: -3;

    property int request_EDIT_FILE_IMAGE: 42;
    property int request_EDIT_FILE_PDF: 44;
    property int request_EDIT_FILE_JPEG: 45;
    property int request_EDIT_FILE_DOCX: 46;

    property int request_VIEW_FILE_IMAGE: 22;
    property int request_VIEW_FILE_PDF: 21;
    property int request_VIEW_FILE_JPEG: 23;
    property int request_VIEW_FILE_DOCX: 24;

    property int request_SEND_FILE_IMAGE: 11;
    property int request_SEND_FILE_PDF: 10;
    property int request_SEND_FILE_JPEG: 12;
    property int request_SEND_FILE_DOCX: 13;

    property int index_PNG: 0
    property int index_JPEG: 1
    property int index_DOCX: 2
    property int index_PDF: 3

    property var theModel: ["Image (PNG)","Image (JPEG)", "Document (DOCX)", "PDF"]

    property bool useAltImpl: false // now always false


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
            Image {
                id: image0
                anchors.top: parent.top
                anchors.right: parent.right
                sourceSize.width: 160
                MouseArea {
                    anchors.fill: parent
                    onClicked:  {
                        image0.source = ""
                    }
                }
            }
            Label {
                id: titleLabel
                text: qsTr("Welcome to ekke's Share Example App")
                wrapMode: Label.WordWrap
                anchors.top: image0.bottom
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: infoLabel
                text: qsTr("Swipe through Pages or TabBar to Share Text or to Send / View / Edit File (PNG, JPEG, TXT, DOCX, PDF)")
                wrapMode: Label.WordWrap
                anchors.top: titleLabel.bottom
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: reverseLabel
                text: qsTr("Sharing the reverse Way from other Apps to our App:\nGoTo the Page where you want to get the file.\nSwitch to another App, share File with our Example App.\nSingle Image should appear on current Page, other Filetypes or more Files should open a Popup")
                wrapMode: Label.WordWrap
                anchors.top: infoLabel.bottom // Qt.platform.os === "android"? androidInfoLabel.bottom : infoLabel.bottom
                anchors.left: parent.left
                anchors.topMargin: 24
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: permissionLabel
                visible: Qt.platform.os === "android"
                text: qsTr("To receive Files from other Apps you need WRITE_EXTERNAL_STORAGE Permission. This App will ask you if Permission not set yet.\n")
                wrapMode: Label.WordWrap
                anchors.top: reverseLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: dialogLabel
                text: qsTr("Instead of calling our App from other Apps to get files, we can also use the native FileDialog from QML.\nExample implemented at VIEW Page.\n")
                color: Material.primaryColor
                wrapMode: Label.WordWrap
                anchors.top: permissionLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
            Label {
                id: manageFilesLabel
                visible: Qt.platform.os === "android"
                text: qsTr("The App also includes an example HowTo grant access to MANAGE_EXTERNAL_STORAGE.\nsee this main.qml Component.onClompeted\n")
                color: Material.accentColor
                wrapMode: Label.WordWrap
                anchors.top: dialogLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
            }
        }

        Page {
            id: pageTextUrl
            Button {
                id: shareButton
                text: qsTr("Share Text and Url")
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                onClicked: {
                    shareUtils.share("Qt","http://qt.io")
                }
            }
            Image {
                id: image1
                anchors.top: parent.top
                anchors.right: parent.right
                sourceSize.width: 160
                MouseArea {
                    anchors.fill: parent
                    onClicked:  {
                        image1.source = ""
                    }
                }
            }
        }

        Page {
            id: pageSend
            ComboBox {
                id: sendSwitch
                model: theModel
                currentIndex: 0
                anchors.top: parent.top // Qt.platform.os === "android"? sendJNISwitch.bottom : parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: appWindow.useAltImpl? 32 : 12
                anchors.right: sendButtonWResult.right
            }
            Button {
                id: sendButton
                text: Qt.platform.os === "android"? qsTr("Send File\n(no feedback)") : qsTr("Send File")
                onClicked: {
                    if(sendSwitch.currentIndex === index_PNG) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_IMAGE), "Send File", "image/png", request_NO_RESPONSE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_JPEG) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_JPEG), "Send File", "image/jpeg", request_NO_RESPONSE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_DOCX) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_DOCX), "Send File", "", request_NO_RESPONSE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_PDF) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_PDF), "Send File", "application/pdf", request_NO_RESPONSE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: sendSwitch.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Button {
                id: sendButtonWResult
                text: Qt.platform.os === "android"? qsTr("Send File with Result\n(recommended)") : qsTr("Send File with RequestId\n(recommended)")
                onClicked: {
                    if(sendSwitch.currentIndex === index_PNG) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_SEND_FILE_IMAGE), "Send File", "image/png", request_SEND_FILE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_JPEG) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_SEND_FILE_JPEG), "Send File", "image/jpeg", request_SEND_FILE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_DOCX) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_SEND_FILE_DOCX), "Send File", "", request_SEND_FILE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(sendSwitch.currentIndex === index_PDF) {
                        shareUtils.sendFile(copyFileFromAppDataIntoDocuments(request_SEND_FILE_PDF), "Send File", "application/pdf", request_SEND_FILE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: sendButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Image {
                id: image2
                anchors.top: parent.top
                anchors.right: parent.right
                sourceSize.width: 160
                MouseArea {
                    anchors.fill: parent
                    onClicked:  {
                        image2.source = ""
                    }
                }
            }
        }

        Page {
            id: pageView
            ComboBox {
                id: viewSwitch
                model: theModel
                currentIndex: 0
                anchors.top: parent.top // Qt.platform.os === "android"? viewJNISwitch.bottom : parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: appWindow.useAltImpl? 32 : 12
                anchors.right: viewButtonWResult.right
            }
            Button {
                id: viewButton
                text: Qt.platform.os === "android"? qsTr("View File\n(no feedback)") : qsTr("View File")
                onClicked: {
                    if(viewSwitch.currentIndex === index_PNG) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_IMAGE), "Send File", "image/png", request_NO_RESPONSE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_JPEG) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_JPEG), "Send File", "image/jpeg", request_NO_RESPONSE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_DOCX) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_DOCX), "Send File", "", request_NO_RESPONSE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_PDF) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_PDF), "Send File", "application/pdf", request_NO_RESPONSE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: viewSwitch.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Button {
                id: viewButtonWResult
                text: Qt.platform.os === "android"? qsTr("View File with Result\n(recommended)") : qsTr("View File with RequestId\n(recommended)")
                onClicked: {
                    if(viewSwitch.currentIndex === index_PNG) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_VIEW_FILE_IMAGE), "View File", "image/png", request_VIEW_FILE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_JPEG) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_VIEW_FILE_JPEG), "View File", "image/jpeg", request_VIEW_FILE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_DOCX) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_VIEW_FILE_DOCX), "View File", "", request_VIEW_FILE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(viewSwitch.currentIndex === index_PDF) {
                        shareUtils.viewFile(copyFileFromAppDataIntoDocuments(request_VIEW_FILE_PDF), "View File", "application/pdf", request_VIEW_FILE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: viewButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Button {
                id: viewButtonCheckMime
                text: Qt.platform.os === "android"? qsTr("Check MimeType for VIEW") : qsTr("Check MimeType for VIEW\n(not used yet on iOS)")
                property var theMimeTypes: ["image/png","image/jpeg","application/vnd.openxmlformats-officedocument.wordprocessingml.document","application/pdf"]
                property string mimeType: theMimeTypes[viewSwitch.currentIndex]
                onClicked: {
                    var verified = shareUtils.checkMimeTypeView(mimeType)
                    if(verified) {
                        popup.labelText = "success:\nApps available to View\n"+mimeType
                        popup.open()
                    } else {
                        popup.labelText = "sorry:\nNO Apps available to View\n"+mimeType
                        popup.open()
                    }
                }
                anchors.top: viewButtonWResult.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Label {
                id: fileDialogLabel
                text: qsTr("View (read/copy) Files using native FileDialog.\nAttention\nAndroid: watch requestCode 1305 in QShareActivity.java onActivityResult()\nIOS: fileUrl must be converted to local file to be used in CPP")
                color: Material.primaryColor
                wrapMode: Label.WordWrap
                anchors.top: viewButtonCheckMime.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: 24
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }

            // Qt 6.12: FileDialog should work with Android and iOS finally :)
            FileDialog {
                id: myFileDialog
                title: qsTr("Select a File")

                // not in 6.6 selectExisting: true

                // 5.15: selectFolder: false
                // 6.6: use FolderDialog for Folders

                // 5.15: selectMultiple: true

                // Qt 6.6: fileMode: FileDialog.OpenFile // opens one selected file
                fileMode: FileDialog.OpenFiles // select and open multiple Files
                // fileMode: FileDialog.SaveFile // save a file

                // to make it simpler in this example we only deal with the first selected file
                // Qt 6.12: multi files can be used on Android and iOS
                // older Qt Versions only worked on Android
                // new in 6.6:
                options: FileDialog.ReadOnly // 6.6: then it's not allowed to create directories

                // 5.15: folder: Qt.platform.os === "ios"? shortcuts.pictures:""
                // 6.6: StandardPaths.standardLocations(StandardPaths.PicturesLocation)[0] gives error StandardPaths is not defined
                // Qt 6.12: ios seems also to work without PicturesLocation
                currentFolder: Qt.platform.os === "ios"? StandardPaths.standardLocations(StandardPaths.PicturesLocation)[0] : ""
                onAccepted: {
                    // 5.15: fileUrl or fileUrls
                    // 6.6: selectedFile or selectedFiles
                    if(selectedFiles.length) {
                        console.log("we selected: ", selectedFiles[0])
                        // hint: on IOS the fileUrl must be converted to local file
                        // to be understood by CPP see shareUtils.verifyFileUrl
                        if(shareUtils.verifyFileUrl(selectedFiles[0])) {
                            console.log("YEP: the file exists")
                            popup.labelText = qsTr("The File exists and can be accessed\n%1").arg(selectedFiles[0])
                                    + " (" + shareUtils.verifyFileName(selectedFiles[0])+")"

                            popup.open()
                            // it's up to you to copy the file, display image, etc
                            // here we only check if File can be accessed or not
                            return
                        } else {
                            if(Qt.platform.os === "ios") {
                                popup.labelText = qsTr("The File CANNOT be accessed.\n%1").arg(selectedFiles[0])
                            } else {
                                // Attention with Spaces or Umlauts in FileName if 5.15.14
                                // see https://bugreports.qt.io/browse/QTBUG-114435
                                // and workaround for SPACES: https://bugreports.qt.io/browse/QTBUG-112663
                                // spaces/umlauts issues should be fixed in 6.6

                                popup.labelText = qsTr("The File CANNOT be accessed.\nFile Names with spaces or Umlauts please wait for Qt 5.15.15\n%1").arg(selectedFiles[0])
                            }
                            popup.open()
                        }
                    } else {
                        console.log("no file selected")
                    }
                }
            } // myFileDialog
            Button {
                id: fileDialogButton
                text: qsTr("Select File from FileDialog")
                anchors.top: fileDialogLabel.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                onClicked: {
                    myFileDialog.open()
                }
            }
            FolderDialog {
                id: myFolderDialog
                title: qsTr("Select a Folder")
                onAccepted: {
                    mySaveFileDialog.selectedFile = myFileDialog.selectedFile
                    mySaveFileDialog.open()
                }
            }
            Button {
                id: folderDialogButton
                text: qsTr("Select Folder from FolderDialog")
                anchors.top: fileDialogButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                onClicked: {
                    myFolderDialog.open()
                }
            }
            FileDialog {
                id: mySaveFileDialog
                title: qsTr("Save a File into Folder")
                fileMode: FileDialog.SaveFile
                onAccepted: {
                    console.log("we selected: ", selectedFile)
                }
            }
            Button {
                id: saveFileDialogButton
                text: qsTr("Save File into Folder")
                anchors.top: folderDialogButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
                onClicked: {

                    // if we do it without an extra FolderDialog before
                    mySaveFileDialog.selectedFile = "my-logo.png"


                    // mySaveFileDialog.selectedFile = shareUtils.urlToLocalFile(myFileDialog.selectedFile)
                    // console.log("as local file from saveFile dialog:",mySaveFileDialog.selectedFile)

                    //

                    // mySaveFileDialog.open(mySaveFileDialog.selectedFile)
                    mySaveFileDialog.open()
                }
            }


            Button {
                id: servicesButton
                text: qsTr("QDesktopServices")
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.rightMargin: 24
                //anchors.topMargin: 24
                onClicked: {
                    if(viewSwitch.currentIndex === index_PNG) {
                        myApp.openUrl(request_NO_RESPONSE_IMAGE)
                        return
                    }
                    if(viewSwitch.currentIndex === index_JPEG) {
                        myApp.openUrl(request_NO_RESPONSE_JPEG)
                        return
                    }
                    if(viewSwitch.currentIndex === index_DOCX) {
                        myApp.openUrl(request_NO_RESPONSE_DOCX)
                        return
                    }
                    if(viewSwitch.currentIndex === index_PDF) {
                        myApp.openUrl(request_NO_RESPONSE_PDF)
                        return
                    }
                }
            }

            Image {
                id: image3
                anchors.top: parent.top
                anchors.right: parent.right
                sourceSize.width: 160
                MouseArea {
                    anchors.fill: parent
                    onClicked:  {
                        image3.source = ""
                    }
                }
            }
        }

        Page {
            id: pageEdit
            ComboBox {
                id: editSwitch
                model: theModel
                currentIndex: 0
                anchors.top: parent.top // Qt.platform.os === "android"? editJNISwitch.bottom : parent.top
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: appWindow.useAltImpl? 32 : 12
                anchors.right: editButtonWResult.right
            }
            Button {
                id: editButton
                text: Qt.platform.os === "android"? qsTr("Edit File\n(no feedback)") : qsTr("Edit File")
                onClicked: {
                    if(editSwitch.currentIndex === index_PNG) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_IMAGE), "Edit File", "image/png", request_NO_RESPONSE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_JPEG) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_JPEG), "Edit File", "image/jpeg", request_NO_RESPONSE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_DOCX) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_DOCX), "Edit File", "", request_NO_RESPONSE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_PDF) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_NO_RESPONSE_PDF), "Edit File", "application/pdf", request_NO_RESPONSE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: editSwitch.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Button {
                id: editButtonWResult
                text: Qt.platform.os === "android"? qsTr("Edit File with Result\n(recommended)") : qsTr("Edit File with RequestId\n(recommeded)")
                onClicked: {
                    if(editSwitch.currentIndex === index_PNG) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_EDIT_FILE_IMAGE), "Edit File", "image/png", request_EDIT_FILE_IMAGE, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_JPEG) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_EDIT_FILE_JPEG), "Edit File", "image/jpeg", request_EDIT_FILE_JPEG, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_DOCX) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_EDIT_FILE_DOCX), "Edit File", "", request_EDIT_FILE_DOCX, appWindow.useAltImpl)
                        return
                    }
                    if(editSwitch.currentIndex === index_PDF) {
                        shareUtils.editFile(copyFileFromAppDataIntoDocuments(request_EDIT_FILE_PDF), "Edit File", "application/pdf", request_EDIT_FILE_PDF, appWindow.useAltImpl)
                        return
                    }
                }
                anchors.top: editButton.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Button {
                id: editButtonCheckMime
                text: Qt.platform.os === "android"? qsTr("Check MimeType for EDIT") : qsTr("Check MimeType for EDIT\n(not used yet on iOS)")
                property var theMimeTypes: ["image/png","image/jpeg","application/vnd.openxmlformats-officedocument.wordprocessingml.document","application/pdf"]
                property string mimeType: theMimeTypes[editSwitch.currentIndex]
                onClicked: {
                    var verified = shareUtils.checkMimeTypeEdit(mimeType)
                    if(verified) {
                        popup.labelText = "success:\nApps available to Edit\n"+mimeType
                        popup.open()
                    } else {
                        popup.labelText = "sorry:\nNO Apps available to Edit\n"+mimeType
                        popup.open()
                    }
                }
                anchors.top: editButtonWResult.bottom
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.topMargin: 24
            }
            Image {
                id: image4
                anchors.top: parent.top
                anchors.right: parent.right
                sourceSize.width: 160
                MouseArea {
                    anchors.fill: parent
                    onClicked:  {
                        image4.source = ""
                    }
                }
            }
        }
        Component.onCompleted: {
            // to get access to all files you need a special permission
            // add <uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/> to your Manifest
            // then ask user to get full access
            // HINT: if you want to deploy your app via Play Store, you have to ask Google to use this permission
            // per ex. an app like a FileManager could be valid
            // if your business app is running inside a MDM, you don't need to ask Google
            if(Qt.platform.os === "android") {
                myApp.accessAllFiles()
            }
        }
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
            model: [qsTr("Home"), qsTr("Text"), qsTr("Send"), qsTr("View"), qsTr("Edit")]
                TabButton {
                    text: modelData
                    width: tabBar.width/(tabButtonRepeater.model.length)
                }
        } // tab repeater
    } // footer





    // --- WORKFLOW 1: Mehrere Dateien öffnen & intern speichern ---
    FileDialog {
        id: importDialog
        title: "Dateien auswählen"
        fileMode: FileDialog.OpenFiles
        nameFilters: ["Bilder & Dokumente (*.png *.jpg *.pdf)", "Alle Dateien (*)"]

        onAccepted: {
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
            // selectedFile ist die Ziel-URL (auf Android meist content://..., auf iOS file://...)
            fileHelper.exportInternalFile("/pfad/zur/internen/my-logo.png", selectedFile)
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 16

        Button {
            text: "Dateien importieren (OpenFiles)"
            onClicked: importDialog.open()
        }

        Button {
            text: "Logo speichern (SaveFile)"
            onClicked: {
                // Dateinamen vor dem Öffnen vorbelegen
                let baseDir = StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
                exportDialog.selectedFile = baseDir + "/my-logo.png"
                exportDialog.open()
            }
        }
    }
}