import QtQuick 2.15
import QtQuick.Controls 2.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#000014"

    property real tick: 0.0
    property string errorText: ""

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorText = "ACCESS DENIED — VERIFY CREDENTIALS";
            passwordField.text = "";
            passwordField.focus = true;
        }
    }

    Timer {
        interval: 33
        running: true
        repeat: true
        onTriggered: {
            root.tick += 0.025;
            bgCanvas.requestPaint();
        }
    }

    Canvas {
        id: bgCanvas
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height, cx = w / 2, cy = h / 2;
            ctx.fillStyle = "#000014";
            ctx.fillRect(0, 0, w, h);

            // Neon Holographic Grid
            ctx.strokeStyle = "rgba(0, 240, 255, 0.08)";
            ctx.lineWidth = 1;
            for (var x = 0; x < w; x += 54) {
                ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, h); ctx.stroke();
            }
            for (var y = 0; y < h; y += 54) {
                ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(w, y); ctx.stroke();
            }

            // Counter-Rotating Concentric Holographic Rings (Cyan #00f0ff + Electric Violet #9b00ff)
            var R = Math.min(w, h) * 0.34;
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(root.tick * 0.6);
            ctx.strokeStyle = "rgba(0, 240, 255, 0.55)";
            ctx.lineWidth = 3;
            for (var i = 0; i < 6; i++) {
                ctx.beginPath();
                ctx.arc(0, 0, R, i * Math.PI / 3, i * Math.PI / 3 + 0.72);
                ctx.stroke();
            }
            ctx.restore();

            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(-root.tick * 0.9);
            ctx.strokeStyle = "rgba(155, 0, 255, 0.55)";
            ctx.lineWidth = 2.5;
            for (var j = 0; j < 8; j++) {
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.86, j * Math.PI / 4, j * Math.PI / 4 + 0.52);
                ctx.stroke();
            }
            ctx.restore();
        }
    }

    Rectangle {
        width: 410
        height: 330
        anchors.centerIn: parent
        radius: 10
        color: "#cc030b1a"
        border.width: 1.5
        border.color: "#00f0ff"

        Column {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 12

            Text {
                text: "◈ CYBERDECK OS // AUTHENTICATION"
                color: "#00f0ff"
                font.family: "JetBrains Mono"
                font.pixelSize: 15
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: Qt.formatDateTime(new Date(), "HH:mm:ss  •  ddd dd MMM yyyy")
                color: "#9b80ff"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                anchors.horizontalCenter: parent.horizontalCenter
            }

            TextField {
                id: userField
                width: parent.width
                height: 38
                text: userModel.lastUser || "whitehat"
                placeholderText: "Operator Username"
                color: "#e6fbff"
                font.family: "JetBrains Mono"
                background: Rectangle {
                    color: "#020712"
                    border.color: userField.activeFocus ? "#6aff9c" : "#00f0ff"
                    radius: 4
                }
            }

            TextField {
                id: passwordField
                width: parent.width
                height: 38
                echoMode: TextInput.Password
                placeholderText: "Passphrase"
                color: "#e6fbff"
                focus: true
                font.family: "JetBrains Mono"
                background: Rectangle {
                    color: "#020712"
                    border.color: passwordField.activeFocus ? "#6aff9c" : "#9b00ff"
                    radius: 4
                }
                Keys.onReturnPressed: sddm.login(userField.text, passwordField.text, sessionModel.lastIndex)
            }

            Button {
                width: parent.width
                height: 40
                text: "INITIATE HOLOGRAPHIC SESSION ▸"
                onClicked: sddm.login(userField.text, passwordField.text, sessionModel.lastIndex)
                background: Rectangle {
                    color: parent.hovered ? "#0a3654" : "#061d33"
                    border.color: "#00f0ff"
                    border.width: 1.5
                    radius: 4
                }
                contentItem: Text {
                    text: parent.text
                    color: "#6aff9c"
                    font.family: "JetBrains Mono"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Text {
                text: root.errorText
                color: "#ff3b6b"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
