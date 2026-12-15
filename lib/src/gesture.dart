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

  /// Whether the drawer takes a drag that moved [dx] horizontally
  /// when it reached the drag threshold. If not, the drag is left
  /// to the other recognizers in the gesture arena.
  bool Function(double dx)? acceptsDirection;

  double _dx = 0;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (canStartAt != null && !canStartAt!(event.localPosition)) return;

    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _dx += event.delta.dx;
    }

    super.handleEvent(event);
  }

  @override
  void resolve(GestureDisposition disposition) {
    if (disposition == GestureDisposition.accepted &&
        acceptsDirection != null &&
        !acceptsDirection!(_dx)) {
      return super.resolve(GestureDisposition.rejected);
    }

    super.resolve(disposition);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _dx = 0;

    super.didStopTrackingLastPointer(pointer);
  }
}
