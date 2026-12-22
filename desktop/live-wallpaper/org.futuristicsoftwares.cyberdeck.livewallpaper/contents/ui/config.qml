import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    property alias cfg_Scene: sceneCombo.currentValue
    property alias cfg_PrimaryColor: primaryField.text
    property alias cfg_SecondaryColor: secondaryField.text
    property alias cfg_AutoCycle: autoCycleCheck.checked

    QQC2.ComboBox {
        id: sceneCombo
        Kirigami.FormData.label: "Holographic Scene:"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "00 Signature Counter-Rotating Gauge Ring (Default)", value: "gauge-rotator" },
            { text: "01 Orbital 3D Earth & HUD Radar", value: "orbital-earth" },
            { text: "02 Vertical Cyber Matrix Rain", value: "matrix-rain" },
            { text: "03 Synthwave 3D Neon Horizon Grid", value: "neon-horizon" },
            { text: "04 Quantum Neural Constellation", value: "neural-mesh" },
            { text: "05 Holographic Hex-Shield Reactor", value: "hex-reactor" },
            { text: "06 Deep-Space Warp Hyperdrive", value: "warp-hyperdrive" },
            { text: "07 Global Cyber Warfare Topology", value: "cyber-warfare" },
            { text: "08 Neon Plasma Spectrum Waves", value: "plasma-waves" },
            { text: "09 Circuit PCB Data Pulses", value: "circuit-pulses" }
        ]
    }

    QQC2.TextField {
        id: primaryField
        Kirigami.FormData.label: "Primary HUD Color:"
        placeholderText: "#38ecff"
    }

    QQC2.TextField {
        id: secondaryField
        Kirigami.FormData.label: "Secondary Accent:"
        placeholderText: "#6aff9c"
    }

    QQC2.CheckBox {
        id: autoCycleCheck
        Kirigami.FormData.label: "Auto-Cycle Scenes:"
        text: "Rotate through all 9 holographic scenes every 28s"
    }
}
