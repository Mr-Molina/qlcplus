/*
  Q Light Controller Plus
  FixturesAndFunctions.qml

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
import QtQuick.Layouts

import "."

Rectangle
{
    id: fixtureAndFunctions
    objectName: "fixturesAndFunctions"
    anchors.fill: parent
    color: "transparent"

    // will be set later depending on currentView
    property string currentViewQML: ""
    property string previousView: ""

    // string holding the current view. Used by the C++ code
    // for dynamic items creation
    property string currentView: contextManager.currentSubContext

    Component.onCompleted:
    {
        switch (contextManager.currentSubContext)
        {
            case "UNIGRID":
                currentViewQML = "qrc:/UniverseGridView.qml"
            break
            case "DMX":
                currentViewQML = "qrc:/DMXView.qml"
            break
            case "2D":
                currentViewQML = "qrc:/2DView.qml"
            break
            case "3D":
                currentViewQML = "qrc:/3DView.qml"
            break
        }

        contextManager.updateFixturesCapabilities()
    }

    function enableContext(ctx, setChecked)
    {
        var item = null
        if (ctx === "UNIGRID")
            item = uniView
        else if (ctx === "DMX")
            item = dmxView
        else if (ctx === "2D")
            item = twodView
        else if (ctx === "3D")
            item = threedView

        if (item)
        {
            item.visible = true
            if (setChecked)
            {
                item.checked = true
                // The checked change drives loadContext(), which updates
                // both currentViewQML and currentSubContext consistently.
                return
            }
        }
        settingsButton.checked = false
    }

    function loadContext(checked, qmlres, ctx)
    {
        if (checked === false)
            return

        settingsButton.checked = false
        currentViewQML = qmlres
        contextManager.currentSubContext = ctx
    }

    function openAddFixtures()
    {
        leftPanel.openAddFixtures()
    }

    LeftPanel
    {
        id: leftPanel
        x: 0
        z: 5
        height: parent.height - (bottomPanel.visible ? bottomPanel.height : 0)
    }

    RightPanel
    {
        id: rightPanel
        x: parent.width - width
        z: 5
        height: parent.height - (bottomPanel.visible ? bottomPanel.height : 0)
    }

    BottomPanel
    {
        id: bottomPanel
        objectName: "bottomPanelItem"
        y: parent.height - height
        z: 8
        visible: false
    }

    Rectangle
    {
        id: centerView
        width: parent.width - leftPanel.width - rightPanel.width
        x: leftPanel.width
        height: parent.height - (bottomPanel.visible ? bottomPanel.height : 0)
        color: "transparent"

        Rectangle
        {
            id: viewToolbar
            width: parent.width
            height: Math.round(UISettings.iconSizeMedium * 1.15)
            z: 10
            readonly property bool compactMode: width < screenPixelDensity * UISettings.scalingFactor * 200
            gradient: Gradient
            {
                id: ffMenuGradient
                GradientStop { position: 0; color: UISettings.toolbarStartSub }
                GradientStop { position: 1; color: UISettings.toolbarEnd }
            }

            Rectangle
            {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: UISettings.borderColorDark
                z: 2
            }

            RowLayout
            {
                id: rowLayout1
                anchors.fill: parent
                anchors.leftMargin: Math.round(UISettings.uiSpacing * 0.5)
                anchors.rightMargin: UISettings.uiSpacing
                spacing: Math.max(2, Math.round(UISettings.uiSpacing * 0.5))
                ButtonGroup { id: ffMenuBarGroup }

                MenuBarEntry
                {
                    id: uniView
                    Layout.fillHeight: true
                    compact: viewToolbar.compactMode
                    faSource: FontAwesome.fa_table_cells
                    faColor: checked ? UISettings.toolbarSelectionSub : UISettings.fgLight
                    entryText: qsTr("Universe View")
                    checked: contextManager.currentSubContext === "UNIGRID"
                    checkedColor: UISettings.toolbarSelectionSub
                    bgGradient: ffMenuGradient
                    ButtonGroup.group: ffMenuBarGroup

                    onCheckedChanged: loadContext(checked, "qrc:/UniverseGridView.qml", "UNIGRID")
                    onRightClicked:
                    {
                        if (checked)
                            dmxView.checked = true
                        uniView.visible = false
                        contextManager.detachContext("UNIGRID")
                    }
                }
                MenuBarEntry
                {
                    id: dmxView
                    Layout.fillHeight: true
                    compact: viewToolbar.compactMode
                    visible: !ViewDMX.detached
                    faSource: FontAwesome.fa_chart_line
                    faColor: checked ? UISettings.toolbarSelectionSub : UISettings.fgLight
                    entryText: qsTr("DMX View")
                    checked: contextManager.currentSubContext === "DMX"
                    checkedColor: UISettings.toolbarSelectionSub
                    bgGradient: ffMenuGradient
                    ButtonGroup.group: ffMenuBarGroup

                    onCheckedChanged: loadContext(checked, "qrc:/DMXView.qml", "DMX")
                    onRightClicked:
                    {
                        if (checked)
                            uniView.checked = true

                        contextManager.detachContext("DMX")
                    }
                }
                MenuBarEntry
                {
                    id: twodView
                    Layout.fillHeight: true
                    compact: viewToolbar.compactMode
                    visible: !View2D.detached
                    faSource: FontAwesome.fa_display
                    faColor: checked ? UISettings.toolbarSelectionSub : UISettings.fgLight
                    entryText: qsTr("2D View")
                    checked: contextManager.currentSubContext === "2D"
                    checkedColor: UISettings.toolbarSelectionSub
                    bgGradient: ffMenuGradient
                    ButtonGroup.group: ffMenuBarGroup

                    onCheckedChanged: loadContext(checked, "qrc:/2DView.qml", "2D")
                    onRightClicked:
                    {
                        if (checked)
                            dmxView.checked = true

                        contextManager.detachContext("2D")
                    }
                }
                MenuBarEntry
                {
                    id: threedView
                    Layout.fillHeight: true
                    compact: viewToolbar.compactMode
                    visible: !View3D.detached && Qt.platform.os !== "android" && Qt.platform.os !== "ios"
                    faSource: FontAwesome.fa_cube
                    faColor: checked ? UISettings.toolbarSelectionSub : UISettings.fgLight
                    entryText: qsTr("3D View")
                    checked: contextManager.currentSubContext === "3D"
                    checkedColor: UISettings.toolbarSelectionSub
                    bgGradient: ffMenuGradient
                    ButtonGroup.group: ffMenuBarGroup

                    onCheckedChanged:
                    {
                        if (checked)
                        {
                            if (qlcplus.is3DSupported)
                                loadContext(checked, "qrc:/3DView.qml", "3D")
                            else
                                loadContext(checked, "qrc:/3DViewUnsupported.qml", "3D")
                        }
                    }
                    onRightClicked:
                    {
                        if (checked)
                            twodView.checked = true

                        contextManager.detachContext("3D")
                    }
                }

                CustomComboBox
                {
                    id: viewUniverseCombo
                    Layout.preferredWidth: Math.max(130, Math.round(UISettings.bigItemHeight * 1.6))
                    Layout.preferredHeight: Math.max(24, viewToolbar.height - 8)
                    Layout.alignment: Qt.AlignVCenter
                    Layout.leftMargin: UISettings.uiSpacing
                    model: ioManager.universesListModel
                    currValue: contextManager.universeFilter

                    onValueChanged:
                        function(value)
                        {
                            contextManager.universeFilter = value
                            fixtureManager.universeFilter = value
                        }
                }

                Rectangle { Layout.fillWidth: true; color: "transparent" }

                ZoomItem
                {
                    Layout.preferredWidth: Math.max(56, Math.round(viewToolbar.height * 2.0))
                    Layout.preferredHeight: Math.max(24, viewToolbar.height - 8)
                    Layout.alignment: Qt.AlignVCenter
                    fontColor: UISettings.fgMain
                    onZoomOutClicked: previewLoader.item.setZoom(-0.5)
                    onZoomInClicked: previewLoader.item.setZoom(0.5)
                }

                IconButton
                {
                    id: settingsButton
                    Layout.preferredWidth: Math.max(24, viewToolbar.height - 8)
                    Layout.preferredHeight: Math.max(24, viewToolbar.height - 8)
                    Layout.alignment: Qt.AlignVCenter
                    bgColor: UISettings.bgControl
                    checkable: true
                    tooltip: qsTr("Show/hide the view settings")
                    faColor: UISettings.fgMain
                    faSource: FontAwesome.fa_bars
                    onToggled: previewLoader.item.showSettings(checked)
                }
            }
        }

        Loader
        {
            id: previewLoader
            z: 0
            anchors.top: viewToolbar.bottom
            width: centerView.width
            height: parent.height - viewToolbar.height
            source: currentViewQML

            onLoaded:
            {
                settingsButton.visible = item.hasSettings()
            }
        }
    }
}
