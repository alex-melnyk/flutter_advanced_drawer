part of '../flutter_advanced_drawer.dart';

/// AdvancedDrawer widget.
class AdvancedDrawer extends StatefulWidget {
  const AdvancedDrawer({
    Key? key,
    required this.child,
    required this.drawer,
    this.controller,
    this.backdropColor,
    this.backdrop,
    this.openRatio = 0.75,
    this.openScale = 0.85,
    this.initialDrawerScale = 0.75,
    this.drawerSlideRatio = 0,
    this.animationDuration = const Duration(milliseconds: 250),
    this.animationCurve,
    this.childDecoration,
    this.animateChildDecoration = true,
    this.rtlOpening = false,
    this.disabledGestures = false,
    this.dragStartAreaRatio = 1.0,
    this.ignoreOppositeDrags = false,
    this.animationController,
    this.drawerCloseSemanticLabel = 'Close drawer',
  })  : assert(dragStartAreaRatio >= 0 && dragStartAreaRatio <= 1),
        super(key: key);

  /// Child widget. (Usually widget that represent a screen)
  final Widget child;

  /// Drawer widget. (Widget behind the [child]).
  final Widget drawer;

  /// Controller that controls widget state.
  final AdvancedDrawerController? controller;

  /// Backdrop color.
  final Color? backdropColor;

  /// Backdrop widget for custom background.
  final Widget? backdrop;

  /// Opening ratio.
  final double openRatio;

  /// Opening ratio.
  final double openScale;

  /// How large the drawer segment should scale from.
  /// Set to 1 to disable drawer segment scale effect.
  final double initialDrawerScale;

  /// How far the drawer segment should slide with the content
  /// 0 = no slide distance
  /// 1 = slide from completely off screen
  final double drawerSlideRatio;

  /// Animation duration.
  final Duration animationDuration;

  /// Animation curve.
  final Curve? animationCurve;

  /// Child container decoration in open widget state.
  final BoxDecoration? childDecoration;

  /// Indicates that [childDecoration] might be animated or not.
  /// NOTICE: It may cause animation jerks.
  final bool animateChildDecoration;

  /// Opening from Right-to-left.
  final bool rtlOpening;

  /// Disable gestures.
  final bool disabledGestures;

  /// Part of the widget width, from the edge the drawer opens from,
  /// where a drag must start to open the drawer.
  /// 1 = anywhere (default), 0.25 = only the first quarter,
  /// 0 = the drawer can't be opened by a drag.
  /// Drags that close the drawer can start anywhere.
  final double dragStartAreaRatio;

  /// Leaves to other gesture handlers (for example a swipe-back route)
  /// the horizontal drags that can't move the drawer:
  /// drags towards the closed side while the drawer is hidden,
  /// and towards the open side while it is open.
  final bool ignoreOppositeDrags;

  /// Controller that controls widget animation.
  final AnimationController? animationController;

  /// Provides a textual description of the close drawer action.
  ///
  /// This is used by accessibility frameworks to provide context
  /// for screen readers of what the close drawer action will do.
  ///
  /// if null, it will default to `'Close drawer'`
  final String? drawerCloseSemanticLabel;

  @override
  _AdvancedDrawerState createState() => _AdvancedDrawerState();
}

class _AdvancedDrawerState extends State<AdvancedDrawer>
    with TickerProviderStateMixin {
  final _spareController = AdvancedDrawerController();

  late final AnimationController _spareAnimationController;
  late AnimationController _animationController;

  late Animation<double> _drawerScaleAnimation;
  late Animation<Offset> _childSlideAnimation;
  late Animation<double> _childScaleAnimation;
  late Animation<Offset> _drawerSlideAnimation;
  late Animation<Decoration> _childDecorationAnimation;

  late double _offsetValue;
  late Offset _freshPosition;

  bool _captured = false;
  Offset? _startPosition;

  @override
  void initState() {
    super.initState();

    _controller.addListener(_handleControllerChanged);

    _spareAnimationController = AnimationController(
      vsync: this,
      value: _controller.value.visible ? 1 : 0,
    );

    _initAnimations();
  }

  @override
  void didUpdateWidget(covariant AdvancedDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _spareController)
          .removeListener(_handleControllerChanged);
      _controller.addListener(_handleControllerChanged);
      _handleControllerChanged();
    }

    // Keep the running animation: a parent rebuild must not reset it.
    _initAnimations();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: widget.backdropColor,
      child: RawGestureDetector(
        gestures: {
          if (!widget.disabledGestures)
            _AdvancedDrawerDragGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                    _AdvancedDrawerDragGestureRecognizer>(
              () => _AdvancedDrawerDragGestureRecognizer(debugOwner: this),
              (instance) => instance
                ..onStart = _handleDragStart
                ..onUpdate = _handleDragUpdate
                ..onEnd = _handleDragEnd
                ..onCancel = _handleDragCancel
                ..canStartAt = _canStartDragAt
                ..acceptsDirection =
                    widget.ignoreOppositeDrags ? _acceptsDragDirection : null
                ..gestureSettings =
                    MediaQuery.maybeOf(context)?.gestureSettings,
            ),
        },
        child: Container(
          color: Colors.transparent,
          child: Stack(
            children: [
              ValueListenableBuilder<AdvancedDrawerValue>(
                valueListenable: _controller,
                builder: (_, value, child) {
                  return ExcludeFocus(
                    excluding: !value.visible,
                    child: ExcludeSemantics(
                      excluding: !value.visible,
                      child: child,
                    ),
                  );
                },
                child: Stack(
                  children: [
                    if (widget.backdrop != null) widget.backdrop!,
                    Align(
                      alignment: widget.rtlOpening
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: SlideTransition(
                        position: _drawerSlideAnimation,
                        child: FractionallySizedBox(
                          widthFactor: widget.openRatio,
                          child: ScaleTransition(
                            scale: _drawerScaleAnimation,
                            alignment: widget.rtlOpening
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: RepaintBoundary(
                              child: Semantics(
                                container: true,
                                explicitChildNodes: true,
                                child: widget.drawer,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SlideTransition(
                position: _childSlideAnimation,
                textDirection:
                    widget.rtlOpening ? TextDirection.rtl : TextDirection.ltr,
                child: ScaleTransition(
                  alignment: widget.rtlOpening
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  scale: _childScaleAnimation,
                  child: ValueListenableBuilder<AdvancedDrawerValue>(
                    valueListenable: _controller,
                    child: widget.child,
                    builder: (_, value, child) {
                      final childStack = Stack(
                        children: [
                          ExcludeFocus(
                            excluding: value.visible,
                            child: ExcludeSemantics(
                              excluding: value.visible,
                              child: RepaintBoundary(
                                child: child,
                              ),
                            ),
                          ),
                          Visibility(
                            visible: value.visible,
                            child: Material(
                              color: Colors.transparent,
                              child: Semantics(
                                label: widget.drawerCloseSemanticLabel,
                                button: true,
                                container: true,
                                child: InkWell(
                                  onTap: _controller.hideDrawer,
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  child: Container(),
                                ),
                              ),
                            ),
                          )
                        ],
                      );

                      if (widget.animateChildDecoration &&
                          widget.childDecoration != null) {
                        return AnimatedBuilder(
                          animation: _childDecorationAnimation,
                          builder: (_, child) {
                            return Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: _childDecorationAnimation.value,
                              child: child,
                            );
                          },
                          child: childStack,
                        );
                      }

                      return Container(
                        clipBehavior: widget.childDecoration != null
                            ? Clip.antiAlias
                            : Clip.none,
                        decoration: widget.childDecoration,
                        child: childStack,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AdvancedDrawerController get _controller {
    return widget.controller ?? _spareController;
  }

  void _initAnimations() {
    _animationController =
        widget.animationController ?? _spareAnimationController;

    _animationController.reverseDuration =
        _animationController.duration = widget.animationDuration;

    final parentAnimation = widget.animationCurve == null
        ? _animationController
        : CurvedAnimation(
            curve: widget.animationCurve!,
            parent: _animationController,
          );

    _drawerScaleAnimation = Tween<double>(
      begin: widget.initialDrawerScale,
      end: 1.0,
    ).animate(parentAnimation);

    _drawerSlideAnimation = Tween<Offset>(
      begin: Offset(-widget.drawerSlideRatio, 0),
      end: Offset.zero,
    ).animate(parentAnimation);

    _childSlideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(widget.openRatio, 0),
    ).animate(parentAnimation);

    _childScaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.openScale,
    ).animate(parentAnimation);

    _childDecorationAnimation = DecorationTween(
      begin: const BoxDecoration(),
      end: widget.childDecoration,
    ).animate(parentAnimation);
  }

  void _handleControllerChanged() {
    // If widget is not mounted do nothing
    if (!mounted) return;
    // If the value of _controller is visible, forward the animation; otherwise, reverse it
    _controller.value.visible
        ? _animationController.forward()
        : _animationController.reverse();
  }

  bool _canStartDragAt(Offset position) {
    // Only a drag that opens a fully hidden drawer is limited.
    if (_animationController.value > 0) return true;
    if (widget.dragStartAreaRatio >= 1) return true;

    final width = context.size?.width ?? 0;
    final fromEdge = widget.rtlOpening ? width - position.dx : position.dx;

    return fromEdge < width * widget.dragStartAreaRatio;
  }

  bool _acceptsDragDirection(double dx) {
    final opening = widget.rtlOpening ? dx < 0 : dx > 0;
    final value = _animationController.value;

    if (value <= 0) return opening;
    if (value >= 1) return !opening;

    return true;
  }

  void _handleDragStart(DragStartDetails details) {
    _captured = true;
    _startPosition = details.globalPosition;
    _offsetValue = _animationController.value;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_captured) return;

    final screenSize = MediaQuery.of(context).size;

    _freshPosition = details.globalPosition;

    final diff = (_freshPosition - _startPosition!).dx;

    _animationController.value = _offsetValue +
        (diff / (screenSize.width * widget.openRatio)) *
            (widget.rtlOpening ? -1 : 1);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_captured) return;

    _captured = false;

    if (_animationController.value >= 0.5) {
      if (_controller.value.visible) {
        _animationController.forward();
      } else {
        _controller.showDrawer();
      }
    } else {
      if (!_controller.value.visible) {
        _animationController.reverse();
      } else {
        _controller.hideDrawer();
      }
    }
  }

  void _handleDragCancel() {
    _captured = false;
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _spareController.dispose();

    _spareAnimationController.dispose();

    super.dispose();
  }
}
