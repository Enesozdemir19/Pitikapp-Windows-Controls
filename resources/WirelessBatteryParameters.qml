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

    function startEdition() {
        colorModeCombo.currentIndex = Number(moduleClientParameters.ColorMode || 0)
        customColor = moduleClientParameters.CustomColor || "#0078D7"
        ready = true
    }

    function endEdition() {
        ready = false
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: root.itemHeight
        Layout.minimumHeight: root.itemHeight

        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.52, root.itemHeight * 18)
            height: parent.height
            spacing: 10

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 60
                text: qsTr("Color")
                color: "white"
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignRight
            }

            PitikappCombobox {
                id: colorModeCombo
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: [qsTr("Default"), qsTr("Custom")]
                onCurrentIndexChanged: {
                    if (root.ready)
                        moduleClientParameters.ColorMode = currentIndex
                }
            }
        }
    }

    Item {
        visible: colorModeCombo.currentIndex === 1
        Layout.fillWidth: true
        Layout.preferredHeight: visible ? root.itemHeight : 0
        Layout.minimumHeight: visible ? root.itemHeight : 0

        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.52, root.itemHeight * 18)
            height: parent.height
            spacing: 10

            Item { Layout.fillWidth: true; Layout.minimumWidth: 60 }

            Button {
                Layout.fillWidth: true
                Layout.fillHeight: true
                onClicked: {
                    colorDialog.selectedColor = root.customColor
                    colorDialog.open()
                }
                background: Rectangle { color: "#D1D5D8"; radius: 2 }
                contentItem: RowLayout {
                    spacing: 8
                    Rectangle {
                        Layout.preferredWidth: root.itemHeight * 0.55
                        Layout.preferredHeight: root.itemHeight * 0.55
                        color: root.customColor
                        border.color: "#555555"
                        border.width: 1
                        radius: 2
                    }
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Choose color")
                        color: "#202020"
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }

    ColorDialog {
        id: colorDialog
        title: qsTr("Choose battery color")
        selectedColor: root.customColor
        onAccepted: {
            root.customColor = selectedColor
            if (root.ready)
                moduleClientParameters.CustomColor = selectedColor.toString()
        }
    }
}
