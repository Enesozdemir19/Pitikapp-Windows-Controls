pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Item {
    id: root
    readonly property real unit: Math.min(Window.height, Window.width) / 9
    readonly property color clockColor: Number(moduleParameters.ColorMode) === 1
                                        ? moduleParameters.CustomColor : Colors.buttons
    readonly property int selectedClockStyle: Math.max(0, Math.min(9, Number(moduleParameters.ClockStyle || 0)))
    readonly property int clockStyle: root.selectedClockStyle === 9 ? 10
                                      : (root.selectedClockStyle === 5 || root.selectedClockStyle === 7 ? 0 : root.selectedClockStyle)
    readonly property int typeface: Math.max(0, Math.min(5, Number(moduleParameters.ClockTypeface || 0)))
    readonly property string clockFontFamily: {
        switch (typeface) {
        case 1: return cormorant.name || "serif"
        case 2: return unifraktur.name || "serif"
        case 3: return monoton.name || "sans-serif"
        case 4: return caveat.name || "cursive"
        case 5: return "monospace"
        default: return "sans-serif"
        }
    }
    readonly property bool showDate: moduleParameters.ShowDate !== false
    readonly property bool use24Hour: Number(moduleParameters.TimeFormat === undefined ? 1 : moduleParameters.TimeFormat) === 1
    property date currentTime: new Date()
    readonly property string time24: Qt.formatTime(currentTime, "hh:mm")
    readonly property string seconds: Qt.formatTime(currentTime, "ss")
    readonly property string time12: Qt.formatTime(currentTime, "h:mm")
    readonly property string ampm: Qt.formatTime(currentTime, "AP")
    readonly property string meridiemHtml: use24Hour ? "" : "<small><small>&#8239;" + ampm + "</small></small>"
    readonly property string hourText: use24Hour ? Qt.formatTime(currentTime, "hh") : Qt.formatTime(currentTime, "h")
    readonly property string hourMinute: use24Hour ? time24 : time12
    readonly property string timeWithSeconds: hourMinute + ":" + seconds + meridiemHtml
    readonly property string hourWithMeridiem: hourMinute + meridiemHtml
    readonly property string dateText: Qt.locale().toString(currentTime, "ddd, MMM d").toUpperCase()

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.currentTime = new Date()
    }

    FontLoader { id: cormorant; source: Qt.resolvedUrl(".") + "/CormorantGaramond.ttf" }
    FontLoader { id: unifraktur; source: Qt.resolvedUrl(".") + "/UnifrakturCook-Bold.ttf" }
    FontLoader { id: monoton; source: Qt.resolvedUrl(".") + "/Monoton-Regular.ttf" }
    FontLoader { id: caveat; source: Qt.resolvedUrl(".") + "/Caveat.ttf" }

    Rectangle { anchors.fill: parent; color: Colors.widgetBackground }

    Component.onCompleted: currentTime = new Date()

    // 0: stacked classic digital
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 0
        Column {
            anchors.centerIn: parent
            spacing: root.unit * 0.015
            Text { anchors.horizontalCenter: parent.horizontalCenter; textFormat: Text.RichText; text: root.timeWithSeconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.78; font.weight: Font.Light }
            Text { anchors.horizontalCenter: parent.horizontalCenter; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.25; font.weight: Font.Medium }
        }
    }

    // 1: time and date split into two columns
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 1
        Row {
            anchors.centerIn: parent
            spacing: root.unit * 0.16
            Text { anchors.verticalCenter: parent.verticalCenter; textFormat: Text.RichText; text: root.timeWithSeconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.48; font.weight: Font.Light }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(1, root.unit * 0.018); height: root.unit * 0.62; color: root.clockColor; opacity: 0.5; visible: root.showDate }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showDate
                Text { text: root.dateText.split(",")[0]; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.19; font.weight: Font.Medium }
                Text { text: Qt.locale().toString(root.currentTime, "MMM d").toUpperCase(); color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.17 }
            }
        }
    }

    // 2: analog face with a live seconds hand
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 2
        Canvas {
            id: dial
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: root.showDate ? -root.unit * 0.10 : 0
            width: Math.min(parent.width * 0.58, parent.height * (root.showDate ? 0.65 : 0.78))
            height: width
            onPaint: {
                const c = getContext("2d");
                c.reset();
                const cx = width / 2, cy = height / 2, r = Math.min(cx, cy) * 0.91;
                c.strokeStyle = root.clockColor; c.fillStyle = root.clockColor;
                c.lineWidth = Math.max(1, root.unit * 0.018);
                c.beginPath(); c.arc(cx, cy, r, 0, Math.PI * 2); c.stroke();
                for (let i = 0; i < 60; ++i) {
                    const a = i * Math.PI / 30 - Math.PI / 2;
                    const major = i % 5 === 0;
                    const outer = r * 0.88, inner = r * (major ? 0.75 : 0.82);
                    c.lineWidth = major ? Math.max(1, root.unit * 0.018) : Math.max(1, root.unit * 0.008);
                    c.beginPath(); c.moveTo(cx + Math.cos(a) * inner, cy + Math.sin(a) * inner);
                    c.lineTo(cx + Math.cos(a) * outer, cy + Math.sin(a) * outer); c.stroke();
                }
                const hour = root.currentTime.getHours() % 12 + root.currentTime.getMinutes() / 60;
                const minute = root.currentTime.getMinutes() + root.currentTime.getSeconds() / 60;
                const second = root.currentTime.getSeconds();
                function hand(angle, length, weight, alpha) {
                    c.globalAlpha = alpha; c.lineWidth = weight; c.lineCap = "round";
                    c.beginPath(); c.moveTo(cx, cy);
                    c.lineTo(cx + Math.cos(angle - Math.PI / 2) * length, cy + Math.sin(angle - Math.PI / 2) * length); c.stroke();
                }
                hand(hour * Math.PI / 6, r * 0.48, root.unit * 0.04, 1);
                hand(minute * Math.PI / 30, r * 0.69, root.unit * 0.025, 1);
                hand(second * Math.PI / 30, r * 0.78, Math.max(1, root.unit * 0.010), 0.72);
                c.globalAlpha = 1; c.beginPath(); c.arc(cx, cy, root.unit * 0.035, 0, Math.PI * 2); c.fill();
            }
            Connections { target: root; function onCurrentTimeChanged() { dial.requestPaint() } }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.unit * 0.14
            visible: root.showDate
            text: root.dateText
            color: root.clockColor
            font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.16
            font.weight: Font.Medium
        }
    }

    // 3: minimal horizontal time and date
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 3
        Column {
            anchors.centerIn: parent
            spacing: root.unit * 0.03
            Text { anchors.horizontalCenter: parent.horizontalCenter; textFormat: Text.RichText; text: root.timeWithSeconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.53; font.weight: Font.Light }
            Rectangle { width: root.unit * 1.35; height: Math.max(1, root.unit * 0.015); color: root.clockColor; opacity: 0.35; visible: root.showDate }
            Text { anchors.horizontalCenter: parent.horizontalCenter; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.15 }
        }
    }

    // 4: offset underline layout
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 4
        Column {
            anchors.centerIn: parent
            spacing: root.unit * 0.02
            Text { anchors.left: parent.left; textFormat: Text.RichText; text: root.timeWithSeconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.58; font.weight: Font.Light }
            Rectangle { width: parent.width; height: Math.max(1, root.unit * 0.018); color: root.clockColor; opacity: 0.35; visible: root.showDate }
            Text { anchors.right: parent.right; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.15 }
        }
    }

    // 5: 12-hour face with AM/PM
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 5
        Column {
            anchors.centerIn: parent
            spacing: root.unit * 0.025
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: root.unit * 0.005
                Text { anchors.baseline: parent.baseline; text: root.hourMinute + ":" + root.seconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.56; font.weight: Font.Light }
                Text { anchors.baseline: parent.baseline; visible: !root.use24Hour; text: root.ampm; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.085; font.weight: Font.Medium }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.16 }
        }
    }

    // 6: digital time with a separate seconds badge
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 6
        Row {
            anchors.centerIn: parent
            spacing: root.unit * 0.08
            Text { anchors.verticalCenter: parent.verticalCenter; textFormat: Text.RichText; text: root.hourWithMeridiem; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.64; font.weight: Font.Light }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text { text: root.seconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.28; font.weight: Font.Medium }
                Text { visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.105 }
            }
        }
    }

    // 7: stacked large hour and minute/second
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 7
        Column {
            anchors.centerIn: parent
            spacing: -root.unit * 0.10
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: root.unit * 0.005
                Text { text: root.hourText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.88; font.weight: Font.ExtraLight }
                Text { anchors.baseline: parent.baseline; visible: !root.use24Hour; text: root.ampm; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.075; font.weight: Font.Medium }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                Text { text: Qt.formatTime(root.currentTime, "mm"); color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.43; font.weight: Font.Light }
                Text { text: ":" + root.seconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.21; anchors.baseline: parent.baseline }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.13 }
        }
    }

    // 8: slash separation
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 8
        Row {
            anchors.centerIn: parent
            spacing: root.unit * 0.08
            Text { anchors.verticalCenter: parent.verticalCenter; text: root.hourText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.59; font.weight: Font.Light }
            Rectangle { width: Math.max(1, root.unit * 0.018); height: root.unit * 0.63; rotation: 18; color: root.clockColor; opacity: 0.5; anchors.verticalCenter: parent.verticalCenter }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text { text: Qt.formatTime(root.currentTime, "mm") + ":" + root.seconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.31; font.weight: Font.Light }
                Text { visible: !root.use24Hour; text: root.ampm; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.055; font.weight: Font.Medium }
                Text { visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.11 }
            }
        }
    }

    // 10: seven-segment inspired
    Item {
        anchors.fill: parent
        visible: root.clockStyle === 10
        Column {
            anchors.centerIn: parent
            spacing: root.unit * 0.02
            Text { anchors.horizontalCenter: parent.horizontalCenter; textFormat: Text.RichText; text: root.timeWithSeconds; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.54; font.weight: Font.Black; font.letterSpacing: root.unit * 0.025 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; visible: root.showDate; text: root.dateText; color: root.clockColor; font.family: root.clockFontFamily; font.pixelSize: root.unit * 0.13; font.letterSpacing: root.unit * 0.015 }
        }
    }

}
