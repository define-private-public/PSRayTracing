import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable app-styled button with rounded corners and subtle dimensionality.
 */
Button {
    id: control

    property int cornerRadius: UITheme.corner_radius_default
    property bool showElevation: true
    property bool bold: false

    // Set font and colors using standard properties to avoid overriding contentItem
    font.bold: control.bold
    palette.buttonText: UITheme.main_text_color
    icon.color: UITheme.main_text_color

    background: Rectangle {
        id: bg
        implicitWidth: UITheme.button_min_width
        implicitHeight: UITheme.control_height
        readonly property color baseColor: !control.enabled ? UITheme.divider_color :
                                           (control.down ? UITheme.divider_color :
                                           (control.hovered ? UITheme.secondary_background_color : UITheme.main_background_color))
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: !control.enabled ? bg.baseColor :
                       (control.down ? Qt.darker(bg.baseColor, UITheme.button_gradient_shade_factor) :
                       (UITheme.is_dark_mode ? Qt.tint(bg.baseColor, UITheme.button_dark_highlight_tint) : bg.baseColor))
            }
            GradientStop {
                position: 1.0
                color: !control.enabled ? bg.baseColor :
                       (control.down ? bg.baseColor :
                       (UITheme.is_dark_mode ? bg.baseColor : Qt.darker(bg.baseColor, UITheme.button_gradient_shade_factor)))
            }
        }
        border.color: UITheme.divider_color
        border.width: UITheme.border_width
        radius: control.cornerRadius

        // Dimensional elevation effect
        Rectangle {
            anchors.fill: parent
            anchors.bottomMargin: -UITheme.shadow_offset
            z: -1
            color: UITheme.divider_color
            opacity: control.enabled ? UITheme.button_elevation_opacity : 0.0
            radius: control.cornerRadius
            visible: control.showElevation && !control.down
        }
    }
}
