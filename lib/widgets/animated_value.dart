import 'package:flutter/material.dart';

/// Counts between values instead of snapping. The number is the product here,
/// so it should feel like it is being computed rather than swapped.
///
/// Deliberately not a [TweenAnimationBuilder]: that restarts from its tween's
/// `begin` whenever an ancestor rebuilds, which left half-counted numbers on
/// screen. This only animates when the value itself changes.
class AnimatedValue extends StatefulWidget {
  const AnimatedValue({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 520),
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;
  final Duration duration;

  @override
  State<AnimatedValue> createState() => _AnimatedValueState();
}

class _AnimatedValueState extends State<AnimatedValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addListener(_onTick);

  double _from = 0;
  late double _to = widget.value;

  double get _current {
    final t = Curves.easeOutCubic.transform(_controller.value);
    return _from + (_to - _from) * t;
  }

  void _onTick() => setState(() {});

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
    if (widget.value != _to) {
      _from = _current;
      _to = widget.value;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      widget.format(_current),
      style: widget.style,
      maxLines: 1,
      overflow: TextOverflow.visible,
      softWrap: false,
    );
  }
}
