import QtQuick
import QtQuick.Controls
import SixteenBPP 1.0

/**
 * A reusable ComboBox with a modern rounded aesthetic.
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
        implicitHeight: 40
        color: UITheme.main_background_color
        border.color: UITheme.divider_color
        border.width: 1
        radius: 12
    }

    popup: Popup {
        y: control.height + 1
        width: control.width
        implicitHeight: contentItem.implicitHeight > 250 ? 250 : contentItem.implicitHeight
        padding: 1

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
            radius: 12
        }
    }
}
