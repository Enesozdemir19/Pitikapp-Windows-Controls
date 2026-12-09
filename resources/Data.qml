pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Item {
    id: root
    readonly property real itemHeight: Math.min(Window.height, Window.width) / 9
    readonly property bool isBrightness: moduleParameters.ControlType === "brightness"
    readonly property bool windows11Style: Number(moduleParameters.Style) === 1
    readonly property bool barShape: Number(moduleParameters.Shape) === 1
    readonly property color sliderColor: Number(moduleParameters.ColorMode) === 1
                                         ? moduleParameters.CustomColor : Colors.buttons
    property real currentLevel: moduleData.Level !== undefined ? Number(moduleData.Level) : 0

    Connections {
        target: moduleData
        function onLevelChanged(value) {
            root.currentLevel = Number(value);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.widgetBackground
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.itemHeight * 0.10
        anchors.rightMargin: root.itemHeight * 0.10
        spacing: root.itemHeight * 0.035
        visible: !root.isBrightness

        Text {
            Layout.preferredWidth: Math.max(root.itemHeight * 0.62,
                                            implicitWidth + root.itemHeight * 0.05)
            Layout.minimumWidth: Math.min(implicitWidth, root.itemHeight * 1.15)
            text: moduleParameters.ControlTitle
            color: Colors.primaryText
            font.pixelSize: root.itemHeight * 0.27
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        Item {
            id: volumeSliderContainer
            Layout.fillWidth: true
            Layout.minimumWidth: root.itemHeight * 2.6
            implicitHeight: Math.max(volumeSlider.implicitHeight, root.itemHeight * 1.275)

            Slider {
                id: volumeSlider
                anchors.fill: parent
                from: 0
                to: 100
                stepSize: 1
                value: root.currentLevel
                onMoved: root.sendVolumeLevel(value)
                onValueChanged: if (pressed) root.sendVolumeLevel(value)

                background: Rectangle {
                    x: volumeSlider.leftPadding
                    y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                    width: volumeSlider.availableWidth
                    height: root.barShape ? 18 : root.windows11Style ? 4 : 2
                    radius: root.barShape
                            ? (root.windows11Style ? height / 2 : 0)
                            : (root.windows11Style ? height / 2 : 0)
                    color: root.barShape ? Qt.rgba(0, 0, 0, 0.62)
                                         : Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                                                   Colors.primaryText.b, volumeSlider.hovered ? 0.45 : 0.30)
                    Rectangle {
                        width: volumeSlider.visualPosition * parent.width
                        height: parent.height
                        radius: parent.radius
                        color: root.sliderColor
                    }
                }

                handle: Rectangle {
                    x: volumeSlider.leftPadding + volumeSlider.visualPosition
                       * (volumeSlider.availableWidth - width)
                    y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                    width: root.barShape ? 6 : root.windows11Style ? 16 : 8
                    height: root.barShape ? 18 : root.windows11Style ? 16 : 24
                    radius: root.barShape
                            ? (root.windows11Style ? 2 : 0)
                            : (root.windows11Style ? width / 2 : 4)
                    color: root.barShape ? "white"
                                         : volumeSlider.pressed ? Colors.primaryText
                                                                 : volumeSlider.hovered
                                                                   ? Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                                                                              Colors.primaryText.b, 0.85)
                                                                   : root.sliderColor
                }
            }

            TapHandler {
                acceptedButtons: Qt.LeftButton
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                onTapped: (eventPoint) => root.updateVolumeFromPointer(eventPoint.position.x)
            }
            DragHandler {
                target: null
                dragThreshold: 0
                xAxis.enabled: true
                yAxis.enabled: false
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                onActiveChanged: if (active) root.updateVolumeFromPointer(centroid.position.x)
                onCentroidChanged: if (active) root.updateVolumeFromPointer(centroid.position.x)
            }
        }

        Text {
            Layout.preferredWidth: root.itemHeight * 0.44
            Layout.minimumWidth: root.itemHeight * 0.40
            text: moduleData.Available ? Math.round(root.currentLevel) + "%" : "N/A"
            color: Colors.primaryText
            font.pixelSize: root.itemHeight * 0.25
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: root.itemHeight * 0.10
        anchors.rightMargin: root.itemHeight * 0.10
        spacing: 0
        visible: root.isBrightness

        Repeater {
            model: moduleData.Monitors

            RowLayout {
                id: monitorRow
                required property var modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: root.itemHeight * 0.035
                property real currentLevel: moduleData.MonitorLevels[modelData.Id] !== undefined
                                            ? Number(moduleData.MonitorLevels[modelData.Id]) : 0

                Connections {
                    target: moduleData
                    function onMonitorLevelsChanged() {
                        if (moduleData.MonitorLevels[monitorRow.modelData.Id] !== undefined)
                            monitorRow.currentLevel = Number(moduleData.MonitorLevels[monitorRow.modelData.Id]);
                    }
                }

                Text {
                    Layout.preferredWidth: root.itemHeight * 1.35
                    Layout.minimumWidth: root.itemHeight * 1.0
                    text: monitorRow.modelData.Name
                    color: Colors.primaryText
                    font.pixelSize: root.itemHeight * 0.24
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }

                Item {
                    id: monitorSliderContainer
                    Layout.fillWidth: true
                    Layout.minimumWidth: root.itemHeight * 2.0
                    implicitHeight: Math.max(monitorSlider.implicitHeight, root.itemHeight * 1.275)

                    Slider {
                        id: monitorSlider
                        anchors.fill: parent
                        from: 0
                        to: 100
                        stepSize: 1
                        value: monitorRow.currentLevel
                        onMoved: monitorRow.sendLevel(value)
                        onValueChanged: if (pressed) monitorRow.sendLevel(value)

                        background: Rectangle {
                            x: monitorSlider.leftPadding
                            y: monitorSlider.topPadding + monitorSlider.availableHeight / 2 - height / 2
                            width: monitorSlider.availableWidth
                            height: root.barShape ? 18 : root.windows11Style ? 4 : 2
                            radius: root.barShape
                                    ? (root.windows11Style ? height / 2 : 0)
                                    : (root.windows11Style ? height / 2 : 0)
                            color: root.barShape ? Qt.rgba(0, 0, 0, 0.62)
                                                 : Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                                                           Colors.primaryText.b, monitorSlider.hovered ? 0.45 : 0.30)
                            Rectangle {
                                width: monitorSlider.visualPosition * parent.width
                                height: parent.height
                                radius: parent.radius
                                color: root.sliderColor
                            }
                        }

                        handle: Rectangle {
                            x: monitorSlider.leftPadding + monitorSlider.visualPosition
                               * (monitorSlider.availableWidth - width)
                            y: monitorSlider.topPadding + monitorSlider.availableHeight / 2 - height / 2
                            width: root.barShape ? 6 : root.windows11Style ? 16 : 8
                            height: root.barShape ? 18 : root.windows11Style ? 16 : 24
                            radius: root.barShape
                                    ? (root.windows11Style ? 2 : 0)
                                    : (root.windows11Style ? width / 2 : 4)
                            color: root.barShape ? "white"
                                                 : monitorSlider.pressed ? Colors.primaryText
                                                                         : monitorSlider.hovered
                                                                           ? Qt.rgba(Colors.primaryText.r, Colors.primaryText.g,
                                                                                      Colors.primaryText.b, 0.85)
                                                                           : root.sliderColor
                        }
                    }

                    TapHandler {
                        acceptedButtons: Qt.LeftButton
                        grabPermissions: PointerHandler.CanTakeOverFromAnything
                        onTapped: (eventPoint) => monitorRow.updateFromPointer(eventPoint.position.x)
                    }
                    DragHandler {
                        target: null
                        dragThreshold: 0
                        xAxis.enabled: true
                        yAxis.enabled: false
                        grabPermissions: PointerHandler.CanTakeOverFromAnything
                        onActiveChanged: if (active) monitorRow.updateFromPointer(centroid.position.x)
                        onCentroidChanged: if (active) monitorRow.updateFromPointer(centroid.position.x)
                    }
                }

                Text {
                    Layout.preferredWidth: root.itemHeight * 0.44
                    Layout.minimumWidth: root.itemHeight * 0.40
                    text: Math.round(monitorRow.currentLevel) + "%"
                    color: Colors.primaryText
                    font.pixelSize: root.itemHeight * 0.24
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }

                function updateFromPointer(pointerX) {
                    const trackStart = monitorSlider.leftPadding;
                    const trackWidth = Math.max(1, monitorSlider.width
                                                - monitorSlider.leftPadding
                                                - monitorSlider.rightPadding);
                    const ratio = Math.max(0, Math.min(1, (pointerX - trackStart) / trackWidth));
                    currentLevel = Math.round(monitorSlider.from + ratio * (monitorSlider.to - monitorSlider.from));
                    sendLevel(currentLevel);
                }

                function sendLevel(level) {
                    moduleData.RequestedMonitorRequest = String(modelData.Id)
                            + "|" + Math.round(level);
                }
            }
        }

        Text {
            visible: moduleData.Monitors.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: "No supported displays found"
            color: Colors.primaryText
            font.pixelSize: root.itemHeight * 0.24
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    function updateVolumeFromPointer(pointerX) {
        const trackStart = volumeSlider.leftPadding;
        const trackWidth = Math.max(1, volumeSlider.width
                                    - volumeSlider.leftPadding - volumeSlider.rightPadding);
        const ratio = Math.max(0, Math.min(1, (pointerX - trackStart) / trackWidth));
        currentLevel = Math.round(volumeSlider.from + ratio * (volumeSlider.to - volumeSlider.from));
        sendVolumeLevel(currentLevel);
    }

    function sendVolumeLevel(level) {
        moduleData.RequestedLevel = Math.round(level);
    }
}
