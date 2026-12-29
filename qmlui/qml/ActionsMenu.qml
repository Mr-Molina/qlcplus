/*
  Q Light Controller Plus
  ActionsMenu.qml

  Copyright (c) Massimo Callegari

  Licensed under the Apache License, Version 2.0 (the "License");
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

      http://www.apache.org/licenses/LICENSE-2.0.txt

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an "AS IS" BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import org.qlcplus.classes 1.0
import "."

Popup
{
    id: menuRoot
    padding: 4

    property var submenuItem: null
    property int flagSize: 22

    /** On small screens (7 inches or below) there is not enough vertical space
      * for the whole menu, so the file entries are grouped into a "File" submenu */
    property bool compactMode: qlcplus.smallScreen

    onClosed: submenuItem = null

    /** Hover handler for the file entries. In compact mode they live inside the
      * "File" submenu, which has to stay open while browsing them */
    function fileEntryEntered(item)
    {
        submenuItem = item ? item : (compactMode ? fileMenu : null)
    }

    /** Project actions. These are also reachable through the global keyboard
      * shortcuts handled by ContextManager::handleKeyPress, so they must not
      * assume this menu is currently open */
    function handleNewAction()
    {
        if (qlcplus.docModified)
        {
            saveFirstPopup.action = "#NEW"
            saveFirstPopup.open()
        }
        else
            qlcplus.newWorkspace()
    }

    function handleOpenAction()
    {
        if (qlcplus.docModified)
        {
            saveFirstPopup.action = "#OPEN"
            saveFirstPopup.open()
        }
        else
            openDialog(App.OpenMode)
    }

    function handleSaveAction()
    {
        if (qlcplus.fileName())
            qlcplus.saveWorkspace(qlcplus.fileName())
        else
            openDialog(App.SaveAsMode)
    }

    function handleSaveAsAction()
    {
        openDialog(App.SaveMode)
    }

    /** Open a project or fixture file, e.g. dropped onto the main window.
      * Goes through the same "unsaved changes" guard as the File menu */
    function openFile(url)
    {
        var path = url.toString()

        if (path.endsWith("qxf") || path.endsWith("d4"))
        {
            qlcplus.loadFixture(path)
            return
        }

        if (qlcplus.docModified)
        {
            saveFirstPopup.action = path
            saveFirstPopup.open()
        }
        else
        {
            qlcplus.loadWorkspace(path)
        }
    }

    function saveBeforeExit()
    {
        saveFirstPopup.action = "#EXIT"
        saveFirstPopup.open()
    }

    function setLanguage(lang)
    {
        qlcplus.setLanguage(lang)
        menuRoot.close()
    }

    property string dialogTitle
    property url dialogCurrentFolder: qlcplus.workingPath
    property url dialogSelectedFile
    property var dialogNameFilters: [ qsTr("QLC+ files") + " (*.qxw *.qxf)", qsTr("All files") + " (*)" ]
    property int dialogFileMode: FileDialog.OpenFile
    property int dialogOpMode: App.OpenMode
    property var androidDialog: null

    function openDialog(opMode)
    {
        dialogOpMode = opMode
        switch (dialogOpMode)
        {
            case App.OpenMode:
                dialogTitle = qsTr("Open a file")
                dialogFileMode = FileDialog.OpenFile
            break
            case App.SaveMode:
            case App.SaveAsMode:
                dialogTitle = qsTr("Save project as...")
                dialogFileMode = FileDialog.SaveFile
            break
            case App.ImportMode:
                dialogTitle = qsTr("Import from project")
            break
        }

        if (Qt.platform.os === "linux")
            customDialog.open()
        else if (Qt.platform.os === "android")
        {
            /* Created on demand (not declared) so other platforms never
               load Qt.labs.platform. See AndroidFileDialog.qml */
            if (androidDialog === null)
            {
                androidDialog = Qt.createComponent("qrc:/AndroidFileDialog.qml").createObject(menuRoot)
                androidDialog.fileAccepted.connect(function(selected) {
                    dialogSelectedFile = selected
                    handleAccept()
                })
            }
            androidDialog.title = dialogTitle
            androidDialog.saveMode = (dialogFileMode === FileDialog.SaveFile)
            androidDialog.open()
        }
        else
            nativeDialog.open()
    }

    function handleAccept()
    {
        console.log("Selected file: " + dialogSelectedFile)

        switch (dialogOpMode)
        {
            case App.OpenMode:
            {
                if (dialogSelectedFile.toString().endsWith("qxf") ||
                    dialogSelectedFile.toString().endsWith("d4"))
                    qlcplus.loadFixture(dialogSelectedFile)
                else
                    qlcplus.loadWorkspace(dialogSelectedFile)
                qlcplus.workingPath = dialogCurrentFolder.toString()
            }
            break
            case App.SaveMode:
            case App.SaveAsMode:
            {
                qlcplus.saveWorkspace(dialogSelectedFile)

                if (saveFirstPopup.action == "#EXIT")
                    qlcplus.exit()
            }
            break
            case App.ImportMode:
            {
                if (qlcplus.loadImportWorkspace(dialogSelectedFile) === true)
                {
                    importLoader.source = ""
                    importLoader.source = "qrc:/PopupImportProject.qml"
                }
            }
            break
        }
    }

    FileDialog
    {
        id: nativeDialog
        title: dialogTitle
        fileMode: dialogFileMode
        currentFolder: "file:///" + dialogCurrentFolder
        nameFilters: dialogNameFilters

        onAccepted:
        {
            dialogSelectedFile = selectedFile
            dialogCurrentFolder = currentFolder
            handleAccept()
        }
    }


    PopupFolderBrowser
    {
        id: customDialog
        title: dialogTitle
        currentFolder: dialogCurrentFolder
        nameFilters: dialogNameFilters
        standardButtons: Dialog.Cancel |
            ((dialogOpMode === App.SaveMode | dialogOpMode === App.SaveAsMode) ? Dialog.Save : Dialog.Open)

        onAccepted:
        {
            dialogSelectedFile = currentFolder + folderSeparator() + selectedFile
            dialogCurrentFolder = currentFolder
            handleAccept()
        }
    }

    CustomPopupDialog
    {
        id: saveFirstPopup
        width: mainView.width / 2
        height: mainView.height / 3
        title: qsTr("Your project has changes")
        message: qsTr("Do you wish to save the current project first?\nChanges will be lost if you don't save them.")
        standardButtons: Dialog.Yes | Dialog.No | Dialog.Cancel

        property string action: ""

        onClicked: function(role)
        {
            if (role === Dialog.Yes)
            {
                if (qlcplus.fileName())
                {
                    console.log("YES clicked 1")
                    qlcplus.saveWorkspace(qlcplus.fileName())
                    if (action == "#EXIT")
                        qlcplus.exit()
                }
                else
                {
                    console.log("YES clicked 2")
                    //openDialog(App.SaveMode)
                    handleSaveAction()
                    if (action == "#EXIT")
                        return
                }
            }
            else if (role === Dialog.No)
            {
                if (action == "#OPEN")
                    openDialog(App.OpenMode)
                else if (action == "#NEW")
                    qlcplus.newWorkspace()
                else if (action == "#EXIT")
                    qlcplus.exit(true)
                else
                    qlcplus.loadWorkspace(action)
            }
            else if (role === Dialog.Cancel)
            {
                console.log("Cancel clicked")
            }

            action = ""
        }
    }

    background:
        Rectangle
        {
            radius: 6
            border.width: 1
            border.color: UISettings.borderColorDark
            color: UISettings.bgStrong
        }

    /* The "File" submenu, shown in compact mode.
       NOTE: it is deliberately NOT a child of fileMenuEntry, unlike the other
       submenus here. A ContextMenuEntry sibling below it in the column grabs
       the hover for the whole area, leaving only the first row of the submenu
       reachable. Parenting to menuRoot avoids that entirely.
       A Popup is not an Item, so the parent is its contentItem */
    SubMenu
    {
        id: fileMenu
        parent: menuRoot.contentItem
        x: actionsMenuEntries.width + 4
        y: fileMenuEntry.y
        // stay open while the recent files list, which belongs to one of the
        // entries inside here, is the active submenu
        visible: menuRoot.compactMode &&
                 (submenuItem === fileMenu || submenuItem === recentMenu)
    }

    Column
    {
        id: actionsMenuEntries
        width: 248

        /* On small screens the file entries are moved into this submenu.
           NOTE: the whole group is reparented as a single item on purpose.
           Reparenting the entries individually makes Column lay them out in
           reverse order, since the parent bindings evaluate bottom-up */
        ContextMenuEntry
        {
            id: fileMenuEntry
            visible: menuRoot.compactMode
            height: visible ? Math.max(28, iconHeight + 12) : 0
            faSource: FontAwesome.fa_folder_open
            entryText: qsTr("File")
            hasSubmenu: true
            onEntered: submenuItem = fileMenu

            onClicked:
            {
                if (Qt.platform.os === "android")
                    submenuItem = fileMenu
            }
        }

        Column
        {
            id: fileEntries
            width: parent.width
            parent: menuRoot.compactMode ? fileMenu.contentItem : actionsMenuEntries

            ContextMenuEntry
            {
                id: fileNew
                faSource: FontAwesome.fa_file_circle_plus
                entryText: qsTr("New project")
                shortcutText: "Ctrl+N"
                onClicked:
                {
                    handleNewAction()
                    menuRoot.close()
                }
                onEntered: fileEntryEntered(null)
            }

            ContextMenuEntry
            {
                id: fileOpen
                faSource: FontAwesome.fa_folder_open
                entryText: qsTr("Open file")
                shortcutText: "Ctrl+O"
                hasSubmenu: qlcplus.recentFiles && qlcplus.recentFiles.length > 0
                onClicked:
                {
                    handleOpenAction()
                    menuRoot.close()
                }
                onEntered: fileEntryEntered((qlcplus.recentFiles && qlcplus.recentFiles.length > 0) ? recentMenu : null)

                SubMenu
                {
                    id: recentMenu
                    parent: fileOpen
                    x: fileOpen.width
                    visible: submenuItem === recentMenu

                    Column
                    {
                        id: recentColumn
                        Repeater
                        {
                            model: qlcplus.recentFiles
                            delegate:
                                ContextMenuEntry
                                {
                                    entryText: modelData
                                    onClicked:
                                    {
                                        if (qlcplus.docModified)
                                        {
                                            saveFirstPopup.open()
                                            saveFirstPopup.action = entryText
                                        }
                                        else
                                        {
                                            menuRoot.close()
                                            qlcplus.loadWorkspace(entryText)
                                        }
                                    }
                                }
                            }
                    }
                }
            }

            ContextMenuEntry
            {
                id: fileSave
                faSource: FontAwesome.fa_floppy_disk
                entryText: qsTr("Save project")
                shortcutText: "Ctrl+S"
                onEntered: fileEntryEntered(null)

                onClicked:
                {
                    handleSaveAction()
                    menuRoot.close()
                }
            }

            ContextMenuEntry
            {
                id: fileSaveAs
                faSource: FontAwesome.fa_file_pen
                entryText: qsTr("Save project as...")
                shortcutText: "Ctrl+Shift+S"
                onEntered: fileEntryEntered(null)

                onClicked:
                {
                    handleSaveAsAction()
                    menuRoot.close()
                }
            }

            ContextMenuEntry
            {
                id: fileImport
                faSource: FontAwesome.fa_file_import
                entryText: qsTr("Import from project")
                onEntered: fileEntryEntered(null)

                onClicked:
                {
                    openDialog(App.ImportMode)
                    menuRoot.close()
                }

                Loader
                {
                    id: importLoader
                    onLoaded: item.open()

                    Connections
                    {
                        target: importLoader.item
                        function onClose()
                        {
                            importLoader.source = ""
                        }
                    }
                }
            }
        }

        Item
        {
            width: parent.width
            height: 9
            Rectangle
            {
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                width: parent.width - 16
                height: 1
                color: UISettings.borderColorDark
            }
        }

        RowLayout
        {
            height: Math.max(30, UISettings.listItemHeight + 4)
            width: parent.width
            spacing: 0

            ContextMenuEntry
            {
                Layout.fillWidth: true
                Layout.fillHeight: true
                faSource: FontAwesome.fa_rotate_left
                entryText: qsTr("Undo")
                tooltip: qsTr("Undo") + " (Ctrl+Z)"
                onEntered: submenuItem = null

                onClicked:
                {
                    menuRoot.close()
                    tardis.undoAction()
                }
            }
            Rectangle
            {
                Layout.preferredWidth: 1
                Layout.preferredHeight: parent.height - 10
                Layout.alignment: Qt.AlignVCenter
                color: UISettings.borderColorDark
            }
            ContextMenuEntry
            {
                Layout.fillWidth: true
                Layout.fillHeight: true
                faSource: FontAwesome.fa_rotate_right
                entryText: qsTr("Redo")
                tooltip: qsTr("Redo") + " (Ctrl+Shift+Z)"
                onEntered: submenuItem = null

                onClicked:
                {
                    menuRoot.close()
                    tardis.redoAction()
                }
            }
        }

        Item
        {
            width: parent.width
            height: 9
            Rectangle
            {
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                width: parent.width - 16
                height: 1
                color: UISettings.borderColorDark
            }
        }

        ContextMenuEntry
        {
            id: netEntry
            faSource: FontAwesome.fa_network_wired
            entryText: qsTr("Network")
            hasSubmenu: true
            onEntered: submenuItem = networkMenu

            onClicked:
            {
                if (Qt.platform.os === "android")
                    submenuItem = networkMenu
            }

            SubMenu
            {
                id: networkMenu
                parent: netEntry
                x: netEntry.width
                visible: submenuItem === networkMenu

                Column
                {
                    id: networkColumn
                    width: 180

                    ContextMenuEntry
                    {
                        id: startServer
                        faSource: FontAwesome.fa_diagram_project
                        entryText: qsTr("Server setup")

                        onClicked:
                        {
                            menuRoot.close()
                            pNetServer.open()
                        }

                        PopupNetworkServer
                        {
                            id: pNetServer
                            implicitWidth: Math.min(UISettings.bigItemHeight * 4, mainView.width / 3)
                        }
                    }

                    ContextMenuEntry
                    {
                        id: connectToServer
                        faSource: FontAwesome.fa_right_left
                        entryText: qsTr("Client setup")

                        onClicked:
                        {
                            menuRoot.close()
                            pNetClient.open()
                        }

                        PopupNetworkClient
                        {
                            id: pNetClient
                            implicitWidth: Math.min(UISettings.bigItemHeight * 4, mainView.width / 3)
                        }
                    }
                }
            }
        }

        ContextMenuEntry
        {
            faSource: FontAwesome.fa_hashtag
            entryText: qsTr("Address tool")
            onEntered: submenuItem = null
            onClicked:
            {
                close()
                addrToolDialog.open()
            }

            CustomPopupDialog
            {
                id: addrToolDialog
                width: mainView.width / 3.5
                title: qsTr("DMX Address tool")
                standardButtons: Dialog.Close

                contentItem:
                    DMXAddressTool { }
            }
        }

        ContextMenuEntry
        {
            id: uiConfig
            faSource: FontAwesome.fa_sliders
            entryText: qsTr("UI Settings")
            onEntered: submenuItem = null
            onClicked:
            {
                menuRoot.close()
                mainView.loadResource("qrc:/UISettingsEditor.qml")
            }
        }

        Item
        {
            width: parent.width
            height: 9
            Rectangle
            {
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                width: parent.width - 16
                height: 1
                color: UISettings.borderColorDark
            }
        }

        ContextMenuEntry
        {
            id: fullScreen
            faSource: FontAwesome.fa_maximize
            faColor: UISettings.fgLight
            entryText: qsTr("Toggle fullscreen")
            shortcutText: "Ctrl+F11"
            onEntered: submenuItem = null
            onClicked:
            {
                menuRoot.close()
                qlcplus.toggleFullscreen()
            }
        }

        ContextMenuEntry
        {
            id: langEntry
            faSource: FontAwesome.fa_earth_europe
            faColor: "#58A6FF"
            entryText: qsTr("Language")
            hasSubmenu: true
            onEntered: submenuItem = languageMenu

            onClicked:
            {
                if (Qt.platform.os === "android")
                    submenuItem = languageMenu
            }

            SubMenu
            {
                id: languageMenu
                parent: langEntry
                x: langEntry.width
                y: langEntry.height - height
                visible: submenuItem === languageMenu

                GridLayout
                {
                    id: languageColumn
                    columns: 2
                    columnSpacing: 4
                    rowSpacing: 0

                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_ca.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Catalan")
                        onClicked: setLanguage("ca_ES")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_nl.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Dutch")
                        onClicked: setLanguage("nl_NL")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_uk_us.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("English")
                        onClicked: setLanguage("en_EN")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_fr.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("French")
                        onClicked: setLanguage("fr_FR")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_de.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("German")
                        onClicked: setLanguage("de_DE")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_it.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Italian")
                        onClicked: setLanguage("it_IT")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_jp.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Japanese")
                        onClicked: setLanguage("ja_JP")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_pl.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Polish")
                        onClicked: setLanguage("pl_PL")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_ru.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Russian")
                        onClicked: setLanguage("ru_RU")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_es.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Spanish")
                        onClicked: setLanguage("es_ES")
                    }
                    ContextMenuEntry
                    {
                        Layout.fillWidth: true
                        imgSource: "qrc:/flag_ua.svg"
                        iconWidth: flagSize
                        iconHeight: 15
                        entryText: qsTr("Ukrainian")
                        onClicked: setLanguage("uk_UA")
                    }
                }
            }
        }

        ContextMenuEntry
        {
            id: info
            faSource: FontAwesome.fa_circle_info
            faColor: "#58A6FF"
            entryText: qsTr("About")
            onEntered: submenuItem = null
            onClicked:
            {
                menuRoot.close()
                infoPopup.open()
            }

            PopupAbout
            {
                id: infoPopup
                width: mainView.width / 2
            }
        }
    }
}

