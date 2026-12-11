import Jozet.System 1.0
pragma Singleton
import QtQuick

QtObject {
    id: themeRoot

    readonly property Connections _systemConnections: Connections {
        target: SystemManager
        function onRiceSettingsChanged() {
            themeRoot.scaleFactor    = SystemManager.getSetting("theme.panel.size")
            themeRoot.compactMode    = SystemManager.getSetting("theme.panel.compact")
            themeRoot.shinyEdge      = SystemManager.getSetting("theme.panel.shiny_edge")
            themeRoot.floating       = SystemManager.getSetting("theme.panel.floating")
            themeRoot.roundedCorners = SystemManager.getSetting("theme.panel.rounded_corners")
        }
    }

    // --- Safe settings / matugen readers ---
    readonly property var _riceSettings: {
        try {
            return SystemManager.riceSettings || null
        } catch (e) {
            return null
        }
    }

    readonly property var _themeCfg: {
        try {
            return (_riceSettings && _riceSettings.theme) ? _riceSettings.theme : null
        } catch (e) {
            return null
        }
    }

    readonly property var _matugen: {
        try {
            return SystemManager.matugenColors || null
        } catch (e) {
            return null
        }
    }

    readonly property bool isDark: {
        try {
            return _themeCfg ? (_themeCfg.mode !== "light") : true
        } catch (e) {
            return true
        }
    }

    readonly property bool useMatugenBg: {
        try {
            return Boolean(_themeCfg && _themeCfg.bg_use_matugen === true)
        } catch (e) {
            return false
        }
    }

    readonly property string _accentKey: {
        try {
            return (_themeCfg && _themeCfg.accent_color) ? String(_themeCfg.accent_color) : "b"
        } catch (e) {
            return "b"
        }
    }

    // --- Color helpers ---
    function toSolid(colorValue) {
        var c = Qt.color(colorValue)
        return Qt.rgba(c.r, c.g, c.b, 1.0)
    }

    function toAlpha(colorValue, alpha) {
        var c = Qt.color(colorValue)
        return Qt.rgba(c.r, c.g, c.b, alpha)
    }

    function toText(colorValue, darkMode) {
        var c = Qt.color(colorValue)
        return darkMode ? Qt.rgba(c.r, c.g, c.b, 1.0) : Qt.darker(c, 1.45)
    }

    function getBase(key) {
        return objectBaseColors[key] || objectBaseColors.b
    }

    // --- Base object colors (for future modules/objects) ---
    readonly property var objectBaseColors: ({
        b: "#87edff",
        p: "#bb87ff",
        g: "#afff92",
        y: "#f4ff92",
        o: "#ffae78",
        r: "#ff4d4d"
    })

    readonly property color color_b_solid: toSolid(objectBaseColors.b)
    readonly property color color_p_solid: toSolid(objectBaseColors.p)
    readonly property color color_g_solid: toSolid(objectBaseColors.g)
    readonly property color color_y_solid: toSolid(objectBaseColors.y)
    readonly property color color_o_solid: toSolid(objectBaseColors.o)
    readonly property color color_r_solid: toSolid(objectBaseColors.r)

    readonly property color color_b: toAlpha(objectBaseColors.b, 0.85)
    readonly property color color_p: toAlpha(objectBaseColors.p, 0.85)
    readonly property color color_g: toAlpha(objectBaseColors.g, 0.85)
    readonly property color color_y: toAlpha(objectBaseColors.y, 0.85)
    readonly property color color_o: toAlpha(objectBaseColors.o, 0.85)
    readonly property color color_r: toAlpha(objectBaseColors.r, 0.85)

    // --- Dark & Light base surfaces ---
    readonly property color dark_1_solid: "#1a1a1a"
    readonly property color dark_2_solid: "#2b2b2b"
    readonly property color dark_3_solid: "#3c3c3c"
    readonly property color dark_4_solid: "#4d4d4d"

    readonly property color dark_1: toAlpha(dark_1_solid, 0.85)
    readonly property color dark_2: toAlpha(dark_2_solid, 0.85)
    readonly property color dark_3: toAlpha(dark_3_solid, 0.85)
    readonly property color dark_4: toAlpha(dark_4_solid, 0.85)

    readonly property color light_1_solid: "#f4f4f4"
    readonly property color light_2_solid: "#d3d3d3"
    readonly property color light_3_solid: "#b2b2b2"
    readonly property color light_4_solid: "#a1a1a1"

    readonly property color light_1: toAlpha(light_1_solid, 0.85)
    readonly property color light_2: toAlpha(light_2_solid, 0.85)
    readonly property color light_3: toAlpha(light_3_solid, 0.85)
    readonly property color light_4: toAlpha(light_4_solid, 0.85)

    // --- Text colors ---
    readonly property color text_color: isDark ? "#ffffff" : "#1a1a1a"
    readonly property color text_color_secondary: isDark ? "#aaaaaa" : "#555555"

    // --- Matugen colors ---
    readonly property color color_matugen: (_matugen && _matugen.accent)
        ? toSolid(_matugen.accent)
        : (isDark ? color_b_solid : Qt.darker(color_b_solid, 1.4))

    readonly property color color_matugen_accent2: (_matugen && _matugen.accent2)
        ? toSolid(_matugen.accent2)
        : color_matugen

    readonly property color color_matugen_accent3: (_matugen && _matugen.accent3)
        ? toSolid(_matugen.accent3)
        : color_matugen

    readonly property color color_matugen_surface: (_matugen && _matugen.surface)
        ? toSolid(_matugen.surface)
        : (isDark ? dark_1_solid : light_1_solid)

    readonly property color matugen_1: color_matugen_surface
    readonly property color matugen_2: isDark ? Qt.lighter(color_matugen_surface, 1.4) : Qt.darker(color_matugen_surface, 1.1)
    readonly property color matugen_3: isDark ? Qt.lighter(color_matugen_surface, 1.8) : Qt.darker(color_matugen_surface, 1.25)
    readonly property color matugen_4: isDark ? Qt.lighter(color_matugen_surface, 2.2) : Qt.darker(color_matugen_surface, 1.4)

    // --- Active surface palette ---
    readonly property color color_1_solid: useMatugenBg ? matugen_1 : (isDark ? dark_1_solid : light_1_solid)
    readonly property color color_2_solid: useMatugenBg ? matugen_2 : (isDark ? dark_2_solid : light_2_solid)
    readonly property color color_3_solid: useMatugenBg ? matugen_3 : (isDark ? dark_3_solid : light_3_solid)
    readonly property color color_4_solid: useMatugenBg ? matugen_4 : (isDark ? dark_4_solid : light_4_solid)

    readonly property color color_1: toAlpha(color_1_solid, 0.85)
    readonly property color color_2: toAlpha(color_2_solid, 0.85)
    readonly property color color_3: toAlpha(color_3_solid, 0.85)
    readonly property color color_4: toAlpha(color_4_solid, 0.85)

    // --- Accents ---
    readonly property var accentPalette: ({
        b:  { solid: color_b_solid,  dark: Qt.darker(color_b_solid, 1.4) },
        p:  { solid: color_p_solid,  dark: Qt.darker(color_p_solid, 1.4) },
        g:  { solid: color_g_solid,  dark: Qt.darker(color_g_solid, 1.4) },
        y:  { solid: color_y_solid,  dark: Qt.darker(color_y_solid, 1.4) },
        o:  { solid: color_o_solid,  dark: Qt.darker(color_o_solid, 1.4) },
        r:  { solid: color_r_solid,  dark: Qt.darker(color_r_solid, 1.4) },
        m:  { solid: color_matugen,         dark: color_matugen },
        m2: { solid: color_matugen_accent2, dark: color_matugen_accent2 },
        m3: { solid: color_matugen_accent3, dark: color_matugen_accent3 }
    })

    function accentText(key) {
        var entry = themeRoot.accentPalette[key]
        if (entry) return isDark ? entry.solid : entry.dark
        return isDark ? color_b_solid : Qt.darker(color_b_solid, 1.4)
    }

    readonly property color color_a_text: {
        if (_accentKey === "bw") return text_color
        return themeRoot.accentText(_accentKey)
    }

    readonly property color accent_text: {
        if (_accentKey === "bw") return text_color
        if (_accentKey === "m" || _accentKey === "m2") return color_matugen_accent2
        return themeRoot.accentText(_accentKey)
    }

    readonly property color accent_object: {
        if (_accentKey === "bw") return text_color
        if (_accentKey === "m" || _accentKey === "m2" || _accentKey === "m3") return color_matugen_accent3
        return themeRoot.accentText(_accentKey)
    }

    // --- Layout / Typography ---
    property real scaleFactor: {
        try {
            return SystemManager.getSetting("theme.panel.size")
        } catch (e) {
            return 1.0
        }
    }

    property bool compactMode: {
        try {
            return SystemManager.getSetting("theme.panel.compact")
        } catch (e) {
            return false
        }
    }

    property bool shinyEdge: {
        try {
            return SystemManager.getSetting("theme.panel.shiny_edge")
        } catch (e) {
            return false
        }
    }
    
    property bool floating: {
        try {
            return SystemManager.getSetting("theme.panel.floating")
        } catch (e) {
            return false
        }
    }

    property bool roundedCorners: {
        try {
            return SystemManager.getSetting("theme.panel.rounded_corners")
        } catch (e) {
            return false
        }
    }

    readonly property int radius: 12
    readonly property int height: 35
    readonly property string fontName: "Inter"
    readonly property string iconFont: "Font Awesome 7 Free"
}