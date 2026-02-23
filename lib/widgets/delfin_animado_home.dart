import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DelfinHome extends StatefulWidget {
  final double? width;
  final double? height;

  const DelfinHome({super.key, this.width, this.height});

  @override
  State<DelfinHome> createState() => _DelfinHomeState();
}

class _DelfinHomeState extends State<DelfinHome> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _animacion;
  final List<Widget> _emojisActivos = [];
  final Random _random = Random();
  final List<String> _opcionesEmojis = ['✨', '💡', '🧠', '🚀', '🐬', '💙'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
    _animacion = Tween<Offset>(begin: const Offset(0, -0.05), end: const Offset(0, 0.05))
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _brotarEmoji() {
    final Key key = UniqueKey();
    final String emoji = _opcionesEmojis[_random.nextInt(_opcionesEmojis.length)];
    setState(() {
      _emojisActivos.add(Positioned(
        key: key,
        left: (widget.width ?? 180) / 2 - 15,
        top: (widget.height ?? 180) / 2 - 20,
        child: _ParticulaEmoji(emoji: emoji, onFinished: () {
          if (mounted) setState(() => _emojisActivos.removeWhere((w) => w.key == key));
        }),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _brotarEmoji,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          SlideTransition(
            position: _animacion,
            child: SvgPicture.asset('assets/delfin.svg', width: widget.width, height: widget.height),
          ),
          ..._emojisActivos,
        ],
      ),
    );
  }
}

class _ParticulaEmoji extends StatefulWidget {
  final String emoji;
  final VoidCallback onFinished;
  const _ParticulaEmoji({required this.emoji, required this.onFinished});
  @override
  State<_ParticulaEmoji> createState() => _ParticulaEmojiState();
}

class _ParticulaEmojiState extends State<_ParticulaEmoji> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    _c.forward().then((_) => widget.onFinished());
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.0).animate(_c),
      child: SlideTransition(
        position: Tween(begin: Offset.zero, end: const Offset(0, -3.0)).animate(_c),
        child: Text(widget.emoji, style: const TextStyle(fontSize: 28)),
      ),
    );
  }
}