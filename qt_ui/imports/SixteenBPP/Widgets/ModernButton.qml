import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable button with a modern rounded aesthetic and dimensional effects.
 */
Button {
    id: control

    property int cornerRadius: 12
    property bool showElevation: true
    property bool bold: false

    // Set font and colors using standard properties to avoid overriding contentItem
    font.bold: control.bold
    palette.buttonText: UITheme.main_text_color
    icon.color: UITheme.main_text_color

    background: Rectangle {
        implicitWidth: 100
        implicitHeight: 40
        color: !control.enabled ? UITheme.divider_color :
               (control.down ? UITheme.divider_color :
               (control.hovered ? UITheme.secondary_background_color : UITheme.main_background_color))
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
