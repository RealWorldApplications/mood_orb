import 'package:flutter/material.dart';

class AntigravityPhysics extends StatefulWidget {
  final double velocity;
  final double wobbleIntensity;
  final Widget child;

  const AntigravityPhysics({
    super.key,
    required this.velocity,
    required this.wobbleIntensity,
    required this.child,
  });

  @override
  State<AntigravityPhysics> createState() => _AntigravityPhysicsState();
}

class _AntigravityPhysicsState extends State<AntigravityPhysics>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _wobbleController;
  late Animation<double> _floatOffset;
  late Animation<double> _wobbleRotation;
  late Animation<double> _wobbleX;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    // Faster wobble controller for high-energy vibes
    _wobbleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _floatOffset = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    // Massive rotation increase (0.75 radians = ~43 degrees)
    _wobbleRotation = Tween<double>(begin: -0.75, end: 0.75).animate(
      CurvedAnimation(
        parent: _wobbleController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Horizontal shift for more "wobble"
    _wobbleX = Tween<double>(begin: -40, end: 40).animate(
      CurvedAnimation(
        parent: _wobbleController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _wobbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_floatController, _wobbleController]),
      builder: (context, child) {
        // Frequency scales with velocity (1-10) and intensity (0.1-2.0)
        final scaledSpeed = (widget.velocity * widget.wobbleIntensity).clamp(0.1, 20.0);
        
        _floatController.duration = Duration(
            milliseconds: (3000 / widget.velocity.clamp(0.1, 10.0)).toInt());
        
        _wobbleController.duration = Duration(
            milliseconds: (1200 / scaledSpeed).toInt());

        return Transform.translate(
          offset: Offset(_wobbleX.value * widget.wobbleIntensity, _floatOffset.value),
          child: Transform.rotate(
            angle: _wobbleRotation.value * widget.wobbleIntensity,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
