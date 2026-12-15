part of '../flutter_advanced_drawer.dart';

/// Horizontal drag recognizer that can leave a drag to other recognizers
/// instead of always claiming it.
class _AdvancedDrawerDragGestureRecognizer
    extends HorizontalDragGestureRecognizer {
  _AdvancedDrawerDragGestureRecognizer({Object? debugOwner})
      : super(debugOwner: debugOwner);

  /// Whether a drag may start at [position] (in the drawer's coordinates).
  /// A pointer that can't start a drag is not tracked at all.
  bool Function(Offset position)? canStartAt;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (canStartAt != null && !canStartAt!(event.localPosition)) return;

    super.addAllowedPointer(event);
  }
}
