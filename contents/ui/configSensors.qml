import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    property string cfg_sysLabelStyle
    property alias cfg_sysRingGap: sysRingGap.value
    property alias cfg_sysRingWidth: sysRingWidth.value
    property alias cfg_enableAlerts: enableAlerts.checked
    property string cfg_alertColor
    property alias cfg_loadAlertPct: loadAlertPct.value
    property alias cfg_tempAlertC: tempAlertC.value
    property alias cfg_lowBatAlertPct: lowBatAlertPct.value
    property alias cfg_showCpuRing: showCpuRing.checked
    property alias cfg_showRamRing: showRamRing.checked
    property alias cfg_showBatRing: showBatRing.checked
    property alias cfg_showGpuRing: showGpuRing.checked
    property alias cfg_showTempRing: showTempRing.checked
    property alias cfg_showNetRing: showNetRing.checked
    property alias cfg_showDiskRing: showDiskRing.checked
    property string cfg_cpuRingColor
    property string cfg_ramRingColor
    property string cfg_batRingColor
    property string cfg_gpuRingColor
    property string cfg_tempRingColor
    property string cfg_netRingColor
    property string cfg_diskRingColor

    readonly property var lblModes: [
        { label: i18n("Moving Symbol Capsules (Rides Arc Tip)"), val: "capsule" },
        { label: i18n("Classic Text at Track End"), val: "text" }
    ]
    function lblIdx() {
        for (var i = 0; i < lblModes.length; i++) if (lblModes[i].val === cfg_sysLabelStyle) return i
        return 0
    }
    Kirigami.FormLayout {
        QQC2.ComboBox { Kirigami.FormData.label: i18n("Readout style:"); model: lblModes; textRole: "label"; currentIndex: lblIdx(); onActivated: cfg_sysLabelStyle = lblModes[currentIndex].val }
        RowLayout { Kirigami.FormData.label: i18n("System ring spacing:"); QQC2.Slider { id: sysRingGap; from: 6; to: 40; stepSize: 1 } QQC2.Label { text: Math.round(sysRingGap.value) + " px" } }
        RowLayout { Kirigami.FormData.label: i18n("Arc thickness:"); QQC2.Slider { id: sysRingWidth; from: 1.5; to: 8.0; stepSize: 0.5 } QQC2.Label { text: sysRingWidth.value.toFixed(1) + " px" } }
        QQC2.CheckBox { id: enableAlerts; Kirigami.FormData.label: i18n("Alerts:"); text: i18n("Pulse warning color on high load / temp / low battery") }
        KQuickControls.ColorButton { enabled: enableAlerts.checked; Kirigami.FormData.label: i18n("Alert pulse color:"); showAlphaChannel: true; color: cfg_alertColor; onColorChanged: cfg_alertColor = color.toString() }
        RowLayout { enabled: enableAlerts.checked; Kirigami.FormData.label: i18n("CPU / RAM / GPU threshold:"); QQC2.Slider { id: loadAlertPct; from: 50; to: 98; stepSize: 2 } QQC2.Label { text: Math.round(loadAlertPct.value) + "%" } }
        RowLayout { enabled: enableAlerts.checked; Kirigami.FormData.label: i18n("Temp threshold:"); QQC2.Slider { id: tempAlertC; from: 55; to: 100; stepSize: 5 } QQC2.Label { text: Math.round(tempAlertC.value) + "°C" } }
        RowLayout { enabled: enableAlerts.checked; Kirigami.FormData.label: i18n("Low battery threshold:"); QQC2.Slider { id: lowBatAlertPct; from: 5; to: 50; stepSize: 5 } QQC2.Label { text: Math.round(lowBatAlertPct.value) + "%" } }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: showCpuRing; Kirigami.FormData.label: i18n("Gauges:"); text: i18n("CPU usage arc") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("CPU color:"); showAlphaChannel: true; color: cfg_cpuRingColor; onColorChanged: cfg_cpuRingColor = color.toString() }

        QQC2.CheckBox { id: showRamRing; text: i18n("RAM usage arc") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("RAM color:"); showAlphaChannel: true; color: cfg_ramRingColor; onColorChanged: cfg_ramRingColor = color.toString() }

        QQC2.CheckBox { id: showBatRing; text: i18n("Battery level arc") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Battery color:"); showAlphaChannel: true; color: cfg_batRingColor; onColorChanged: cfg_batRingColor = color.toString() }

        QQC2.CheckBox { id: showGpuRing; text: i18n("GPU usage arc") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("GPU color:"); showAlphaChannel: true; color: cfg_gpuRingColor; onColorChanged: cfg_gpuRingColor = color.toString() }

        QQC2.CheckBox { id: showTempRing; text: i18n("CPU temperature arc (°C)") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Temp color:"); showAlphaChannel: true; color: cfg_tempRingColor; onColorChanged: cfg_tempRingColor = color.toString() }

        QQC2.CheckBox { id: showNetRing; text: i18n("Network speed arc (DL + UL)") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Network color:"); showAlphaChannel: true; color: cfg_netRingColor; onColorChanged: cfg_netRingColor = color.toString() }

        QQC2.CheckBox { id: showDiskRing; text: i18n("Disk I/O throughput arc") }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Disk color:"); showAlphaChannel: true; color: cfg_diskRingColor; onColorChanged: cfg_diskRingColor = color.toString() }
    }
}
