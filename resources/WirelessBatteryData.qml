pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Item {
    id: root
    readonly property real unit: Math.min(Window.height, Window.width) / 9
    readonly property color batteryColor: Number(moduleParameters.ColorMode) === 1
                                          ? moduleParameters.CustomColor : Colors.buttons

    Rectangle {
        anchors.fill: parent
        color: Colors.widgetBackground
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.unit * 0.16
        spacing: root.unit * 0.06

        Repeater {
            model: moduleData.Devices

            Rectangle {
                id: deviceCard
                required property var modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                               Colors.primaryText.b, 0.07)
                radius: root.unit * 0.06

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: root.unit * 0.18
                    spacing: root.unit * 0.18

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: root.unit * 0.04

                        Text {
                            Layout.fillWidth: true
                            text: deviceCard.modelData.Name || "Wireless device"
                            color: Colors.primaryText
                            font.pixelSize: root.unit * 0.26
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            Layout.fillWidth: true
                            text: {
                                const parts = [];
                                if (deviceCard.modelData.Via) parts.push(deviceCard.modelData.Via);
                                if (deviceCard.modelData.Kind) parts.push(deviceCard.modelData.Kind);
                                if (deviceCard.modelData.Detail) parts.push(deviceCard.modelData.Detail);
                                if (Number(deviceCard.modelData.Millivolts) > 0)
                                    parts.push((Number(deviceCard.modelData.Millivolts) / 1000).toFixed(2) + " V");
                                if (deviceCard.modelData.Charging) parts.push("Charging");
                                else if (deviceCard.modelData.Asleep) parts.push("Sleeping");
                                else parts.push(deviceCard.modelData.Connected ? "Connected" : "Disconnected");
                                return parts.join(" · ");
                            }
                            color: Colors.primaryText
                            opacity: 0.72
                            font.pixelSize: root.unit * 0.18
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(4, root.unit * 0.075)
                            radius: height / 2
                            color: Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                                           Colors.primaryText.b, 0.18)
                            visible: Number(deviceCard.modelData.Percent) >= 0

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(100,
                                    Number(deviceCard.modelData.Percent))) / 100
                                height: parent.height
                                radius: parent.radius
                                color: Number(deviceCard.modelData.Percent) <= 20
                                       && Number(moduleParameters.ColorMode) !== 1
                                       ? "#E74856" : root.batteryColor
                            }
                        }
                    }

                    Text {
                        Layout.minimumWidth: root.unit * 0.65
                        text: Number(deviceCard.modelData.Percent) >= 0
                              ? Math.round(Number(deviceCard.modelData.Percent)) + "%"
                              : (deviceCard.modelData.Level || "—")
                        color: Colors.primaryText
                        font.pixelSize: root.unit * 0.30
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: moduleData.Devices.length === 0
            text: moduleData.Available ? "No connected devices found" : "Wireless Battery data unavailable"
            color: Colors.primaryText
            font.pixelSize: root.unit * 0.24
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
        }
    }
}
