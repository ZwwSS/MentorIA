import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DelfinTest extends StatefulWidget {
  final double? width;
  final double? height;
  const DelfinTest({super.key, this.width, this.height});
  @override
  DelfinTestState createState() => DelfinTestState();
}

class DelfinTestState extends State<DelfinTest> with TickerProviderStateMixin {
  late final AnimationController _floteC;
  final List<Widget> _confetis = [];
  final List<Color> _colores = [const Color(0xFF22D3EE), Colors.amber, Colors.purpleAccent, Colors.greenAccent];

  @override
  void initState() {
    super.initState();
    _floteC = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
  }

  void dispararConfeti() {
    for (int i = 0; i < 12; i++) {
      final Key key = UniqueKey();
      setState(() {
        _confetis.add(Positioned(
          key: key,
          left: (widget.width ?? 140) / 2,
          top: (widget.height ?? 140) / 2,
          child: _ParticulaConfeti(
            color: _colores[Random().nextInt(_colores.length)],
            onFinished: () { if (mounted) setState(() => _confetis.removeWhere((w) => w.key == key)); },
          ),
        ));
      });
    }
  }

  @override
  void dispose() { _floteC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        SlideTransition(
          position: Tween(begin: const Offset(0, -0.03), end: const Offset(0, 0.03)).animate(_floteC),
          child: SvgPicture.asset('assets/delfin.svg', width: widget.width, height: widget.height),
        ),
        ..._confetis,
      ],
    );
  }
}

class _ParticulaConfeti extends StatefulWidget {
  final Color color;
  final VoidCallback onFinished;
  const _ParticulaConfeti({required this.color, required this.onFinished});
  @override
  State<_ParticulaConfeti> createState() => _ParticulaConfetiState();
}

class _ParticulaConfetiState extends State<_ParticulaConfeti> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  final Random _r = Random();
  late Offset _dest;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    double angle = _r.nextDouble() * 2 * pi;
    double dist = 50 + _r.nextDouble() * 70;
    _dest = Offset(cos(angle) * dist, -sin(angle).abs() * dist - 20);
    _c.forward().then((_) => widget.onFinished());
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Transform.translate(
        offset: Tween(begin: Offset.zero, end: _dest).animate(_c).value,
        child: Transform.rotate(
          angle: _c.value * 5,
          child: Opacity(
            opacity: 1.0 - _c.value,
            child: Container(width: 8, height: 8, color: widget.color),
          ),
        ),
      ),
    );
  }
}