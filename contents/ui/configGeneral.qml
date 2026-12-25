import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls

KCM.SimpleKCM {
    property alias cfg_syncPlasmaAccent: syncPlasmaAccent.checked
    property string cfg_auraStyle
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

    readonly property var themes: [
        { name: i18n("Custom / Select a theme..."), p: null },
        { name: i18n("Default Slate"), p: ["#5b859c","#ffffff","#ffffff","#88ffffff","#ffffff","#eb1c1c1e","#73ffffff","#4cc9f0","#f72585","#4ade80","#a855f7","#fb923c","none"] },
        { name: i18n("Cyberpunk Neon"), p: ["#00f5d4","#ffbe0b","#ff006e","#8800f5d4","#00f5d4","#f00b0914","#99ff006e","#00f5d4","#ff006e","#ffbe0b","#8338ec","#fb5607","none"] },
        { name: i18n("Minimal Monochrome"), p: ["#e5e5e5","#a3a3a3","#ffffff","#66ffffff","#ffffff","#e6121212","#66ffffff","#d4d4d4","#a3a3a3","#737373","#e5e5e5","#8a8a8a","none"] },
        { name: i18n("Amber Chronograph"), p: ["#f59e0b","#fde68a","#fbbf24","#77f59e0b","#fef3c7","#f01c130a","#88f59e0b","#f59e0b","#ef4444","#84cc16","#eab308","#f97316","none"] },
        { name: i18n("Nordic Frost"), p: ["#88c0d0","#eceff4","#81a1c1","#8888c0d0","#eceff4","#eb2e3440","#8888c0d0","#88c0d0","#b48ead","#a3be8c","#5e81ac","#d08770","none"] },
        { name: i18n("Crimson Tachymeter"), p: ["#ef4444","#f8fafc","#dc2626","#88f87171","#ffffff","#f0141416","#99ef4444","#ef4444","#f97316","#22c55e","#eab308","#f43f5e","none"] },
        { name: i18n("Emerald Matrix"), p: ["#10b981","#a7f3d0","#34d399","#7710b981","#ecfdf5","#f006140e","#8810b981","#10b981","#06b6d4","#84cc16","#3b82f6","#f59e0b","none"] },
        { name: i18n("Dracula Orchid"), p: ["#bd93f9","#f8f8f2","#ff79c6","#88bd93f9","#f8f8f2","#f01e1f29","#99bd93f9","#8be9fd","#ff79c6","#50fa7b","#bd93f9","#ffb86c","none"] },
        { name: i18n("Bugatti Chiron Pur Sport"), p: ["#00a8ff","#f1f5f9","#38bdf8","#8800a8ff","#ffffff","#f0090d16","#9900a8ff","#00a8ff","#ef4444","#10b981","#6366f1","#f97316","none"] },
        { name: i18n("Celestial Observatory"), p: ["#e2c07d","#f8fafc","#cbd5e1","#77e2c07d","#fef3c7","#f00b1021","#88e2c07d","#60a5fa","#c084fc","#34d399","#f472b6","#fbbf24","none"] },
        { name: i18n("Geneva Fluted Jubilee"), p: ["#d4af37","#fafaf9","#fde047","#77d4af37","#fefce8","#f0181512","#88d4af37","#eab308","#f97316","#22c55e","#a855f7","#ef4444","none"] },
        { name: i18n("F-22 Stealth HUD"), p: ["#22c55e","#bbf7d0","#4ade80","#7722c55e","#dcfce7","#f005120a","#8822c55e","#22c55e","#eab308","#10b981","#06b6d4","#ef4444","none"] },
        { name: i18n("Solar Flare Gold"), p: ["#fbbf24","#fffbeb","#f59e0b","#77fbbf24","#fef3c7","#f01a1106","#88fbbf24","#f59e0b","#ef4444","#84cc16","#fb923c","#dc2626","none"] },
        { name: i18n("Arctic Glacier"), p: ["#38bdf8","#f0f9ff","#7dd3fc","#7738bdf8","#e0f2fe","#f0081826","#8838bdf8","#38bdf8","#818cf8","#2dd4bf","#60a5fa","#f472b6","none"] },
        { name: i18n("Tokyo Midnight"), p: ["#f43f5e","#ffe4e6","#fb7185","#77f43f5e","#fff1f2","#f0140812","#88f43f5e","#f43f5e","#c084fc","#34d399","#38bdf8","#fb923c","none"] },
        { name: i18n("Catppuccin Mocha"), p: ["#cba6f7","#cdd6f4","#f5c2e7","#77cba6f7","#cdd6f4","#f01e1e2e","#88cba6f7","#89b4fa","#f38ba8","#a6e3a1","#cba6f7","#fab387","none"] },
        { name: i18n("Gruvbox Retro"), p: ["#fabd2f","#ebdbb2","#fe8019","#77fabd2f","#fbf1c7","#f0282828","#88fabd2f","#83a598","#fb4934","#b8bb26","#d3869b","#fe8019","none"] },
        { name: i18n("Solarized Titanium"), p: ["#2aa198","#eee8d5","#268bd2","#772aa198","#fdf6e3","#f0002b36","#882aa198","#268bd2","#dc322f","#859900","#6c71c4","#cb4b16","none"] },
        { name: i18n("Rose Pine Dawn"), p: ["#ebbcba","#e0def4","#f6c177","#77ebbcba","#faf4ed","#f0191724","#88ebbcba","#9ccfd8","#eb6f92","#31748f","#c4a7e7","#f6c177","none"] },
        { name: i18n("Obsidian Carbon"), p: ["#94a3b8","#f8fafc","#cbd5e1","#6694a3b8","#f1f5f9","#f209090b","#7794a3b8","#64748b","#ef4444","#22c55e","#a855f7","#f59e0b","none"] },
        { name: i18n("Synthwave Sunset"), p: ["#ff2a85","#fde047","#ff7b00","#77ff2a85","#fff0f6","#f0180926","#99ff2a85","#00f5d4","#ff2a85","#fde047","#9b5de5","#ff7b00","none"] },
        { name: i18n("Emerald Forest"), p: ["#34d399","#ecfdf5","#10b981","#7734d399","#d1fae5","#f0061710","#8834d399","#10b981","#f59e0b","#84cc16","#06b6d4","#ef4444","none"] },
        { name: i18n("Royal Sapphire"), p: ["#60a5fa","#eff6ff","#3b82f6","#7760a5fa","#dbeafe","#f0091326","#8860a5fa","#3b82f6","#f43f5e","#10b981","#8b5cf6","#f59e0b","none"] },
        { name: i18n("Copper Steampunk"), p: ["#d97706","#fef3c7","#b45309","#77d97706","#fffbeb","#f01c1108","#88d97706","#d97706","#dc2626","#65a30d","#0284c7","#ea580c","none"] },
        { name: i18n("✨ Prismatic Fiber Burst"), p: ["#38bdf8","#ffffff","#f472b6","#88a855f7","#ffffff","#f00b0f19","#9938bdf8","#38bdf8","#f472b6","#4ade80","#a855f7","#fb923c","fiber"] },
        { name: i18n("✨ Sapphire Warp Burst"), p: ["#00d2ff","#e0f7ff","#3b82f6","#8800d2ff","#ffffff","#f0061224","#9900d2ff","#00d2ff","#6366f1","#2dd4bf","#38bdf8","#f43f5e","warp"] },
        { name: i18n("✨ Cyber Pulse Wave"), p: ["#00f5d4","#fef08a","#ff007f","#8800f5d4","#00f5d4","#f0090814","#99ff007f","#00f5d4","#ff007f","#facc15","#a855f7","#fb923c","pulse"] },
        { name: i18n("✨ Liquid Plasma Ripples"), p: ["#c084fc","#fae8ff","#e879f9","#88c084fc","#ffffff","#f0140a24","#99e879f9","#38bdf8","#e879f9","#4ade80","#c084fc","#fb7185","plasma"] },
        { name: i18n("✨ Astral Constellation Web"), p: ["#e2c07d","#f8fafc","#93c5fd","#88e2c07d","#fef3c7","#f0080d1a","#99e2c07d","#60a5fa","#c084fc","#34d399","#fbbf24","#f472b6","constellation"] },
        { name: i18n("✨ Starlight Drift"), p: ["#cbd5e1","#ffffff","#94a3b8","#77cbd5e1","#f8fafc","#f0090b10","#88cbd5e1","#60a5fa","#f472b6","#4ade80","#a78bfa","#fbbf24","starlight"] },
        { name: i18n("✨ Solar Embers"), p: ["#fb923c","#fef3c7","#ef4444","#88fb923c","#fffbeb","#f01c0b06","#99fb923c","#f97316","#ef4444","#84cc16","#eab308","#dc2626","embers"] },
        { name: i18n("✨ Emerald Matrix Rain"), p: ["#22c55e","#dcfce7","#10b981","#8822c55e","#ecfdf5","#f0041409","#9922c55e","#22c55e","#06b6d4","#84cc16","#14b8a6","#eab308","matrix"] },
        { name: i18n("✨ Aurora Borealis Wave"), p: ["#2dd4bf","#ecfeff","#34d399","#88a855f7","#f0fdfa","#f006161a","#992dd4bf","#2dd4bf","#a855f7","#4ade80","#38bdf8","#f472b6","aurora"] },
        { name: i18n("✨ Nebula Orbit"), p: ["#f472b6","#fdf2f8","#818cf8","#88f472b6","#ffffff","#f0120922","#99f472b6","#38bdf8","#f472b6","#34d399","#818cf8","#fb923c","nebula"] },
        { name: i18n("✨ Cherry Blossoms"), p: ["#fda4af","#fff1f2","#f472b6","#88fda4af","#ffe4e6","#f01c0c14","#99fda4af","#f472b6","#fb7185","#4ade80","#c084fc","#fbbf24","blossom"] },
        { name: i18n("✨ Crimson Sparks"), p: ["#f43f5e","#ffe4e6","#ef4444","#88f43f5e","#fff1f2","#f01a060a","#99f43f5e","#f43f5e","#f97316","#22c55e","#eab308","#dc2626","sparks"] },
        { name: i18n("✨ Golden Stardust"), p: ["#facc15","#fefce8","#eab308","#88facc15","#fef9c3","#f0181307","#99facc15","#eab308","#f97316","#4ade80","#38bdf8","#f43f5e","stardust"] }
    ]

    readonly property var auraList: [
        { label: i18n("None (0% GPU Overlay Overhead)"), val: "none" },
        { label: i18n("Prismatic Fiber Burst"), val: "fiber" },
        { label: i18n("Sapphire Warp Burst"), val: "warp" },
        { label: i18n("Cyber Pulse Wave"), val: "pulse" },
        { label: i18n("Liquid Plasma Ripples"), val: "plasma" },
        { label: i18n("Astral Constellation Web"), val: "constellation" },
        { label: i18n("Starlight Drift"), val: "starlight" },
        { label: i18n("Solar Embers"), val: "embers" },
        { label: i18n("Emerald Matrix Rain"), val: "matrix" },
        { label: i18n("Aurora Borealis Wave"), val: "aurora" },
        { label: i18n("Nebula Orbit"), val: "nebula" },
        { label: i18n("Cherry Blossoms"), val: "blossom" },
        { label: i18n("Crimson Sparks"), val: "sparks" },
        { label: i18n("Golden Stardust"), val: "stardust" }
    ]

    function auraIdx() {
        for (var i = 0; i < auraList.length; i++) if (auraList[i].val === cfg_auraStyle) return i
        return 0
    }

    function applyTheme(idx) {
        if (idx <= 0 || idx >= themes.length) return
        var t = themes[idx].p
        if (!t) return
        syncPlasmaAccent.checked = false
        cfg_hourColor = t[0]; cfg_dateColor = t[1]; cfg_minuteRingColor = t[2]; cfg_secondRingColor = t[3]
        cfg_capsuleTextColor = t[4]; cfg_capsuleFillColor = t[5]; cfg_capsuleBorderColor = t[6]
        cfg_cpuRingColor = t[7]; cfg_ramRingColor = t[8]; cfg_batRingColor = t[9]
        cfg_gpuRingColor = t[10]; cfg_tempRingColor = t[11]
        cfg_auraStyle = t[12] || "none"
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
            Kirigami.FormData.label: i18n("Preset themes (37):")
            model: []
            Component.onCompleted: {
                var arr = []
                for (var i = 0; i < themes.length; i++) arr.push(themes[i].name)
                model = arr
            }
            onActivated: applyTheme(currentIndex)
        }

        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Animated aura:")
            model: auraList; textRole: "label"; currentIndex: auraIdx()
            onActivated: cfg_auraStyle = auraList[currentIndex].val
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
