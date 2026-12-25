import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_position
    property alias cfg_edgeMargin: edgeMargin.value
    property string cfg_ringStyle
    property string cfg_capsuleStyle
    property alias cfg_showRings: showRings.checked
    property alias cfg_showHourRing: showHourRing.checked
    property alias cfg_showCenterHour: showCenterHour.checked
    property alias cfg_showTickLabels: showTickLabels.checked
    property alias cfg_ringDiameter: ringDiameter.value
    property alias cfg_sysDiameter: sysDiameter.value
    property alias cfg_ringGap: ringGap.value
    property alias cfg_sysRingGap: sysRingGap.value
    property alias cfg_arcSweepDeg: arcSweepDeg.value
    property alias cfg_sysArcSweepDeg: sysArcSweepDeg.value
    property alias cfg_ringOpacity: ringOpacity.value
    property alias cfg_focusAngleDeg: focusAngleDeg.value
    property alias cfg_tickLabelSize: tickLabelSize.value
    property alias cfg_hourOffsetX: hourOffsetX.value
    property alias cfg_hourOffsetY: hourOffsetY.value
    property alias cfg_dateGap: dateGap.value
    property alias cfg_dateSize: dateSize.value
    property alias cfg_hourSize: hourSize.value
    property alias cfg_ringOffsetX: ringOffsetX.value
    property alias cfg_ringOffsetY: ringOffsetY.value
    property alias cfg_sysOffsetX: sysOffsetX.value
    property alias cfg_sysOffsetY: sysOffsetY.value
    property alias cfg_dragLayoutMode: dragLayoutMode.checked

    readonly property var posList: [
        { label: "top-left",      val: "top-left",      ang: 45,  arc: 234, ox: -8,  oy: -12 },
        { label: "top-center",    val: "top-center",    ang: 90,  arc: 210, ox: -48, oy: -48 },
        { label: "top-right",     val: "top-right",     ang: 135, arc: 234, ox: -92, oy: -12 },
        { label: "middle-left",   val: "middle-left",   ang: 0,   arc: 210, ox: -12, oy: -18 },
        { label: "middle-center", val: "middle-center", ang: 180, arc: 360, ox: -34, oy: -18 },
        { label: "middle-right",  val: "middle-right",  ang: 180, arc: 210, ox: -96, oy: -18 },
        { label: "bottom-left",   val: "bottom-left",   ang: 135, arc: 234, ox: -12, oy: -18 },
        { label: "bottom-center", val: "bottom-center", ang: 270, arc: 210, ox: -48, oy: 12  },
        { label: "bottom-right",  val: "bottom-right",  ang: 225, arc: 234, ox: -92, oy: -24 }
    ]

    readonly property var ringStyles: [
        { label: i18n("Original Kronos (All 00–59 + Outer Dots)"), val: "kronos" },
        { label: i18n("Classic Vernier (5-Step Ticks + Track Line)"), val: "vernier" },
        { label: i18n("Minimalist Dots Only"), val: "dots" },
        { label: i18n("Swiss Railway (Bold Baton Indices)"), val: "swiss" },
        { label: i18n("Radar Crosshair (Dual Reticle + 15-Step)"), val: "radar" },
        { label: i18n("Minimalist Solid Arc (Clean Line Only)"), val: "arc" },
        { label: i18n("Tachymeter Chrono (1/5s Sub-ticks + Bezel)"), val: "tachymeter" },
        { label: i18n("Orbital Pulse (Glowing Comet Nodes)"), val: "orbital" },
        { label: i18n("Sunburst Guilloche (Engraved Radial Rays)"), val: "guilloche" },
        { label: i18n("Geneva Fluted Bezel (Luxury Watch Ridges)"), val: "fluted" },
        { label: i18n("Constellation Web (Connected Star Nodes)"), val: "constellation" },
        { label: i18n("Roman Horology (Classical Numerals)"), val: "roman" },
        { label: i18n("Binary Matrix (0/1 Bitstream Track)"), val: "binary" },
        { label: i18n("Sawtooth Turbine (Angled Aero Blades)"), val: "turbine" },
        { label: i18n("Double Railroad (Twin Track + Sleepers)"), val: "railroad" },
        { label: i18n("Neon Segment (Segmented LED Bars)"), val: "segments" },
        { label: i18n("Compass Rose (Cardinal + Intercardinal)"), val: "compass" },
        { label: i18n("Quantum Dashes (Dynamic Tapered Strokes)"), val: "quantum" },
        { label: i18n("Diamond Lozenge (Faceted Gem Indices)"), val: "diamond" },
        { label: i18n("Hexagon Honeycomb (Geometric Tech Nodes)"), val: "hexagon" },
        { label: i18n("Heartline ECG (Biometric Pulse Wave)"), val: "ecg" },
        { label: i18n("Circuit Trace (PCB Via Pads + Traces)"), val: "circuit" },
        { label: i18n("Art Deco Sunrays (Gatsby Fan Chevrons)"), val: "artdeco" },
        { label: i18n("Spiral Galaxy (Vortex Orbiting Dots)"), val: "spiral" },
        { label: i18n("Morse Code (Dot-Dash Signal Track)"), val: "morse" }
    ]

    readonly property var capStyles: [
        { label: i18n("Double Chronograph Bezel (Inner + Outer Ring)"), val: "double" },
        { label: i18n("Classic Single Border"), val: "single" },
        { label: i18n("Minimalist Borderless Pill"), val: "pill" },
        { label: i18n("Solid Accent Badge"), val: "accent" }
    ]
    function capIndex() {
        for (var i = 0; i < capStyles.length; i++) if (capStyles[i].val === cfg_capsuleStyle) return i
        return 0
    }
    function posIndex() {
        for (var i = 0; i < posList.length; i++) if (posList[i].val === cfg_position) return i
        return 6
    }

    function styleIndex() {
        for (var i = 0; i < ringStyles.length; i++) if (ringStyles[i].val === cfg_ringStyle) return i
        return 0
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Position:")
            model: posList; textRole: "label"; currentIndex: posIndex()
            onActivated: {
                var p = posList[currentIndex]
                cfg_position = p.val; focusAngleDeg.value = p.ang; arcSweepDeg.value = p.arc; sysArcSweepDeg.value = p.arc; hourOffsetX.value = p.ox; hourOffsetY.value = p.oy
            }
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Edge margin:")
            QQC2.Slider { id: edgeMargin; from: 0; to: 120; stepSize: 2 }
            QQC2.Label { text: Math.round(edgeMargin.value) + " px" }
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Ring style:")
            model: ringStyles; textRole: "label"; currentIndex: styleIndex()
            onActivated: cfg_ringStyle = ringStyles[currentIndex].val
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Capsule style:")
            model: capStyles; textRole: "label"; currentIndex: capIndex()
            onActivated: cfg_capsuleStyle = capStyles[currentIndex].val
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox { id: showRings; Kirigami.FormData.label: i18n("Show:"); text: i18n("Rings") }
        QQC2.CheckBox { id: showHourRing; text: i18n("Hour ring & capsule (Triple-ring mode)") }
        QQC2.CheckBox { id: showCenterHour; text: i18n("Large center hour digits") }
        QQC2.CheckBox { id: showTickLabels; text: i18n("Tick labels (00–59)") }
        QQC2.CheckBox { id: dragLayoutMode; text: i18n("Interactive mouse drag-and-drop mode") }

        RowLayout { Kirigami.FormData.label: i18n("Ring diameter:"); QQC2.Slider { id: ringDiameter; from: 0.15; to: 0.48; stepSize: 0.01 } QQC2.Label { text: ringDiameter.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Sensor ring diameter:"); QQC2.Slider { id: sysDiameter; from: 0.15; to: 0.52; stepSize: 0.01 } QQC2.Label { text: sysDiameter.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Ring spacing:"); QQC2.Slider { id: ringGap; from: 12; to: 80; stepSize: 1 } QQC2.Label { text: Math.round(ringGap.value) + " px" } }
        RowLayout { Kirigami.FormData.label: i18n("Sensor ring spacing:"); QQC2.Slider { id: sysRingGap; from: 6; to: 40; stepSize: 1 } QQC2.Label { text: Math.round(sysRingGap.value) + " px" } }
        RowLayout { Kirigami.FormData.label: i18n("Ring arc:"); QQC2.Slider { id: arcSweepDeg; from: 0; to: 360; stepSize: 2 } QQC2.Label { text: Math.round(arcSweepDeg.value) + "°" } }
        RowLayout { Kirigami.FormData.label: i18n("Sensor ring arc:"); QQC2.Slider { id: sysArcSweepDeg; from: 0; to: 360; stepSize: 2 } QQC2.Label { text: Math.round(sysArcSweepDeg.value) + "°" } }
        RowLayout { Kirigami.FormData.label: i18n("Ring opacity:"); QQC2.Slider { id: ringOpacity; from: 0.0; to: 1.0; stepSize: 0.02 } QQC2.Label { text: ringOpacity.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Rotation offset:"); QQC2.Slider { id: focusAngleDeg; from: 0; to: 355; stepSize: 5 } QQC2.Label { text: Math.round(focusAngleDeg.value) + "°" } }
        RowLayout { Kirigami.FormData.label: i18n("Tick label size:"); QQC2.Slider { id: tickLabelSize; from: 0.50; to: 2.00; stepSize: 0.05 } QQC2.Label { text: tickLabelSize.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Hour/Date X offset:"); QQC2.Slider { id: hourOffsetX; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(hourOffsetX.value) } }
        RowLayout { Kirigami.FormData.label: i18n("Hour/Date Y offset:"); QQC2.Slider { id: hourOffsetY; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(hourOffsetY.value) } }
        RowLayout { Kirigami.FormData.label: i18n("Hour to Date gap:"); QQC2.Slider { id: dateGap; from: -10; to: 40; stepSize: 1 } QQC2.Label { text: Math.round(dateGap.value) + " px" } }
        RowLayout { Kirigami.FormData.label: i18n("Hero digit size:"); QQC2.Slider { id: hourSize; from: 0.40; to: 2.00; stepSize: 0.05 } QQC2.Label { text: hourSize.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Date text size:"); QQC2.Slider { id: dateSize; from: 0.50; to: 2.00; stepSize: 0.05 } QQC2.Label { text: dateSize.value.toFixed(2) } }
        RowLayout { Kirigami.FormData.label: i18n("Clock Rings X offset:"); QQC2.Slider { id: ringOffsetX; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(ringOffsetX.value) } }
        RowLayout { Kirigami.FormData.label: i18n("Clock Rings Y offset:"); QQC2.Slider { id: ringOffsetY; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(ringOffsetY.value) } }
        RowLayout { Kirigami.FormData.label: i18n("Sensor Rings X offset:"); QQC2.Slider { id: sysOffsetX; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(sysOffsetX.value) } }
        RowLayout { Kirigami.FormData.label: i18n("Sensor Rings Y offset:"); QQC2.Slider { id: sysOffsetY; from: -180; to: 180; stepSize: 2 } QQC2.Label { text: Math.round(sysOffsetY.value) } }
    }
}
