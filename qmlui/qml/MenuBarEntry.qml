/*
  Q Light Controller Plus
  MenuBarEntry.qml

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
import QtQuick.Layouts
import QtQuick.Controls.Basic

import "."

Button
{
    id: control
    //implicitWidth: contentItem.width + 10
    implicitHeight: parent.height

    hoverEnabled: true
    checkable: true
    padding: 0
    topPadding: 0
    bottomPadding: 0
    leftPadding: Math.max(6, Math.round(height * 0.24))
    rightPadding: Math.max(6, Math.round(height * 0.28))

    Accessible.name: entryText

    property bool compact: false
    property string imgSource: ""
    property string faSource: ""
    property color faColor: UISettings.fgLight
    property string entryText: ""
    property real mFontSize: Math.max(11, Math.round(UISettings.textSizeDefault * 0.88))
    property int iconSize: imgSource ? Math.max(16, height - 12 - topPadding - bottomPadding) : 0
    property int iconRotation: 0

    property Gradient bgGradient: defBgGradient
    property Gradient selGradient: defSelectionGradient
    property Gradient pressedGradient: defPressedGradient
    property color checkedColor: UISettings.toolbarSelectionMain

    signal rightClicked

    ToolTip
    {
        visible: control.compact && control.entryText && control.hovered
        text: control.entryText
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
            text: control.entryText
            color: UISettings.fgMain
            font.family: UISettings.robotoFontName
            font.pixelSize: Math.max(11, Math.round(UISettings.textSizeDefault * 0.88))
        }
    }

    Gradient
    {
        id: defBgGradient
        GradientStop { position: 0; color: "transparent" }
    }
    Gradient
    {
        id: defSelectionGradient
        GradientStop { position: 0; color: UISettings.toolbarHoverStart }
        GradientStop { position: 1; color: UISettings.toolbarHoverEnd }
    }
    Gradient
    {
        id: defPressedGradient
        GradientStop { position: 0; color: UISettings.bgLight }
        GradientStop { position: 1; color: UISettings.bgMedium }
    }

    contentItem:
        Row
        {
            id: entryContents
            spacing: control.compact ? 0 : UISettings.uiSpacing

            Image
            {
                id: btnIcon
                visible: control.imgSource && !control.faSource
                anchors.verticalCenter: parent.verticalCenter
                height: control.iconSize
                width: control.iconSize
                rotation: iconRotation
                source: control.imgSource
                sourceSize: Qt.size(control.iconSize, control.iconSize)
            }

            Text
            {
                id: faIcon
                visible: faSource ? true : false
                anchors.verticalCenter: parent.verticalCenter
                color: faColor
                font.family: UISettings.fontAwesomeFontName
                font.pixelSize: Math.max(14, Math.round(control.height * 0.46))
                text: faSource
            }

            RobotoText
            {
                id: btnLabel
                visible: !control.compact && control.entryText.length > 0
                height: control.height
                label: control.entryText
                fontSize: control.mFontSize
                fontBold: control.checked
                labelColor: control.checked ? UISettings.fgMain : UISettings.fgLight
            }
        }

    background:
        Rectangle
        {
            gradient: pressed ? pressedGradient : ((checked || hovered) ? selGradient : bgGradient)
            border.width: control.visualFocus ? 1 : 0
            border.color: UISettings.highlight
            opacity: enabled ? 1 : 0.35

            Rectangle
            {
                id: selRect
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 2
                color: control.checked ? checkedColor : "transparent"
            }
        }


    MouseArea
    {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton

        onClicked: (mouse) =>
        {
            if (mouse.button === Qt.RightButton)
                control.rightClicked()
        }
    }
}

