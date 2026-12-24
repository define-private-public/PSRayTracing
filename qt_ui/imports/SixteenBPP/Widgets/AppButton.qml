import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable app-styled button with rounded corners and subtle dimensionality.
 */
Button {
    id: control

    property int cornerRadius: 6
    property bool showElevation: true
    property bool bold: false

    // Set font and colors using standard properties to avoid overriding contentItem
    font.bold: control.bold
    palette.buttonText: UITheme.main_text_color
    icon.color: UITheme.main_text_color

    background: Rectangle {
        id: bg
        implicitWidth: 100
        implicitHeight: 40
        readonly property color baseColor: !control.enabled ? UITheme.divider_color :
                                           (control.down ? UITheme.divider_color :
                                           (control.hovered ? UITheme.secondary_background_color : UITheme.main_background_color))
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: !control.enabled ? bg.baseColor :
                       (control.down ? Qt.darker(bg.baseColor, 1.06) :
                       (UITheme.is_dark_mode ? Qt.tint(bg.baseColor, '#10FFFFFF') : bg.baseColor))
            }
            GradientStop {
                position: 1.0
                color: !control.enabled ? bg.baseColor :
                       (control.down ? bg.baseColor :
                       (UITheme.is_dark_mode ? bg.baseColor : Qt.darker(bg.baseColor, 1.06)))
            }
        }
        border.color: UITheme.divider_color
        border.width: 1
        radius: control.cornerRadius

        // Dimensional elevation effect
        Rectangle {
            anchors.fill: parent
            anchors.bottomMargin: -1
            z: -1
            color: UITheme.divider_color
            opacity: control.enabled ? 0.3 : 0.0
            radius: control.cornerRadius
            visible: control.showElevation && !control.down
        }
    }
}
