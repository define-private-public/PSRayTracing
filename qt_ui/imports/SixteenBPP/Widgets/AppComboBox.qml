import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable app-styled ComboBox.
 */
ComboBox {
    id: control

    delegate: ItemDelegate {
        width: control.width
        contentItem: Text {
            text: modelData
            color: UITheme.main_text_color
            font: control.font
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            color: highlighted ? UITheme.divider_color : "transparent"
        }
        highlighted: control.highlightedIndex === index
    }

    contentItem: Text {
        leftPadding: 12
        rightPadding: control.indicator.width + control.spacing
        text: control.displayText
        font: control.font
        color: UITheme.main_text_color
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        implicitWidth: 120
        implicitHeight: UITheme.control_height
        color: UITheme.main_background_color
        border.color: UITheme.divider_color
        border.width: UITheme.border_width
        radius: UITheme.corner_radius_large
    }

    popup: Popup {
        y: control.height + UITheme.border_width
        width: control.width
        implicitHeight: Math.min(contentItem.implicitHeight, UITheme.combo_box_popup_max_height)
        padding: UITheme.border_width

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex

            ScrollIndicator.vertical: ScrollIndicator { }
        }

        background: Rectangle {
            color: UITheme.secondary_background_color
            border.color: UITheme.divider_color
            border.width: UITheme.border_width
            radius: UITheme.corner_radius_large
        }
    }
}
