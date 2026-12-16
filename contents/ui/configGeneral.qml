import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    property alias cfg_syncPlasmaAccent: syncPlasmaAccent.checked
    property alias cfg_use24h: use24h.checked
    property alias cfg_showSeconds: showSeconds.checked
    property alias cfg_smoothSweep: smoothSweep.checked
    property alias cfg_showDate: showDate.checked
    property alias cfg_showWorldClock: showWorldClock.checked
    property string cfg_worldTzLabel
    property int cfg_worldTzOffsetMin
    property alias cfg_customTagline: customTagline.text
    property alias cfg_showShadow: showShadow.checked
    property alias cfg_glowIntensity: glowIntensity.value
    property string cfg_hourColor
    property string cfg_dateColor
    property string cfg_hourRingColor
    property string cfg_minuteRingColor
    property string cfg_secondRingColor
    property string cfg_capsuleTextColor
    property string cfg_capsuleFillColor
    property string cfg_capsuleBorderColor
    property string cfg_cpuRingColor
    property string cfg_ramRingColor
    property string cfg_batRingColor
    property string cfg_gpuRingColor
    property string cfg_tempRingColor

    function applyTheme(idx) {
        if (idx <= 0) return
        syncPlasmaAccent.checked = false
        var t = [
            null,
            ["#5b859c","#ffffff","#ffffff","#88ffffff","#ffffff","#eb1c1c1e","#73ffffff","#4cc9f0","#f72585","#4ade80","#a855f7","#fb923c"],
            ["#00f5d4","#ffbe0b","#ff006e","#8800f5d4","#00f5d4","#f00b0914","#99ff006e","#00f5d4","#ff006e","#ffbe0b","#8338ec","#fb5607"],
            ["#e5e5e5","#a3a3a3","#ffffff","#66ffffff","#ffffff","#e6121212","#66ffffff","#d4d4d4","#a3a3a3","#737373","#e5e5e5","#8a8a8a"],
            ["#f59e0b","#fde68a","#fbbf24","#77f59e0b","#fef3c7","#f01c130a","#88f59e0b","#f59e0b","#ef4444","#84cc16","#eab308","#f97316"],
            ["#88c0d0","#eceff4","#81a1c1","#8888c0d0","#eceff4","#eb2e3440","#8888c0d0","#88c0d0","#b48ead","#a3be8c","#5e81ac","#d08770"],
            ["#ef4444","#f8fafc","#dc2626","#88f87171","#ffffff","#f0141416","#99ef4444","#ef4444","#f97316","#22c55e","#eab308","#f43f5e"],
            ["#10b981","#a7f3d0","#34d399","#7710b981","#ecfdf5","#f006140e","#8810b981","#10b981","#06b6d4","#84cc16","#3b82f6","#f59e0b"],
            ["#bd93f9","#f8f8f2","#ff79c6","#88bd93f9","#f8f8f2","#f01e1f29","#99bd93f9","#8be9fd","#ff79c6","#50fa7b","#bd93f9","#ffb86c"]
        ][idx]
        cfg_hourColor = t[0]; cfg_dateColor = t[1]; cfg_minuteRingColor = t[2]; cfg_secondRingColor = t[3]
        cfg_capsuleTextColor = t[4]; cfg_capsuleFillColor = t[5]; cfg_capsuleBorderColor = t[6]
        cfg_cpuRingColor = t[7]; cfg_ramRingColor = t[8]; cfg_batRingColor = t[9]
        cfg_gpuRingColor = t[10]; cfg_tempRingColor = t[11]
    }

    readonly property var tzList: [
        { label: "UTC (Coordinated Universal Time)", tag: "UTC", off: 0 },
        { label: "GMT (London)", tag: "GMT", off: 0 },
        { label: "CET (Central Europe)", tag: "CET", off: 60 },
        { label: "IST (India Standard Time)", tag: "IST", off: 330 },
        { label: "JST (Tokyo)", tag: "JST", off: 540 },
        { label: "AEST (Sydney)", tag: "AEST", off: 600 },
        { label: "EST (New York)", tag: "EST", off: -300 },
        { label: "PST (Los Angeles)", tag: "PST", off: -480 }
    ]
    function tzIdx() {
        for (var i = 0; i < tzList.length; i++) if (tzList[i].tag === cfg_worldTzLabel) return i
        return 0
    }
    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: syncPlasmaAccent
            Kirigami.FormData.label: i18n("Dynamic color:")
            text: i18n("Auto-sync with KDE Plasma / wallpaper accent color")
        }

        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Preset themes:")
            model: [
                i18n("Custom / Select a theme..."),
                i18n("Default Slate"),
                i18n("Cyberpunk Neon"),
                i18n("Minimal Monochrome"),
                i18n("Amber Chronograph"),
                i18n("Nordic Frost"),
                i18n("Crimson Tachymeter"),
                i18n("Emerald Matrix"),
                i18n("Dracula Orchid")
            ]
            onActivated: applyTheme(currentIndex)
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: use24h; Kirigami.FormData.label: i18n("Format:"); text: i18n("24-hour clock") }
        QQC2.CheckBox { id: showSeconds; text: i18n("Show seconds ring & capsule") }
        QQC2.CheckBox { id: smoothSweep; text: i18n("Mechanical 60 FPS smooth sweep") }
        QQC2.CheckBox { id: showDate; text: i18n("Show date & day block") }
        QQC2.CheckBox { id: showWorldClock; text: i18n("Show secondary world clock") }
        QQC2.ComboBox {
            enabled: showWorldClock.checked
            Kirigami.FormData.label: i18n("World timezone:")
            model: tzList; textRole: "label"; currentIndex: tzIdx()
            onActivated: { cfg_worldTzLabel = tzList[currentIndex].tag; cfg_worldTzOffsetMin = tzList[currentIndex].off }
        }
        QQC2.TextField {
            id: customTagline
            Kirigami.FormData.label: i18n("Custom tagline:")
            placeholderText: i18n("Optional banner text (e.g. KRONOS // ARCH)")
        }
        QQC2.CheckBox { id: showShadow; text: i18n("Wallpaper contrast drop shadow") }
        RowLayout { Kirigami.FormData.label: i18n("Ambient radial glow:"); QQC2.Slider { id: glowIntensity; from: 0.0; to: 1.0; stepSize: 0.05 } QQC2.Label { text: Math.round(glowIntensity.value * 100) + "%" } }
        KQuickControls.ColorButton { enabled: !syncPlasmaAccent.checked; Kirigami.FormData.label: i18n("Hour digits:"); showAlphaChannel: true; color: cfg_hourColor; onColorChanged: cfg_hourColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Date & Day:"); showAlphaChannel: true; color: cfg_dateColor; onColorChanged: cfg_dateColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Hour ring:"); showAlphaChannel: true; color: cfg_hourRingColor; onColorChanged: cfg_hourRingColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Minute ring:"); showAlphaChannel: true; color: cfg_minuteRingColor; onColorChanged: cfg_minuteRingColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Second ring:"); showAlphaChannel: true; color: cfg_secondRingColor; onColorChanged: cfg_secondRingColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Capsule text:"); showAlphaChannel: true; color: cfg_capsuleTextColor; onColorChanged: cfg_capsuleTextColor = color.toString() }
        KQuickControls.ColorButton { Kirigami.FormData.label: i18n("Capsule fill:"); showAlphaChannel: true; color: cfg_capsuleFillColor; onColorChanged: cfg_capsuleFillColor = color.toString() }
        KQuickControls.ColorButton { enabled: !syncPlasmaAccent.checked; Kirigami.FormData.label: i18n("Capsule border:"); showAlphaChannel: true; color: cfg_capsuleBorderColor; onColorChanged: cfg_capsuleBorderColor = color.toString() }
    }
}
