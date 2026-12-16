import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory { name: i18n("Appearance & Colors"); icon: "preferences-desktop-color"; source: "configGeneral.qml" }
    ConfigCategory { name: i18n("System Rings"); icon: "utilities-system-monitor"; source: "configSensors.qml" }
    ConfigCategory { name: i18n("Fonts & Click Actions"); icon: "preferences-desktop-font"; source: "configBehavior.qml" }
    ConfigCategory { name: i18n("Geometry & Layout"); icon: "transform-scale"; source: "configGeometry.qml" }
}
