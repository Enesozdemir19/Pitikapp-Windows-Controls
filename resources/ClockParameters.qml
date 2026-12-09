import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Window
import com.pitikapp.widgets

ColumnLayout {
    id: root
    property bool ready: false
    property color customColor: "#0078D7"
    readonly property int itemHeight: Math.min(Screen.height, Screen.width) / 40
    readonly property var styleValues: [0, 1, 2, 3, 4, 6, 8, 9]

    function startEdition() {
        var savedStyle = Number(moduleClientParameters.ClockStyle || 0)
        var styleIndex = styleValues.indexOf(savedStyle)
        styleCombo.currentIndex = styleIndex >= 0 ? styleIndex : 0
        if (styleIndex < 0) moduleClientParameters.ClockStyle = styleValues[0]
        typefaceCombo.currentIndex = Number(moduleClientParameters.ClockTypeface || 0)
        timeFormatCombo.currentIndex = Number(moduleClientParameters.TimeFormat === undefined ? 1 : moduleClientParameters.TimeFormat)
        dateCheck.checked = moduleClientParameters.ShowDate !== false
        colorModeCombo.currentIndex = Number(moduleClientParameters.ColorMode || 0)
        customColor = moduleClientParameters.CustomColor || "#0078D7"
        ready = true
    }
    function endEdition() { ready = false }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Text { Layout.fillWidth: true; text: qsTr("Style"); color: "white"; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            PitikappCombobox {
                id: styleCombo
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: [qsTr("Classic digital"), qsTr("Time + date split"), qsTr("Analog"),
                        qsTr("Minimal horizontal"), qsTr("Underline"), qsTr("Time with seconds badge"),
                        qsTr("Slash style"), qsTr("Seven segment")]
                onCurrentIndexChanged: if (root.ready) moduleClientParameters.ClockStyle = root.styleValues[currentIndex]
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Text { Layout.fillWidth: true; text: qsTr("Time format"); color: "white"; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            PitikappCombobox {
                id: timeFormatCombo
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: [qsTr("12-hour"), qsTr("24-hour")]
                onCurrentIndexChanged: if (root.ready) moduleClientParameters.TimeFormat = currentIndex
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Text { Layout.fillWidth: true; text: qsTr("Typeface"); color: "white"; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            PitikappCombobox {
                id: typefaceCombo
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: [qsTr("Modern"), qsTr("Ornate serif"), qsTr("Blackletter"), qsTr("Outlined"), qsTr("Handwritten"), qsTr("Monospace")]
                onCurrentIndexChanged: if (root.ready) moduleClientParameters.ClockTypeface = currentIndex
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Text { Layout.fillWidth: true; text: qsTr("Date"); color: "white"; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            CheckBox {
                id: dateCheck
                Layout.fillWidth: true
                text: qsTr("Show date")
                onCheckedChanged: if (root.ready) moduleClientParameters.ShowDate = checked
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Text { Layout.fillWidth: true; text: qsTr("Color"); color: "white"; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
            PitikappCombobox {
                id: colorModeCombo
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: [qsTr("Default"), qsTr("Custom")]
                onCurrentIndexChanged: if (root.ready) moduleClientParameters.ColorMode = currentIndex
            }
        }
    }

    Item {
        visible: colorModeCombo.currentIndex === 1
        Layout.fillWidth: true
        Layout.preferredHeight: visible ? root.itemHeight : 0
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.55, root.itemHeight * 19)
            height: parent.height
            spacing: 10
            Item { Layout.fillWidth: true }
            Button {
                Layout.fillWidth: true
                Layout.fillHeight: true
                onClicked: { colorDialog.selectedColor = root.customColor; colorDialog.open() }
                background: Rectangle { color: "#D1D5D8"; radius: 2 }
                contentItem: RowLayout {
                    Rectangle { Layout.preferredWidth: root.itemHeight * 0.55; Layout.preferredHeight: root.itemHeight * 0.55; color: root.customColor; border.color: "#555555"; border.width: 1; radius: 2 }
                    Text { Layout.fillWidth: true; text: qsTr("Choose color"); color: "#202020"; verticalAlignment: Text.AlignVCenter }
                }
            }
        }
    }

    ColorDialog {
        id: colorDialog
        title: qsTr("Choose clock color")
        selectedColor: root.customColor
        onAccepted: {
            root.customColor = selectedColor
            if (root.ready) moduleClientParameters.CustomColor = selectedColor.toString()
        }
    }
}
