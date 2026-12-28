import 'dart:async';

import 'package:material_ui/material_ui.dart';

class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 240);
  static const Curve easeOut = Curves.easeOutCubic;
  static const int staggerStepMs = 40;
  static const int staggerCap = 8;

  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}

/// Scales its child to 0.96 on press and springs back with ease-out.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.96,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  /// Pointer travel (in logical pixels) after which the press is cancelled,
  /// e.g. when the pointer turns into a scroll drag.
  static const double _releaseSlop = 18;

  late final AnimationController _controller;
  late final Animation<double> _scale;
  Offset? _downPosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      reverseDuration: AppMotion.fast,
      lowerBound: 0,
      upperBound: 1,
    );
    _scale = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AppMotion.easeOut,
        reverseCurve: AppMotion.easeOut,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant PressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) {
      _release();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    if (!widget.enabled || AppMotion.shouldReduceMotion(context)) return;
    _controller.forward();
  }

  /// Always allowed, even when disabled or unmounted mid-press, so the visual
  /// scale can never stay stuck below 1.0.
  void _release() {
    _downPosition = null;
    if (_controller.isDismissed) return;
    _controller.reverse();
  }

  void _onPointerMove(PointerMoveEvent event) {
    final origin = _downPosition;
    if (origin == null) return;
    if ((event.position - origin).distance > _releaseSlop) {
      _release();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        _downPosition = event.position;
        _press();
      },
      onPointerMove: _onPointerMove,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// Fades and gently rises a list/card item with a 40ms stagger (capped at 8).
class StaggeredFadeRise extends StatefulWidget {
  const StaggeredFadeRise({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<StaggeredFadeRise> createState() => _StaggeredFadeRiseState();
}

class _StaggeredFadeRiseState extends State<StaggeredFadeRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.normal);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.easeOut,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.shouldReduceMotion(context)) {
      _controller.value = 1;
      return;
    }
    final capped = widget.index.clamp(0, AppMotion.staggerCap);
    final delay = Duration(milliseconds: capped * AppMotion.staggerStepMs);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
