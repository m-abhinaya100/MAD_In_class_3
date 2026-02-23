import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const ValentineApp());

class ValentineApp extends StatelessWidget {
  const ValentineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const ValentineHome(),
      theme: ThemeData(useMaterial3: true),
    );
  }
}

class ValentineHome extends StatefulWidget {
  const ValentineHome({super.key});

  @override
  State<ValentineHome> createState() => _ValentineHomeState();
}

class _ValentineHomeState extends State<ValentineHome>
    with TickerProviderStateMixin {
  final List<String> emojiOptions = ['Sweet Heart', 'Party Heart'];
  String selectedEmoji = 'Sweet Heart';

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _sparkleController;
  late AnimationController _balloonController;
  bool _showBalloons = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _balloonController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _sparkleController.dispose();
    _balloonController.dispose();
    super.dispose();
  }

  void _triggerPulse() {
    _pulseController.forward(from: 0.0);
    _pulseController.reverse();
  }

  void _startBalloons() {
    setState(() => _showBalloons = true);
    _balloonController.forward(from: 0.0);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showBalloons = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cupid\'s Canvas'),
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFFFFE4EC),
              Color(0xFFF8BBD9),
              Color(0xFFF48FB1),
              Color(0xFFE91E63),
            ],
            stops: [0.0, 0.4, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 16),
                // Emoji selection
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: DropdownButton<String>(
                    value: selectedEmoji,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: emojiOptions
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e, style: const TextStyle(fontSize: 16)),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => selectedEmoji = value ?? selectedEmoji),
                  ),
                ),
                const SizedBox(height: 12),
                // Pulse button
                FilledButton.icon(
                  onPressed: _triggerPulse,
                  icon: const Icon(Icons.favorite),
                  label: const Text('Pulse Heart'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 8),
                // Balloon celebration
                FilledButton.icon(
                  onPressed: _startBalloons,
                  icon: const Icon(Icons.card_giftcard),
                  label: const Text('Balloon Celebration'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF48FB1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_pulseController, _sparkleController]),
                      builder: (context, child) {
                        final scale = _pulseAnimation.value;
                        return CustomPaint(
                          size: const Size(300, 300),
                          painter: HeartEmojiPainter(
                            type: selectedEmoji,
                            scale: scale,
                            sparklePhase: _sparkleController.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            if (_showBalloons)
              BalloonOverlay(animation: _balloonController),
          ],
        ),
      ),
    );
  }
}

/// Drops colorful balloons across the screen.
class BalloonOverlay extends StatelessWidget {
  const BalloonOverlay({super.key, required this.animation});

  final Animation<double> animation;

  static const _colors = [
    Color(0xFFE91E63),
    Color(0xFFF48FB1),
    Color(0xFFFFD54F),
    Color(0xFFAB47BC),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        final screenWidth = MediaQuery.sizeOf(context).width;
        return IgnorePointer(
          child: Stack(
            children: List.generate(12, (i) {
              final random = math.Random(i);
              final left = random.nextDouble() * (screenWidth - 50);
              final delay = random.nextDouble() * 0.3;
              final duration = 0.7 + random.nextDouble() * 0.3;
              final progress = ((animation.value - delay) / duration).clamp(0.0, 1.0);
              // Start above screen (top = -60), fall to below screen (top = height + 60)
              final top = -60 + progress * (screenHeight + 120);
              final color = _colors[i % _colors.length];
              return Positioned(
                left: left,
                top: top,
                child: Opacity(
                  opacity: progress <= 0 || progress >= 1 ? 0 : 1,
                  child: CustomPaint(
                    size: const Size(40, 50),
                    painter: BalloonPainter(color: color),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class BalloonPainter extends CustomPainter {
  BalloonPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 5);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.85),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 18));
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 36, height: 44),
      paint,
    );
    final tiePaint = Paint()..color = color.withValues(alpha: 0.9);
    final path = Path()
      ..moveTo(center.dx - 8, center.dy + 22)
      ..lineTo(center.dx, center.dy + 28)
      ..lineTo(center.dx + 8, center.dy + 22)
      ..close();
    canvas.drawPath(path, tiePaint);
  }

  @override
  bool shouldRepaint(covariant BalloonPainter oldDelegate) =>
      oldDelegate.color != color;
}

class HeartEmojiPainter extends CustomPainter {
  HeartEmojiPainter({
    required this.type,
    this.scale = 1.0,
    this.sparklePhase = 0.0,
  });

  final String type;
  final double scale;
  final double sparklePhase;

  Path _heartPath(Offset center, {double scaleFactor = 1.0}) {
    final s = scaleFactor;
    final path = Path()
      ..moveTo(center.dx, center.dy + 60 * s)
      ..cubicTo(
        center.dx + 110 * s,
        center.dy - 10 * s,
        center.dx + 60 * s,
        center.dy - 120 * s,
        center.dx,
        center.dy - 40 * s,
      )
      ..cubicTo(
        center.dx - 60 * s,
        center.dy - 120 * s,
        center.dx - 110 * s,
        center.dy - 10 * s,
        center.dx,
        center.dy + 60 * s,
      )
      ..close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1) Love trail / glowing aura: faint heart outline behind
    final trailPath = _heartPath(center, scaleFactor: scale * 1.12);
    final trailPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..color = const Color(0xFFE91E63).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(trailPath, trailPaint);
    final trailPaint2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = const Color(0xFFF48FB1).withValues(alpha: 0.4);
    canvas.drawPath(trailPath, trailPaint2);

    // 2) Heart fill with linear gradient
    final heartPath = _heartPath(center, scaleFactor: scale);
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: type == 'Party Heart'
            ? [
                const Color(0xFFFFB3D9),
                const Color(0xFFF48FB1),
                const Color(0xFFE91E63),
              ]
            : [
                const Color(0xFFF8BBD9),
                const Color(0xFFE91E63),
                const Color(0xFFC2185B),
              ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawPath(heartPath, gradientPaint);

    // 3) Animated sparkles: short lines and dots around the heart
    final sparklePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = Colors.white;
    for (int i = 0; i < 16; i++) {
      final angle = (i / 16) * 2 * math.pi + sparklePhase * 2 * math.pi;
      final r = 90 * scale + 15 * math.sin(sparklePhase * 2 * math.pi + i);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy - 30 - r * math.sin(angle) * 0.6;
      final opacity = (0.4 + 0.6 * (math.sin(sparklePhase * 4 * math.pi + i * 0.5) + 1) / 2);
      sparklePaint.color = Colors.white.withValues(alpha: opacity);
      dotPaint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), 2, dotPaint);
      canvas.drawLine(
        Offset(x - 4, y),
        Offset(x + 4, y),
        sparklePaint,
      );
      canvas.drawLine(
        Offset(x, y - 4),
        Offset(x, y + 4),
        sparklePaint,
      );
    }

    // 4) Face: eyes and smile
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = Colors.black87;
    final eyeRadius = 10.0 * scale;
    final leftEye = Offset(center.dx - 30 * scale, center.dy - 10 * scale);
    final rightEye = Offset(center.dx + 30 * scale, center.dy - 10 * scale);
    canvas.drawCircle(leftEye, eyeRadius, eyePaint);
    canvas.drawCircle(rightEye, eyeRadius, eyePaint);
    canvas.drawCircle(leftEye, 4 * scale, pupilPaint);
    canvas.drawCircle(rightEye, 4 * scale, pupilPaint);

    final mouthPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * scale
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx, center.dy + 20 * scale),
        radius: 28 * scale,
      ),
      0,
      math.pi,
      false,
      mouthPaint,
    );

    // 5) Party Heart: hat + confetti
    if (type == 'Party Heart') {
      final hatPath = Path()
        ..moveTo(center.dx, center.dy - 115 * scale)
        ..lineTo(center.dx - 42 * scale, center.dy - 42 * scale)
        ..lineTo(center.dx + 42 * scale, center.dy - 42 * scale)
        ..close();
      final hatPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFD54F),
            const Color(0xFFFFB300),
          ],
        ).createShader(rect);
      canvas.drawPath(hatPath, hatPaint);
      final pompomPaint = Paint()..color = const Color(0xFFE91E63);
      canvas.drawCircle(
        Offset(center.dx, center.dy - 118 * scale),
        10 * scale,
        pompomPaint,
      );

      // Confetti: circles and triangles in various colors
      final confettiColors = [
        const Color(0xFFFFD54F),
        const Color(0xFFE91E63),
        const Color(0xFF42A5F5),
        const Color(0xFF66BB6A),
        const Color(0xFFAB47BC),
      ];
      final random = math.Random(42);
      for (int i = 0; i < 24; i++) {
        final cx = center.dx + (random.nextDouble() - 0.5) * 180 * scale;
        final cy = center.dy - 80 * scale + (random.nextDouble() - 0.5) * 100 * scale;
        final confettiPaint = Paint()
          ..color = confettiColors[i % confettiColors.length];
        if (i % 3 == 0) {
          canvas.drawCircle(Offset(cx, cy), 4 * scale, confettiPaint);
        } else {
          final tri = Path()
            ..moveTo(cx, cy - 5 * scale)
            ..lineTo(cx - 4 * scale, cy + 5 * scale)
            ..lineTo(cx + 4 * scale, cy + 5 * scale)
            ..close();
          canvas.drawPath(tri, confettiPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant HeartEmojiPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.scale != scale ||
        oldDelegate.sparklePhase != sparklePhase;
  }
}
