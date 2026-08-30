import Jozet.System 1.0
pragma Singleton
import QtQuick

QtObject {
    id: themeRoot

    readonly property bool isDark: {
        try {
            return SystemManager.riceSettings.theme.mode !== "light"
        } catch(e) {
            return true
        }
    }

    // --- Dark palette ---
    readonly property color dark_1: '#d81a1a1a'
    readonly property color dark_1_solid: '#1a1a1a'
    readonly property color dark_2: '#d82b2b2b'
    readonly property color dark_2_solid: '#2b2b2b'
    readonly property color dark_3: '#d83c3c3c'
    readonly property color dark_3_solid: '#3c3c3c'
    readonly property color dark_4: '#d84d4d4d'
    readonly property color dark_4_solid: '#4d4d4d'

    // --- Light palette ---
    readonly property color light_1: '#d8f4f4f4'
    readonly property color light_1_solid: '#f4f4f4'
    readonly property color light_2: '#d8d3d3d3'
    readonly property color light_2_solid: '#d3d3d3'
    readonly property color light_3: '#d8b2b2b2'
    readonly property color light_3_solid: '#b2b2b2'
    readonly property color light_4: '#d8a1a1a1'
    readonly property color light_4_solid: '#a1a1a1'

    // --- Accent colors (same for both themes) ---
    readonly property color color_b: '#d887edff'
    readonly property color color_b_solid: '#87edff'
    readonly property color color_b_accent: '#4ac6ff'
    readonly property color color_b_dark: '#d85787ff'

    readonly property color color_p: '#d8c987ff'
    readonly property color color_p_solid: '#bb87ff'
    readonly property color color_p_accent: '#bd4aff'
    readonly property color color_p_dark: '#ee00ff'

    readonly property color color_g: '#d8a7ff87'
    readonly property color color_g_solid: '#afff92'
    readonly property color color_g_accent: '#46ff40'
    readonly property color color_g_dark: '#06ab00'

    readonly property color color_y: '#d8ffe987'
    readonly property color color_y_solid: '#f4ff92'
    readonly property color color_y_accent: '#f0ff65'
    readonly property color color_y_dark: '#ffbb00'

    readonly property color color_o: '#d8ffae78'
    readonly property color color_o_solid: '#ffae78'
    readonly property color color_o_accent: '#ff8045'
    readonly property color color_o_dark: '#ff4d00'

    readonly property color color_r: '#d8ff4d4d'
    readonly property color color_r_solid: '#ff4d4d'
    readonly property color color_r_accent: '#ff2d2d'
    readonly property color color_r_dark: '#ff0000'

    // --- Text color ---
    readonly property color text_color: isDark ? '#fff' : '#1a1a1a'
    readonly property color text_color_secondary: isDark ? '#aaa' : '#555'

    readonly property color color_y_text: isDark ? color_y_solid : color_y_dark
    readonly property color color_b_text: isDark ? color_b_solid : color_b_dark
    readonly property color color_g_text: isDark ? color_g_solid : color_g_dark
    readonly property color color_o_text: isDark ? color_o_solid : color_o_dark
    readonly property color color_r_text: isDark ? color_r_solid : color_r_dark
    readonly property color color_p_text: isDark ? color_p_solid : color_p_dark
    
    // --- Matugen Colors ---
    readonly property color color_matugen: SystemManager.matugenColors.accent || (isDark ? color_b_solid : color_b_dark)
    readonly property color color_matugen_accent2: SystemManager.matugenColors.accent2 || color_matugen
    readonly property color color_matugen_accent3: SystemManager.matugenColors.accent3 || color_matugen
    readonly property color color_matugen_surface: SystemManager.matugenColors.surface || (isDark ? dark_1_solid : light_1_solid)

    readonly property color matugen_1: color_matugen_surface
    readonly property color matugen_2: isDark ? Qt.lighter(color_matugen_surface, 1.4) : Qt.darker(color_matugen_surface, 1.1)
    readonly property color matugen_3: isDark ? Qt.lighter(color_matugen_surface, 1.8) : Qt.darker(color_matugen_surface, 1.25)
    readonly property color matugen_4: isDark ? Qt.lighter(color_matugen_surface, 2.2) : Qt.darker(color_matugen_surface, 1.4)

    readonly property bool useMatugenBg: {
        try { return SystemManager.riceSettings.theme.bg_use_matugen === true }
        catch(e) { return false }
    }

    readonly property color color_1: useMatugenBg ? matugen_1 : (isDark ? dark_1 : light_1)
    readonly property color color_2: useMatugenBg ? matugen_2 : (isDark ? dark_2 : light_2)
    readonly property color color_3: useMatugenBg ? matugen_3 : (isDark ? dark_3 : light_3)
    readonly property color color_4: useMatugenBg ? matugen_4 : (isDark ? dark_4 : light_4)

    readonly property color color_1_solid: useMatugenBg ? matugen_1 : (isDark ? dark_1_solid : light_1_solid)
    readonly property color color_2_solid: useMatugenBg ? matugen_2 : (isDark ? dark_2_solid : light_2_solid)
    readonly property color color_3_solid: useMatugenBg ? matugen_3 : (isDark ? dark_3_solid : light_3_solid)
    readonly property color color_4_solid: useMatugenBg ? matugen_4 : (isDark ? dark_4_solid : light_4_solid)

    readonly property var accentPalette: ({
        b:  { solid: color_b_solid,  accent: color_b_accent,  dark: color_b_dark },
        p:  { solid: color_p_solid,  accent: color_p_accent,  dark: color_p_dark },
        g:  { solid: color_g_solid,  accent: color_g_accent,  dark: color_g_dark },
        y:  { solid: color_y_solid,  accent: color_y_accent,  dark: color_y_dark },
        o:  { solid: color_o_solid,  accent: color_o_accent,  dark: color_o_dark },
        r:  { solid: color_r_solid,  accent: color_r_accent,  dark: color_r_dark },
        m:  { solid: color_matugen,         accent: color_matugen,         dark: color_matugen },
        m2: { solid: color_matugen_accent2, accent: color_matugen_accent2, dark: color_matugen_accent2 },
        m3: { solid: color_matugen_accent3, accent: color_matugen_accent3, dark: color_matugen_accent3 }
    })

    function accentText(key) {
        var entry = themeRoot.accentPalette[key]
        if (entry) return isDark ? entry.solid : entry.dark
        return isDark ? color_b_solid : color_b_dark
    }

    readonly property color color_a_text: {
        var key = SystemManager.riceSettings.theme.accent_color
        if (key === "bw") return text_color
        return themeRoot.accentText(key)
    }

    // --- Semantic accent levels (test) ---
    // accent_text: accent2 when available (matugen), else current accent
    readonly property color accent_text: {
        var key = SystemManager.riceSettings.theme.accent_color
        if (key === "bw") return text_color
        if (key === "m" || key === "m2") return color_matugen_accent2
        return themeRoot.accentText(key)
    }

    // accent_object: accent3 when available (matugen), else current accent
    readonly property color accent_object: {
        var key = SystemManager.riceSettings.theme.accent_color
        if (key === "bw") return text_color
        if (key === "m" || key === "m2" || key === "m3") return color_matugen_accent3
        return themeRoot.accentText(key)
    }

    // --- Layout / Typography ---
    readonly property int radius: 12
    readonly property int height: 35
    readonly property string fontName: "Inter"
    readonly property string iconFont: "Font Awesome 7 Free"
}
