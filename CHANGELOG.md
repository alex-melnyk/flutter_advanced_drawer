## Unreleased

* Fixed the drawer jumping open or closed without animation when the parent rebuilds in the same frame as `showDrawer()` / `hideDrawer()` (for example, a menu item that selects a page and hides the drawer).
* Fixed the controller listener not moving to a new `controller` when the widget is rebuilt with another one.
* Added `dragStartAreaRatio` parameter to limit where a drag can start to open the drawer, measured from the opening edge. Drags that start outside the area are left to other gesture handlers.
* Added `ignoreOppositeDrags` parameter. When `true`, horizontal drags that can't move the drawer (towards the closed side while it is hidden, towards the open side while it is open) are left to other gesture handlers, for example a swipe-back route.
* Documented `AdvancedDrawerController` in the README.
* Added widget tests.

## 1.5.0

* Added `drawerCloseSemanticLabel` parameter to set a semantic label for the tappable area that closes the drawer.
* Integrated [`Semantics`](https://api.flutter.dev/flutter/widgets/Semantics-class.html) widgets to provide better screen reader support for the drawer and example app.
* Integrated [`ExcludeFocus`](https://api.flutter.dev/flutter/widgets/ExcludeFocus-class.html) and [`ExcludeSemantics`](https://api.flutter.dev/flutter/widgets/ExcludeSemantics-class.html) to widgets to dynamically control focus and semantics based on drawer visibility.
* Refactored Inkwell hiding to use `Visibility`

## 1.4.0

* Added `initialDrawerScale` parameter to set the initial scale of the drawer.
* Added `drawerSlideRatio` parameter to set the slide ratio of the drawer.

## 1.3.7

* Align child window to the left even when scaled.

## 1.3.6

* Check context mount status.

## 1.3.5

* Added `backdrop` field to set custom background

## 1.3.4

* Hot reload + state update support added.
* Added RepaintBoundary for additional performance.
* Removed IgnorePointer and added disabling drag events on GestureDetector.

## 1.3.3

* Disable with IgnorePointer widget added.

## 1.3.2

* Drawer stuck on back drag fixed.

## 1.3.1

* The openScale parameter added to manage child scale.

## 1.3.0

* Animation controller could be passed via props.

## 1.2.4

* Animation after dispose fixed.

## 1.2.3+1

* Disabling gestures fixed.

## 1.2.3

* `disabledGestures` option added to disable gestures.

## 1.2.2

* Hidden drawer content with rtlOpening (true) fixed.
* Example updated.

## 1.2.1

* Performance improvements

## 1.2.0

* Closing drawer with open ration 1.0 fixed.
* Bidirectional opening support added.

## 1.1.0

* Animation improvements.
* Child decoration animation property added.

## 1.0.0+2

* iOS example app running issue fixed.

## 1.0.0+1

* LICENSE CHANGED.

## 1.0.0

* Null Safety implemented.

## 0.0.2+1

* Preview images fixed.

## 0.0.2

* Documentation updated.

## 0.0.1

* Basic implementation if plugin.
