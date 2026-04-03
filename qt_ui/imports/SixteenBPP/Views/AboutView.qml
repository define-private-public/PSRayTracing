import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import SixteenBPP 1.0
import SixteenBPP.Widgets 1.0


// The "About Page" for the app.  We explain whaqt this is for and
// give some thanks to those who helped us along the way
Item {
  id: root

  signal close_button_clicked();

  QtObject {
    id: __p

    readonly property bool width_is_small: UITheme.is_width_small(root.width)
    readonly property real padding_amount: (width_is_small ? 7.5 : 25)

    // The width of the large whitespace that's to the right/left of the scroller
    readonly property real left_right_scroller_padding: (((root.width - scroller.width) / 2) - (2 * padding_amount))

    // Used to check if there isn't enough room for the close button to in that whitespace off to the right/left
    readonly property bool place_close_button_bellow_scroller: (left_right_scroller_padding < close_button.width);
  }

  Component.onCompleted: {
    // Foward signals
    close_button.clicked.connect(root.close_button_clicked);

//    // Debugging info
//    console.log('w: ' + Screen.width);
//    console.log('h: ' + Screen.height);
//    console.log('dpr: ' + Screen.devicePixelRatio);
  }

  // Title of the form
  Text {
    id: title

    anchors.margins: UITheme.screen_padding
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top

    text: Messages.about_ps_raytracing
    font.pointSize: UITheme.title_font_size_pt
    color: UITheme.main_text_color
  }

  ScrollView {
    id: scroller

    anchors.margins: UITheme.screen_padding
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: title.bottom
    anchors.bottom: (__p.place_close_button_bellow_scroller ? close_button.top : parent.bottom)

    clip: true
    ScrollBar.horizontal.interactive: true
    ScrollBar.vertical.interactive: true

    Flickable {
      width: parent.width
      height: parent.height

      contentWidth: parent.width
      contentHeight: layout.height

      ColumnLayout {
        id: layout

        width: Math.min(UITheme.min_width_threshold, root.width) - (2 * UITheme.screen_padding);
        anchors.horizontalCenter: parent.horizontalCenter

        // Main body of the about page
        Text {
          Layout.fillWidth: true

          text: Messages.about_contents
          wrapMode: Text.WordWrap
          font.pointSize: UITheme.about_font_size_pt
          color: UITheme.main_text_color

          // Opens the hyperlinks when pressed
          onLinkActivated: (link) => Qt.openUrlExternally(link)
        }

        // App Icon
        Image {
          Layout.alignment: Qt.AlignHCenter

          source: 'qrc:/app_icon_compressed'
          sourceSize.width:  ((2 / 3) * layout.width)
          mipmap: true    // Smoother scaling
          fillMode: Image.PreserveAspectFit
        }

        // Info about the app
        Text {
          Layout.fillWidth: true

          text: Messages.info_contents
          wrapMode: Text.WordWrap
          font.pointSize: UITheme.about_font_size_pt
          color: UITheme.main_text_color
        }
      }
    }
  }


  // Pressing this button should go back to the Render View
  // Note that this adjusts its location (via anchors) if the screen width is too small
  Button {
    id: close_button

    text: Messages.close

    anchors.margins: UITheme.screen_padding
    anchors.rightMargin: (__p.place_close_button_bellow_scroller ? 0 : UITheme.screen_padding)
    anchors.right: (__p.place_close_button_bellow_scroller ? scroller.right : parent.right);
    anchors.bottom: parent.bottom

    contentItem: Text {
      text: close_button.text
      font: close_button.font
      color: UITheme.main_text_color
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
      implicitWidth: 100
      implicitHeight: 40
      color: close_button.down ? UITheme.divider_color :
             (close_button.hovered ? UITheme.secondary_background_color : UITheme.main_background_color)
      border.color: UITheme.divider_color
      border.width: 1
      radius: 12

      // Elevation effect
      Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: -1
        z: -1
        color: UITheme.divider_color
        opacity: 0.3
        radius: 12
        visible: !close_button.down
      }
    }
  }
}
