import QtQuick 2.15

// CyberDeckOS PROFESSIONAL v2.5.0 (CyberShield Apex) — Zero-Dependency Pure QtQuick SDDM Holographic Login Theme
// Works 100% natively on BOTH SDDM Qt6 (Debian 13 / Plasma 6) & SDDM Qt5 with ZERO SddmComponents/Controls conflicts!
Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#020612"

    property real tick: 0.0
    property string errorText: ""
    property int currentSessionIndex: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property string clockText: Qt.formatDateTime(new Date(), "HH:mm:ss  •  ddd dd MMM yyyy")

    function doLogin() {
        var u = (userInput.text || "whitehat").trim();
        var p = passwordInput.text || "";
        root.errorText = "";
        if (typeof sddm !== "undefined" && sddm) {
            sddm.login(u, p, root.currentSessionIndex);
        }
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginFailed() {
            root.errorText = "ACCESS DENIED — VERIFY OPERATOR PASSPHRASE";
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
        }
    }

    Timer {
        interval: 66
        running: true
        repeat: true
        onTriggered: {
            root.tick += 0.045;
            bgCanvas.requestPaint();
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.clockText = Qt.formatDateTime(new Date(), "HH:mm:ss  •  ddd dd MMM yyyy");
        }
    }

    // Optional 4K Cryo Earth wallpaper underneath subtle animated HUD canvas
    Image {
        anchors.fill: parent
        source: "/usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.32
        asynchronous: true
    }

    Canvas {
        id: bgCanvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d");
            var w = width, h = height, cx = w / 2, cy = h / 2;
            ctx.clearRect(0, 0, w, h);

            // Subtle dark vignette
            var grad = ctx.createRadialGradient(cx, cy, 40, cx, cy, Math.max(w, h) * 0.65);
            grad.addColorStop(0, "rgba(4, 14, 30, 0.35)");
            grad.addColorStop(1, "rgba(2, 6, 18, 0.86)");
            ctx.fillStyle = grad;
            ctx.fillRect(0, 0, w, h);

            // Neon Holographic Grid
            ctx.strokeStyle = "rgba(56, 236, 255, 0.06)";
            ctx.lineWidth = 1;
            for (var x = 0; x < w; x += 64) {
                ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, h); ctx.stroke();
            }
            for (var y = 0; y < h; y += 64) {
                ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(w, y); ctx.stroke();
            }

            // Counter-Rotating Concentric Holographic Rings (Cryo Cyan + Electric Violet)
            var R = Math.min(w, h) * 0.33;
            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(root.tick * 0.5);
            ctx.strokeStyle = "rgba(56, 236, 255, 0.50)";
            ctx.lineWidth = 2.6;
            for (var i = 0; i < 6; i++) {
                ctx.beginPath();
                ctx.arc(0, 0, R, i * Math.PI / 3, i * Math.PI / 3 + 0.72);
                ctx.stroke();
            }
            ctx.restore();

            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(-root.tick * 0.75);
            ctx.strokeStyle = "rgba(106, 255, 156, 0.42)";
            ctx.lineWidth = 2.0;
            for (var j = 0; j < 8; j++) {
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.86, j * Math.PI / 4, j * Math.PI / 4 + 0.48);
                ctx.stroke();
            }
            ctx.restore();
        }
    }

    // Center Holographic Authentication Card
    Rectangle {
        id: authCard
        width: 430
        height: 400
        anchors.centerIn: parent
        radius: 10
        color: "#dd040c1a"
        border.width: 1.5
        border.color: "#38ecff"

        Column {
            anchors.fill: parent
            anchors.margins: 26
            spacing: 12

            // Official CyberDeckOS Logo Badge
            Image {
                width: 60
                height: 60
                source: "/usr/share/pixmaps/cyberdeckos-logo.png"
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
                smooth: true
            }

            Text {
                text: "◈ CYBERDECK OS v2.5.0 // OPERATOR AUTH"
                color: "#38ecff"
                font.family: "JetBrains Mono"
                font.pixelSize: 14
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: root.clockText
                color: "#8cd9f0"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // Username Field (Pure QtQuick Rectangle + TextInput — zero QtQuick.Controls dependency!)
            Rectangle {
                width: parent.width
                height: 40
                radius: 4
                color: "#020814"
                border.width: 1.5
                border.color: userInput.activeFocus ? "#6aff9c" : "#1f6f8b"

                TextInput {
                    id: userInput
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    text: (typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "whitehat"
                    color: "#e8fbff"
                    selectionColor: "#1a5c78"
                    selectedTextColor: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    clip: true
                    KeyNavigation.tab: passwordInput
                    Keys.onReturnPressed: passwordInput.forceActiveFocus()
                    Keys.onEnterPressed: passwordInput.forceActiveFocus()
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    text: "Operator Username"
                    color: "#4a778d"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                    visible: userInput.text.length === 0
                }
            }

            // Password Field
            Rectangle {
                width: parent.width
                height: 40
                radius: 4
                color: "#020814"
                border.width: 1.5
                border.color: passwordInput.activeFocus ? "#6aff9c" : "#38ecff"

                TextInput {
                    id: passwordInput
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: "#e8fbff"
                    selectionColor: "#1a5c78"
                    selectedTextColor: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    focus: true
                    clip: true
                    KeyNavigation.tab: userInput
                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    text: "Passphrase (default: cyberdeck)"
                    color: "#4a778d"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                    visible: passwordInput.text.length === 0
                }
            }

            // Initiate Session Button (Pure QtQuick Rectangle + MouseArea — immune to SddmComponents clash!)
            Rectangle {
                id: loginBtn
                width: parent.width
                height: 42
                radius: 4
                color: loginMouse.pressed ? "#0c4b6e" : (loginMouse.containsMouse ? "#0a3654" : "#061d33")
                border.color: loginMouse.containsMouse ? "#6aff9c" : "#38ecff"
                border.width: 1.5

                Text {
                    anchors.centerIn: parent
                    text: "INITIATE HOLOGRAPHIC SESSION ▸"
                    color: "#6aff9c"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                    font.bold: true
                }

                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.doLogin()
                }
            }

            // Status / Error Readout
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.errorText.length > 0 ? root.errorText : "CYBERSHIELD APEX v2.5.0 • FUTURISTICSOFTWARES.DEV"
                color: root.errorText.length > 0 ? "#ff4d6d" : "#5d8fa6"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                elide: Text.ElideRight
            }

            // Bottom Power Actions (Reboot / Shutdown)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                Rectangle {
                    width: 110
                    height: 28
                    radius: 4
                    color: rebootMa.containsMouse ? "#122a40" : "#071426"
                    border.color: "#2b6e8c"
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "↻ REBOOT"
                        color: "#8cd9f0"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 10
                        font.bold: true
                    }
                    MouseArea {
                        id: rebootMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (typeof sddm !== "undefined" && sddm) sddm.reboot()
                    }
                }

                Rectangle {
                    width: 118
                    height: 28
                    radius: 4
                    color: powerMa.containsMouse ? "#3b1020" : "#180912"
                    border.color: "#8c2b43"
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "⏻ SHUTDOWN"
                        color: "#ff6b86"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 10
                        font.bold: true
                    }
                    MouseArea {
                        id: powerMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (typeof sddm !== "undefined" && sddm) sddm.powerOff()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        passwordInput.forceActiveFocus();
    }
}
