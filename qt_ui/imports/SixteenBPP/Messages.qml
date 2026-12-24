pragma Singleton

import QtQuick


// User facing strings
QtObject {
  readonly property string _render_library_version:   'r9.8'
  readonly property string _qt_ui_version:            '1.4'

  // Render View
  readonly property string app_window_title:        qsTr('PSRayTracing (GUI Edition)')
  readonly property string scene_label:             qsTr('Scene:')
  readonly property string stop:                    qsTr('Stop')
  readonly property string render:                  qsTr('Render')
  readonly property string total_render_time_fmt:   qsTr('Total Render Time: %1')

  // Used in the Render Settings Form
  readonly property string render_settings:             qsTr('Render Settings')
  readonly property string render_size:                 qsTr('Render Size')
  readonly property string width_min_value:             qsTr('W (min. 1)')
  readonly property string height_min_value:            qsTr('H (min. 1)')
  readonly property string use_device_resolution_fmt:   qsTr('Use Device Resolution:\n%1')
  readonly property string samples_per_pixel:           qsTr('Samples Per Pixel')
  readonly property string min_value_of_one:            qsTr('(minimum value of 1)')
  readonly property string max_ray_depth:               qsTr('Max Ray Depth')
  readonly property string number_of_threads:           qsTr('Number of Threads')
  readonly property string use_recommended_value_fmt:   qsTr('Use Recommended\nValue: %1')
  readonly property string random_seed:                 qsTr('Random Seed')
  readonly property string deep_copy_per_thread:        qsTr('Deep Copy per Thread')
  readonly property string undo_changes:                qsTr('Undo Changes')
  readonly property string reset_to_default:            qsTr('Reset To Default')
  readonly property string ok:                          qsTr('OK')
  readonly property string save_settings:               qsTr('Save Settings && Close')
  readonly property string valid_input_please:          qsTr('Please give valid input for each field above.')
  readonly property string about_ps_raytracing:         qsTr('About PSRayTracing')

  // Render Display
  readonly property string instructions:            qsTr('Press "Render" to start rendering.\nAdjust settings with the button on the lower left.')
  readonly property string render_in_progress_fmt:  qsTr('Rendering...\n%1\n%2\%')
  readonly property string stopping_active_render:  qsTr('Stopping Active Render...')

  // PanZoom Control
  readonly property string zoom_to_fit:  qsTr('Zoom to Fit')
  readonly property string zoom_to_100:  qsTr('Zoom to 100%')
  readonly property string exit_zoom:    qsTr('Exit Zoom')

  // About View
  readonly property string close:           qsTr('Close')
  readonly property string about_contents:  qsTr(
'<p>\
  PSRayTracing is an implementation of <a href="https://twitter.com/Peter_shirley">Peter Shirley\'s</a> <a href="https://raytracing.github.io/">Ray Tracing in one\
  Weekend book series.</a>  While keeping the same architectural structure of the rendering logic, it has alterations and improvements to its project layout,\
  algorithms, and portability; all while being done in vanilla C++ 17.  On average, it can render in 1/4 of the time as the reference code from the book.  It was\
  an exercise too in how the ordering of code can affect the compiled output assembly and the performance of a program.  The CMake build system also features the\
  ability to toggle on (and off) the changes from the book\'s code, as to see the performance impact.\
</p>\
<br>\
<p>\
  This app itself is a GUI frontend for the ray tracer.  Written in C++ &amp; Qt 6, it also acts as a way to (easily) test the performance of the ray tracer on\
  platforms such as Android and iOS.  The scenes from books 1, 2, &amp; 3 are available in this app (plus some bonus ones too).\
</p>\
<br>\
<p>\
  The project is open source with it\'s code freely available here:<br>\
  <a href="https://github.com/define-private-public/PSRayTracing">https://github.com/define-private-public/PSRayTracing</a>\
</p>\
<br>\
<p>\
  Read More:\
  <ul>\
    <li><a href="https://16bpp.net/blog/post/psraytracing-a-revisit-of-the-peter-shirley-minibooks-4-years-later/">PSRayTracing, A revisit of the Peter Shirley Minibooks 4 years later</a></li>\
    <li><a href="https://16bpp.net/blog/post/automated-testing-of-a-ray-tracer/">Automated Testing of a Ray Tracer</a></li>\
    <li><a href="https://16bpp.net/blog/post/making-a-cross-platform-mobile-desktop-app-with-qt-62/">Making A Cross Platform Mobile & Desktop App with Qt 6.2</a></li>\
    <li><a href="https://16bpp.net/blog/post/localizing-a-qt-app-or-anything-else-for-that-matter/">Localizing the GUI app into Japanese and German</a></li>\
    <li><a href="https://16bpp.net/blog/post/the-performance-impact-of-cpp-final-keyword/">The performance impact of the final keyword</a></li>\
    <li><a href="https://16bpp.net/blog/post/noexcept-can-sometimes-help-or-hurt-performance/">When noexcept helps performance (and when it doesn\'t)</a></li>\
    <li><a href="https://cppcast.com/benchmarking_language_keywords/">Interview on CppCast episode 389</a></li>\
    <li><a href="https://16bpp.net/blog/post/when-greedy-algorithms-can-be-faster/">Investigating the Performance of random sampling methods</a></li>\
    <li><a href="https://16bpp.net/blog/post/faster-asin-was-hiding-in-plain-sight/">Finding a faster (and better) approximation for arcsine</a></li>\
    <li><a href="https://16bpp.net/blog/post/even-faster-asin-was-staring-right-at-me/">Making arcsine even quicker</a></li>\
    <li><a href="https://16bpp.net/blog/post/ray-tracing-book-series-review-nim-first-impressions/">Ray Tracing in Nim</a></li>\
  </ul>\
</p>\
<p>\
  Thanks:\
  <ul>\
    <li>Peter Shirley</li>\
    <li>Yining Karl Li</li>\
    <li>Matt Godbolt</li>\
    <li>Nic Taylor</li>\
    <li>Roman Wiche</li>\
    <li>Tyler Morgan-Wall</li>\
    <li><a href="https://github.com/define-private-public/PSRayTracing#thanks">&amp; more</a></li>\
  </ul>\
</p>\
')

  readonly property string info_contents: qsTr('
<p>\
  Info:\
  <ul>\
    <li>Render Library Version -- %1</li>\
    <li>Qt UI (App) Version -- %2</li>\
  </ul>\
</p>\
'
  ).arg(_render_library_version).arg(_qt_ui_version)

  // Multi-line strings feel a little silly in QML
}
