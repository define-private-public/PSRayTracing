import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable Switch with subtle dimensionality matching AppButton.
 */
Switch {
    id: control

    // Match AppButton's subtle depth (Basic style's default switch is flat)
    indicator: Rectangle {
        implicitWidth: UITheme.switch_width
        implicitHeight: UITheme.switch_height
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: height / 2
        color: control.checked ? UITheme.accent_color : UITheme.divider_color
        border.color: Qt.darker(color, UITheme.switch_track_border_shade_factor)
        border.width: UITheme.border_width

        // Light-toned knob stays legible on both light and dark themes
        Rectangle {
            readonly property int knobSize: parent.height - (2 * UITheme.switch_knob_inset)
            x: UITheme.switch_knob_inset + control.visualPosition * (parent.width - width - (2 * UITheme.switch_knob_inset))
            anchors.verticalCenter: parent.verticalCenter
            width: knobSize
            height: knobSize
            radius: height / 2
            border.color: UITheme.switch_knob_border_color
            border.width: UITheme.border_width

            // Subtle top-lit shading for tactile depth
            gradient: Gradient {
                GradientStop { position: 0.0; color: control.down ? UITheme.switch_knob_pressed_top_color : UITheme.switch_knob_top_color }
                GradientStop { position: 1.0; color: control.down ? UITheme.switch_knob_pressed_bottom_color : UITheme.switch_knob_bottom_color }
            }

            // Soft drop shadow to lift the knob off the track
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: UITheme.shadow_offset
                anchors.bottomMargin: -UITheme.shadow_offset
                z: -1
                radius: parent.radius
                color: UITheme.black_color
                opacity: UITheme.switch_knob_shadow_opacity
            }

            // Animate taps smoothly without adding lag to touch drags
            Behavior on x {
                enabled: !control.down
                NumberAnimation { duration: UITheme.switch_toggle_anim_ms; easing.type: Easing.InOutQuad }
            }
        }
    }
}
