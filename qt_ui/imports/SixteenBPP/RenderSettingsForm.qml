import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import SixteenBPP 1.0
import SixteenBPP.Widgets 1.0


// This is a form were the user can adjust the settings for a render
Item {
  id: root

  // Property thats used for sizing/margins/layout
  QtObject {
    id: __p

    readonly property int padding_amount: 15
    readonly property int padding_amount_2x: 2 * __p.padding_amount

    readonly property int true_screen_width: g_renderer.screen_resolution.width
    readonly property int true_screen_height: g_renderer.screen_resolution.height

    /**
     * Figure out what the render size should be from the two files.
     */
    function set_render_size_property() {
      root._render_size.width = width_field.value_as_int();
      root._render_size.height = height_field.value_as_int();
    }

    /** Will load and set the render settings from the pesistant settings store */
    function load_render_settings_from_settings_store()
    {
      // Set the editor fields with the data from the settings store
      width_field.text = g_settings.render_size.width;
      height_field.text = g_settings.render_size.height;
      samples_per_pixel_field.text = g_settings.samples_per_pixel;
      max_depth_field.text = g_settings.max_depth;
      num_threads_field.text = g_settings.num_threads;
      seed_str_field.text = g_settings.seed_str;
      deep_copy_per_thread_field.checked = g_settings.deep_copy_per_thread;
    }
  }

  Component.onCompleted: {
    __p.load_render_settings_from_settings_store();
  }

  // These are the rendering settings's values
  property size _render_size:            '960x540'
  property int _samples_per_pixel:       samples_per_pixel_field.value_as_int()
  property int _max_depth:               max_depth_field.value_as_int()
  property int _num_threads:             num_threads_field.value_as_int()
  property string _seed_str:             seed_str_field.text
  property bool _deep_copy_per_thread:   deep_copy_per_thread_field.checked

  signal ok_button_clicked()
  signal about_button_clicked()

  // Header background for a more modern look
  Rectangle {
    id: header
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: 64
    color: UITheme.secondary_background_color

    // Title of the form
    Text {
      id: title
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      anchors.leftMargin: __p.padding_amount_2x

      text: Messages.render_settings
      font.pointSize: UITheme.title_font_size_pt
      color: UITheme.main_text_color
      font.bold: true
    }

    // Subtle divider at the bottom of the header
    Rectangle {
      anchors.bottom: parent.bottom
      width: parent.width
      height: 1
      color: UITheme.divider_color
    }
  }

  ScrollView {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: header.bottom
    anchors.bottom: ok_button.top
    anchors.bottomMargin: __p.padding_amount

    clip: true
    ScrollBar.horizontal.interactive: true
    ScrollBar.vertical.interactive: true

    Flickable {
      contentWidth: parent.width
      contentHeight: fields_layout.height
      boundsBehavior: Flickable.StopAtBounds

      // The actual area where the actual form is
      GridLayout {
        id: fields_layout

        width: parent.width - (2 * __p.padding_amount_2x)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: __p.padding_amount_2x

        // For a side drawer, we almost always want 1 column for better readability
        columns: 1
        rowSpacing: __p.padding_amount
        columnSpacing: __p.padding_amount

        Label {
          text: Messages.render_size
          color: UITheme.secondary_text_color
          font.pixelSize: 12
          font.bold: true
        }

        ColumnLayout {
          Layout.fillWidth: true
          spacing: 8

          // These are the two integer fields to specify resolution
          RowLayout {
            id: render_size_edit
            Layout.fillWidth: true
            spacing: 10

            IntegerOnlyTextField {
              id: width_field
              Layout.fillWidth: true
              text: '960'
              placeholderText: Messages.width_min_value
              lower_bound: 1
              upper_bound: 1000000
              onTextChanged: __p.set_render_size_property();
              Keys.onReturnPressed: Qt.inputMethod.hide();
            }

            Text {
              id: x_text
              text: '×'
              color: UITheme.main_text_color
              font.bold: true
            }

            IntegerOnlyTextField {
              id: height_field
              Layout.fillWidth: true
              text: '540'
              placeholderText: Messages.height_min_value
              lower_bound: 1
              upper_bound: 1000000
              onTextChanged: __p.set_render_size_property();
              Keys.onReturnPressed: Qt.inputMethod.hide();
            }
          }

          // This button will set it to the detected screen resolution
          Button {
            id: use_device_resolution_button
            Layout.fillWidth: true

            readonly property string __device_resolution_str: '%1x%2'.arg(__p.true_screen_width).arg(__p.true_screen_height);
            text: Messages.use_device_resolution_fmt.arg(__device_resolution_str)

            contentItem: Text {
              text: use_device_resolution_button.text
              font: use_device_resolution_button.font
              color: UITheme.main_text_color
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
              elide: Text.ElideRight
            }

            background: Rectangle {
              implicitHeight: 48
              color: use_device_resolution_button.down ? UITheme.divider_color :
                     (use_device_resolution_button.hovered ? UITheme.secondary_background_color : UITheme.main_background_color)
              border.color: UITheme.divider_color
              border.width: 1
              radius: 12

              // Subtle shadow-like effect for dimensionality
              Rectangle {
                anchors.fill: parent
                anchors.bottomMargin: -1
                z: -1
                color: UITheme.divider_color
                opacity: 0.3
                radius: 12
                visible: !use_device_resolution_button.down
              }
            }

            onClicked: {
              width_field.text = __p.true_screen_width;
              height_field.text = __p.true_screen_height;
            }
          }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: UITheme.divider_color; Layout.topMargin: 5; Layout.bottomMargin: 5 }

        Label { text: Messages.samples_per_pixel; color: UITheme.secondary_text_color; font.pixelSize: 12; font.bold: true }
        IntegerOnlyTextField {
          id: samples_per_pixel_field
          Layout.fillWidth: true
          text: '10'
          placeholderText: Messages.min_value_of_one
          lower_bound: 1
          upper_bound: 1000000
          Keys.onReturnPressed: Qt.inputMethod.hide();
        }

        Label { text: Messages.max_ray_depth; color: UITheme.secondary_text_color; font.pixelSize: 12; font.bold: true }
        IntegerOnlyTextField {
          id: max_depth_field
          Layout.fillWidth: true
          text: '50'
          placeholderText: Messages.min_value_of_one
          lower_bound: 1
          upper_bound: 10000
          Keys.onReturnPressed: Qt.inputMethod.hide();
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: UITheme.divider_color; Layout.topMargin: 5; Layout.bottomMargin: 5 }

        Label { text: Messages.number_of_threads; color: UITheme.secondary_text_color; font.pixelSize: 12; font.bold: true }
        ColumnLayout {
          Layout.fillWidth: true
          spacing: 8

          IntegerOnlyTextField {
            id: num_threads_field
            Layout.fillWidth: true
            text: '1'
            placeholderText: Messages.min_value_of_one
            lower_bound: 1
            upper_bound: (2 * g_renderer.num_concurrent_threads_supported())
            Keys.onReturnPressed: Qt.inputMethod.hide();
          }

          Button {
            id: use_recommended_threads_button
            Layout.fillWidth: true
            text: Messages.use_recommended_value_fmt.arg(g_renderer.num_concurrent_threads_supported())

            contentItem: Text {
              text: use_recommended_threads_button.text
              font: use_recommended_threads_button.font
              color: UITheme.main_text_color
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
              elide: Text.ElideRight
            }

            background: Rectangle {
              implicitHeight: 48
              color: use_recommended_threads_button.down ? UITheme.divider_color :
                     (use_recommended_threads_button.hovered ? UITheme.secondary_background_color : UITheme.main_background_color)
              border.color: UITheme.divider_color
              border.width: 1
              radius: 12
            }

            onClicked: { num_threads_field.text = g_renderer.num_concurrent_threads_supported(); }
          }
        }

        Label { text: Messages.random_seed; color: UITheme.secondary_text_color; font.pixelSize: 12; font.bold: true }
        TextField {
          id: seed_str_field
          Layout.fillWidth: true
          text: 'ASDF'
          Keys.onReturnPressed: Qt.inputMethod.hide();
        }

        RowLayout {
          Layout.fillWidth: true
          Label { text: Messages.deep_copy_per_thread; color: UITheme.main_text_color; Layout.fillWidth: true }
          Switch {
            id: deep_copy_per_thread_field
            checked: true
          }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: UITheme.divider_color; Layout.topMargin: 5; Layout.bottomMargin: 5 }

        Button {
          id: reset_to_default_button
          Layout.fillWidth: true
          text: Messages.reset_to_default

          contentItem: Text {
            text: reset_to_default_button.text
            font: reset_to_default_button.font
            color: UITheme.main_text_color
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          background: Rectangle {
            implicitHeight: 40
            color: reset_to_default_button.down ? UITheme.divider_color :
                   (reset_to_default_button.hovered ? UITheme.secondary_background_color : "transparent")
            border.color: UITheme.divider_color
            border.width: 1
            radius: 8
          }

          onClicked: {
            g_settings.reset_render_settings_to_default();
            __p.load_render_settings_from_settings_store();
          }
        }

        Item { Layout.fillWidth: true; height: 20 } // Spacer

        Button {
          id: about_button
          Layout.fillWidth: true
          text: Messages.about_ps_raytracing

          contentItem: Text {
            text: about_button.text
            color: UITheme.main_text_color
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.bold: true
          }

          background: Rectangle {
            implicitHeight: 48
            color: about_button.down ? UITheme.divider_color :
                   (about_button.hovered ? UITheme.secondary_background_color : UITheme.main_background_color)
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
              visible: !about_button.down
            }
          }

          onClicked: {
            root.about_button_clicked();
          }
        }

        Item { Layout.fillWidth: true; height: 40 } // Bottom padding for scrolling
      }
    }
  }

  // This button is used to confirm the input and dismiss the popup
  Button {
    id: ok_button

    readonly property bool is_input_valid: width_field.acceptableInput &&
                                           height_field.acceptableInput &&
                                           samples_per_pixel_field.acceptableInput &&
                                           max_depth_field.acceptableInput &&
                                           num_threads_field.acceptableInput &&
                                           seed_str_field.acceptableInput

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: __p.padding_amount_2x

    height: 54
    text: (ok_button.is_input_valid ? Messages.ok : Messages.valid_input_please)

    contentItem: Text {
      text: ok_button.text
      color: UITheme.main_text_color
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      font.bold: true
      font.pointSize: 14
    }

    background: Rectangle {
      color: !ok_button.enabled ? UITheme.divider_color :
             (ok_button.down ? UITheme.divider_color :
             (ok_button.hovered ? UITheme.secondary_background_color : UITheme.main_background_color))
      border.color: UITheme.divider_color
      border.width: 1
      radius: 16

      // Stronger elevation for the primary action button
      Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: -2
        z: -1
        color: UITheme.divider_color
        opacity: ok_button.enabled ? 0.4 : 0.0
        radius: 16
        visible: !ok_button.down
      }
    }

    enabled: ok_button.is_input_valid

    onClicked: {
      g_settings.render_size = root._render_size;
      g_settings.samples_per_pixel = root._samples_per_pixel;
      g_settings.max_depth = root._max_depth;
      g_settings.num_threads = root._num_threads;
      g_settings.seed_str = root._seed_str;
      g_settings.deep_copy_per_thread = root._deep_copy_per_thread;

      root.ok_button_clicked();
    }
  }
}
