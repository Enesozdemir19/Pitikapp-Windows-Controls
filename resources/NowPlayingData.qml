pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import com.pitikapp.widgets

Item {
    id: root
    readonly property real unit: Math.min(Window.height, Window.width) / 9
    readonly property color accentColor: Number(moduleParameters.ColorMode) === 1
                                         ? moduleParameters.CustomColor : Colors.buttons
    property int actionSequence: 0

    function sendAction(action) {
        actionSequence += 1
        moduleData.MediaAction = action + ":" + actionSequence
    }

    function sendCommand(command) {
        moduleData.Command = command
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.widgetBackground
    }

    Image {
        id: coverArt
        anchors.fill: parent
        source: moduleData.Artwork || ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    Rectangle {
        anchors.fill: parent
        visible: coverArt.status === Image.Ready
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#33000000" }
            GradientStop { position: 0.45; color: "#88000000" }
            GradientStop { position: 1.0; color: "#E6000000" }
        }
    }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.unit * 0.20
        anchors.rightMargin: root.unit * 0.20
        anchors.bottomMargin: root.unit * 0.18
        spacing: root.unit * 0.06

        Text {
            Layout.fillWidth: true
            text: moduleData.Title || (moduleData.Available ? "No media playing" : "Media information unavailable")
            color: "white"
            font.pixelSize: root.unit * 0.30
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            maximumLineCount: 2
            wrapMode: Text.Wrap
            style: Text.Outline
            styleColor: "#55000000"
        }

        Text {
            Layout.fillWidth: true
            visible: text.length > 0
            text: [moduleData.Artist, moduleData.Album].filter(value => value && value.length > 0).join(" · ")
            color: "white"
            opacity: 0.84
            font.pixelSize: root.unit * 0.22
            elide: Text.ElideRight
            maximumLineCount: 1
            style: Text.Outline
            styleColor: "#55000000"
        }

        Text {
            Layout.fillWidth: true
            visible: moduleData.Title && moduleData.Title.length > 0
            text: moduleData.Playing ? "Now playing" : "Paused"
            color: "white"
            opacity: 0.72
            font.pixelSize: root.unit * 0.17
            style: Text.Outline
            styleColor: "#55000000"
        }

        RowLayout {
            Layout.fillWidth: true
            visible: moduleData.Title && moduleData.Title.length > 0
            spacing: root.unit * 0.08

            Button {
                visible: moduleData.RepeatEnabled
                Layout.fillWidth: visible
                Layout.preferredHeight: root.unit * 0.48
                padding: 0
                background: Rectangle {
                    radius: height / 2
                    color: Number(moduleData.RepeatMode) !== 0 ? root.accentColor : "#55000000"
                }
                contentItem: Text {
                    text: Number(moduleData.RepeatMode) === 1 ? "↻¹"
                          : Number(moduleData.RepeatMode) === 2 ? "↻∞" : "↻"
                    color: "white"
                    font.pixelSize: root.unit * 0.24
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: root.sendAction("repeat")
            }

            Button {
                visible: moduleData.ShuffleEnabled
                Layout.fillWidth: visible
                Layout.preferredHeight: root.unit * 0.48
                padding: 0
                background: Rectangle {
                    radius: height / 2
                    color: moduleData.ShuffleActive ? root.accentColor : "#55000000"
                }
                contentItem: Text {
                    text: "⇄"
                    color: "white"
                    font.pixelSize: root.unit * 0.25
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: root.sendAction("shuffle")
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: moduleData.Title && moduleData.Title.length > 0

        PitikappAnimatedIconButton {
            anchors.left: parent.left
            anchors.leftMargin: root.unit * 0.22
            anchors.verticalCenter: parent.verticalCenter
            width: root.unit * 0.82
            height: root.unit * 0.82
            iconSource: Qt.resolvedUrl(".") + "/previous.svg"
            iconColor: "white"
            onClicked: root.sendCommand(0)
        }

        Item {
            anchors.centerIn: parent
            width: root.unit * 1.50
            height: width

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "#76000000"
                border.color: "#BFFFFFFF"
                border.width: Math.max(1, root.unit * 0.025)
            }

            PitikappAnimatedIconButton {
                anchors.fill: parent
                iconSource: Qt.resolvedUrl(".") + (moduleData.Playing ? "/pause.svg" : "/play.svg")
                iconColor: "white"
                onClicked: root.sendCommand(1)
            }
        }

        PitikappAnimatedIconButton {
            anchors.right: parent.right
            anchors.rightMargin: root.unit * 0.22
            anchors.verticalCenter: parent.verticalCenter
            width: root.unit * 0.82
            height: root.unit * 0.82
            iconSource: Qt.resolvedUrl(".") + "/next.svg"
            iconColor: "white"
            onClicked: root.sendCommand(2)
        }
    }
}
