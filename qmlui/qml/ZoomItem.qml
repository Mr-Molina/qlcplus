/*
  Q Light Controller Plus
  ZoomItem.qml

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
    id: itemRoot
    implicitWidth: UISettings.iconSizeDefault * 1.8
    implicitHeight: UISettings.iconSizeMedium

    color: UISettings.bgControl

    border.color: UISettings.borderColorDark
    border.width: 1
    radius: 4
    clip: true

    property color fontColor: UISettings.fgMain

    signal zoomInClicked
    signal zoomOutClicked

    Rectangle
    {
        width: parent.width / 2
        height: parent.height
        color: zoMouseArea.pressed ? UISettings.highlight :
                                     (zoMouseArea.containsMouse ? UISettings.bgLight : "transparent")
        radius: 4

        Text
        {
            anchors.centerIn: parent
            color: fontColor
            font.family: UISettings.fontAwesomeFontName
            font.pixelSize: Math.max(12, Math.round(parent.height * 0.48))
            text: FontAwesome.fa_magnifying_glass_minus
        }
        MouseArea
        {
            id: zoMouseArea
            anchors.fill: parent
            hoverEnabled: true
            Accessible.name: qsTr("Zoom out")
            onClicked: itemRoot.zoomOutClicked()
        }
        ToolTip
        {
            visible: zoMouseArea.containsMouse
            text: qsTr("Zoom out")
            delay: 350
        }
    }

    // vertical divider
    Rectangle
    {
        x: Math.round(parent.width / 2)
        z: 2
        width: 1
        height: parent.height
        color: UISettings.borderColorDark
    }

    Rectangle
    {
        x: parent.width / 2
        width: parent.width / 2
        height: parent.height
        color: ziMouseArea.pressed ? UISettings.highlight :
                                     (ziMouseArea.containsMouse ? UISettings.bgLight : "transparent")
        radius: 4

        Text
        {
            anchors.centerIn: parent
            color: fontColor
            font.family: UISettings.fontAwesomeFontName
            font.pixelSize: Math.max(12, Math.round(parent.height * 0.48))
            text: FontAwesome.fa_magnifying_glass_plus
        }
        MouseArea
        {
            id: ziMouseArea
            anchors.fill: parent
            hoverEnabled: true
            Accessible.name: qsTr("Zoom in")
            onClicked: itemRoot.zoomInClicked()
        }
        ToolTip
        {
            visible: ziMouseArea.containsMouse
            text: qsTr("Zoom in")
            delay: 350
        }
    }
}
