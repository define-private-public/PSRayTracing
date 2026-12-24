import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable Switch with subtle dimensionality matching ModernButton.
 */
Switch {
    id: control

    // Match ModernButton's subtle depth (Basic style's default switch is flat)
    indicator: Rectangle {
        implicitWidth: 48
        implicitHeight: 26
        x: control.leftPadding
        y: parent.height / 2 - height / 2
        radius: height / 2
        color: control.checked ? UITheme.accent_color : UITheme.divider_color
        border.color: Qt.darker(color, 1.15)

        // Light-toned knob stays legible on both light and dark themes
        Rectangle {
            x: 2 + control.visualPosition * (parent.width - width - 4)
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            radius: 11
            border.color: Qt.rgba(0, 0, 0, 0.15)

            // Subtle top-lit shading for tactile depth
            gradient: Gradient {
                GradientStop { position: 0.0; color: control.down ? '#E8E8E8' : '#FFFFFF' }
                GradientStop { position: 1.0; color: control.down ? '#D4D4D4' : '#E2E2E2' }
            }

            // Soft drop shadow to lift the knob off the track
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.bottomMargin: -1
                z: -1
                radius: parent.radius
                color: '#000000'
                opacity: 0.2
            }

            // Animate taps smoothly without adding lag to touch drags
            Behavior on x {
                enabled: !control.down
                NumberAnimation { duration: 120; easing.type: Easing.InOutQuad }
            }
        }
    }
}
