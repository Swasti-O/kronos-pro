import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_clickAction
    property alias cfg_pomodoroMinutes: pomodoroMinutes.value
    property alias cfg_liteMode: liteMode.checked
    property string cfg_hourFont
    property string cfg_dateFont
    property string cfg_ringFont

    readonly property var actions: [
        { label: i18n("Toggle Chronograph Stopwatch"), val: "stopwatch" },
        { label: i18n("Start Orbital Pomodoro Focus Timer"), val: "pomodoro" },
        { label: i18n("Open Interactive Month Calendar"), val: "calendar" },
        { label: i18n("Disabled (Click-through)"), val: "none" }
    ]

    function actIdx() {
        for (var i = 0; i < actions.length; i++) if (actions[i].val === cfg_clickAction) return i
        return 0
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("On widget click:")
            model: actions; textRole: "label"; currentIndex: actIdx()
            onActivated: cfg_clickAction = actions[currentIndex].val
        }
        RowLayout {
            visible: cfg_clickAction === "pomodoro"
            Kirigami.FormData.label: i18n("Pomodoro duration:")
            QQC2.Slider { id: pomodoroMinutes; from: 5; to: 90; stepSize: 5 }
            QQC2.Label { text: Math.round(pomodoroMinutes.value) + " min" }
        }
        QQC2.CheckBox {
            id: liteMode
            Kirigami.FormData.label: i18n("Performance:")
            text: i18n("Lite / Eco Mode (30 FPS cap for lower GPU usage)")
        }
        QQC2.ComboBox { Kirigami.FormData.label: i18n("Hour font:"); editable: true; model: Qt.fontFamilies(); editText: cfg_hourFont; onActivated: cfg_hourFont = currentText; onEditTextChanged: cfg_hourFont = editText }
        QQC2.ComboBox { Kirigami.FormData.label: i18n("Date font:"); editable: true; model: Qt.fontFamilies(); editText: cfg_dateFont; onActivated: cfg_dateFont = currentText; onEditTextChanged: cfg_dateFont = editText }
        QQC2.ComboBox { Kirigami.FormData.label: i18n("Ring & Capsule font:"); editable: true; model: Qt.fontFamilies(); editText: cfg_ringFont; onActivated: cfg_ringFont = currentText; onEditTextChanged: cfg_ringFont = editText }
    }
}
