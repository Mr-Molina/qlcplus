/*
  Q Light Controller Plus
  UISettings.qml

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

pragma Singleton

import QtQuick

QtObject
{
    property string robotoFontName: "Roboto Condensed"
    property string fontAwesomeFontName: "Font Awesome 7 Free"

    property real scalingFactor: 1.0

    /* Colors */
    property color bgStronger:      "#0F1115"
    property color bgStrong:        "#171A21"
    property color bgMedium:        "#1E222B"
    property color bgControl:       "#282E3A"
    property color bgLight:         "#343C4B"
    property color bgLighter:       "#465063"
    property color bgFixtureOdd:    "#232A27"
    property color bgFixtureEven:   "#242833"

    property color fgMain:          "#E6EAF2"
    property color fgMedium:        "#7D8798"
    property color fgLight:         "#B3BCCB"

    property color sectionHeader:     "#25344D"
    property color sectionHeaderDiv:  "#1B2638"
    property color highlight:         "#2F81F7"
    property color highlightPressed:  "#1F5FB8"
    property color hover:             "#4B5568"
    property color selection:         "#F2C94C"
    property color activeDropArea:    "#56D364"
    property color borderColorDark:   "#2A303C"

    property color toolbarStartMain:  "#1B1F27"
    property color toolbarStartSub:   "#161A20"
    property color toolbarEnd:        "#151820"
    property color toolbarHoverStart: "#262C37"
    property color toolbarHoverEnd:   "#20252E"

    property color toolbarSelectionMain: "#2F81F7"
    property color toolbarSelectionSub:  "#2F81F7"

    readonly property bool isMobile: Qt.platform.os === "android" || Qt.platform.os === "ios"
    readonly property real uiSpacing: Math.max(4, Math.round(screenPixelDensity * scalingFactor * 1.5))

    /* Sizes */
    property int  textSizeDefault:  screenPixelDensity * scalingFactor * (isMobile ? 4.5 : 3.8)
    property real iconSizeDefault:  screenPixelDensity * scalingFactor * 10 // more or less the size of a finger
    property real iconSizeMedium:   screenPixelDensity * scalingFactor * 8
    property real listItemHeight:   screenPixelDensity * scalingFactor * 7
    property real mediumItemHeight: screenPixelDensity * scalingFactor * 15
    property real bigItemHeight:    screenPixelDensity * scalingFactor * 25
    property real scrollBarWidth:   screenPixelDensity * scalingFactor * 6
    property real sidePanelWidth:   screenPixelDensity * scalingFactor * 50

    /* True while an in-app QML drag (channels, functions, fixtures, VC
       widgets...) is in progress anywhere in the UI. MainView's full-window
       fileDropArea (used for OS file drag & drop) watches this to get out of
       the way: being a high z, full-window overlay, it would otherwise
       always win Qt's drag hit test over any nested DropArea underneath it
       and starve it of position updates, regardless of "keys" filtering. */
    property bool internalDragActive: false

    /* Channel properties column widths */
    property real chPropsModesWidth: bigItemHeight * 1.2
    property real chPropsFlagsWidth: bigItemHeight * 1.3
    property real chPropsCanFadeWidth: bigItemHeight * 0.7
    property real chPropsPrecedenceWidth: bigItemHeight * 1.2
    property real chPropsModifierWidth: bigItemHeight
}
