# flutter_advanced_drawer

An advanced drawer widget, that can be fully customized with size, text, color, radius of corners.

## Advanced Drawer States

|                  Drawer Open State                  |                  Drawer Closed State                  |
| :-------------------------------------------------: | :---------------------------------------------------: |
| ![Advanced Drawer Open State](./PREVIEW_OPENED.png) | ![Advanced Drawer Closed State](./PREVIEW_CLOSED.png) |

## AdvancedDrawer Parameters

| Parameter                  | Description                                                | Type                       | Default              |
| :------------------------- | :--------------------------------------------------------- | :------------------------- | :------------------- |
| `child`                    | Screen widget                                              | _Widget_                   | required             |
| `drawer`                   | Drawer widget                                              | _Widget_                   | required             |
| `controller`               | Widget controller                                          | _AdvancedDrawerController_ |                      |
| `backdropColor`            | Backdrop color                                             | _Color_                    |                      |
| `backdrop`                 | Backdrop widget for custom background                      | _Widget_                   |                      |
| `openRatio`                | Opening ratio                                              | _double_                   | 0.75                 |
| `openScale`                | Opening child scale factor                                 | _double_                   | 0.85                 |
| `animationDuration`        | Animation duration                                         | _Duration_                 | 300ms                |
| `animationCurve`           | Animation curve                                            | _Curve_                    | Curves.easeInOut     |
| `childDecoration`          | Child container decoration                                 | _BoxDecoration_            | Shadow, BorderRadius |
| `animateChildDecoration`   | Indicates that [childDecoration] might be animated or not. | _bool_                     | true                 |
| `rtlOpening`               | Opening from Right-to-left.                                | _bool_                     | false                |
| `disabledGestures`         | Disable gestures.                                          | _bool_                     | false                |
| `dragStartAreaRatio`       | Part of the width, from the opening edge, to start a drag  | _double_                   | 1.0                  |
| `ignoreOppositeDrags`      | Leave drags that can't move the drawer to other handlers   | _bool_                     | false                |
| `initialDrawerScale`       | How large the drawer segment should scale from.            | _double_                   | 0.75                 |
| `drawerSlideRatio`         | How far the drawer segment should slide with the content.  | _double_                   | 0                    |
| `drawerCloseSemanticLabel` | Semantic label for the close drawer button.                | _String_                   | 'Close drawer'       |

## AdvancedDrawerController

| Member                  | Description                                         |
| :---------------------- | :-------------------------------------------------- |
| `showDrawer()`          | Opens the drawer with animation.                    |
| `hideDrawer()`          | Closes the drawer with animation.                   |
| `toggleDrawer()`        | Opens or closes the drawer.                         |
| `value.visible`         | `true` when the drawer is open (or opening).        |
| `addListener(callback)` | Called on each change of `value` (a `ValueNotifier`). |

To turn gestures on and off at run time, rebuild the widget with a new `disabledGestures` value.

## Preview

|                     Preview Tap                     |                  Preview Gesture                   |
| :-------------------------------------------------: | :------------------------------------------------: |
| ![Advanced Drawer Tap Animation](./PREVIEW_TAP.gif) | ![Advanced Drawer Gestures](./PREVIEW_GESTURE.gif) |
