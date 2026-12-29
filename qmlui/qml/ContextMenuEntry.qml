/*
  Q Light Controller Plus
  ContextMenuEntry.qml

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
import QtQuick.Controls.Basic

import "."

Rectangle
{
    id: baseMenuEntry
    width: parent ? (parent.width > itemWidth ? parent.width : itemWidth) : itemWidth
    implicitWidth: itemWidth
    height: Math.max(28, iconHeight + 12)

    property string imgSource: ""
    property string entryText: ""
    property string faSource: ""
    property color faColor: UISettings.fgLight
    property color bgColor: "transparent"
    property color hoverColor: UISettings.bgLight
    property color pressColor: UISettings.highlightPressed
    property string shortcutText: ""
    property bool hasSubmenu: false
    property string tooltip: ""

    property int iconHeight: Math.max(16, Math.round(UISettings.listItemHeight * 0.62))
    property int iconWidth: iconHeight
    property int iconColumnWidth: (imgSource || faSource) ? Math.max(22, iconWidth + 4) : 0
    property int itemWidth: entryRow.implicitWidth
                            + (shortcutLabel.visible ? shortcutLabel.implicitWidth + 24 : 0)
                            + (submenuChevron.visible ? submenuChevron.implicitWidth + 16 : 0)
                            + 24

    Accessible.name: entryText

    signal clicked
    signal entered
    signal exited

    color: bgColor
    radius: 4
    border.width: 0

    states: [
        State
        {
            when: entryMouseArea.pressed
            PropertyChanges
            {
                target: baseMenuEntry
                color: pressColor
            }
        },
        State
        {
            when: entryMouseArea.containsMouse
            PropertyChanges
            {
                target: baseMenuEntry
                color: hoverColor
            }
        }
    ]

    Row
    {
        id: entryRow
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: (imgSource || faSource) ? 8 : 0

        Item
        {
            visible: imgSource || faSource
            width: iconColumnWidth
            height: iconHeight
            anchors.verticalCenter: parent.verticalCenter

            Image
            {
                visible: imgSource && !faSource
                anchors.centerIn: parent
                height: iconHeight
                width: iconWidth
                fillMode: Image.PreserveAspectFit
                source: imgSource
                sourceSize: Qt.size(width, height)
            }

            Text
            {
                visible: faSource ? true : false
                anchors.centerIn: parent
                color: entryMouseArea.containsMouse ? UISettings.fgMain : faColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: UISettings.fontAwesomeFontName
                font.pixelSize: Math.max(13, Math.round(baseMenuEntry.height * 0.46))
                text: faSource
            }
        }

        RobotoText
        {
            label: entryText
            height: baseMenuEntry.height
            fontSize: Math.max(12, Math.round(UISettings.textSizeDefault * 0.88))
            fontBold: false
            labelColor: UISettings.fgMain
        }
    }

    Text
    {
        id: shortcutLabel
        visible: shortcutText.length > 0 && !hasSubmenu
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: shortcutText
        color: entryMouseArea.containsMouse ? UISettings.fgLight : UISettings.fgMedium
        font.family: UISettings.robotoFontName
        font.pixelSize: Math.max(10, Math.round(UISettings.textSizeDefault * 0.74))
    }

    Text
    {
        id: submenuChevron
        visible: hasSubmenu
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: FontAwesome.fa_chevron_right
        color: entryMouseArea.containsMouse ? UISettings.fgMain : UISettings.fgMedium
        font.family: UISettings.fontAwesomeFontName
        font.pixelSize: Math.max(9, Math.round(baseMenuEntry.height * 0.34))
    }

    MouseArea
    {
        id: entryMouseArea
        anchors.fill: parent
        hoverEnabled: baseMenuEntry.visible
        onEntered: baseMenuEntry.entered()
        onExited: baseMenuEntry.exited()
        onReleased: baseMenuEntry.clicked()
    }

    ToolTip
    {
        visible: baseMenuEntry.tooltip.length > 0 && entryMouseArea.containsMouse
        text: baseMenuEntry.tooltip
        delay: 350
        timeout: 5000
        background: Rectangle
        {
            color: UISettings.bgStrong
            border.width: 1
            border.color: UISettings.borderColorDark
            radius: 4
        }
        contentItem: Text
        {
            text: baseMenuEntry.tooltip
            color: UISettings.fgMain
            font.family: UISettings.robotoFontName
            font.pixelSize: Math.max(11, Math.round(UISettings.textSizeDefault * 0.85))
        }
    }

    Rectangle
    {
        anchors.fill: parent
        radius: 4
        color: UISettings.bgStronger
        opacity: 0.6
        visible: !parent.enabled
    }
}
