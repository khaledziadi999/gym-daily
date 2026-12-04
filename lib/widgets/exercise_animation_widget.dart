import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';

class ExerciseAnimationWidget extends StatefulWidget {
  final Exercise exercise;

  const ExerciseAnimationWidget({super.key, required this.exercise});

  @override
  State<ExerciseAnimationWidget> createState() =>
      _ExerciseAnimationWidgetState();
}

class _ExerciseAnimationWidgetState extends State<ExerciseAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPlaying = true;
  bool _isSlowMotion = false;
  bool _showGuides = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    });
  }

  void _toggleSpeed() {
    setState(() {
      _isSlowMotion = !_isSlowMotion;
      final newDuration = Duration(milliseconds: _isSlowMotion ? 4400 : 2400);
      final currentVal = _controller.value;
      _controller.duration = newDuration;
      if (_isPlaying) {
        _controller.forward(from: currentVal).then((_) {
          if (mounted && _isPlaying) {
            _controller.repeat(reverse: true);
          }
        });
      }
    });
  }

  void _onScrub(double val) {
    if (_isPlaying) {
      _controller.stop();
      setState(() => _isPlaying = false);
    }
    _controller.value = val;
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.35),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.smart_display_rounded,
                        color: AppTheme.primary, size: 22),
                    SizedBox(width: 6),
                    Text(
                      'محاكاة الوضعية الصحيحة',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Guides Toggle
                    InkWell(
                      onTap: () => setState(() => _showGuides = !_showGuides),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _showGuides
                              ? const Color.fromRGBO(16, 185, 129, 0.16)
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _showGuides
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Text(
                          'المسار',
                          style: TextStyle(
                            color: _showGuides
                                ? AppTheme.primary
                                : AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Speed Button
                    InkWell(
                      onTap: _toggleSpeed,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _isSlowMotion
                              ? const Color.fromRGBO(245, 158, 11, 0.18)
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _isSlowMotion
                                ? AppTheme.accent
                                : AppTheme.border,
                          ),
                        ),
                        child: Text(
                          _isSlowMotion ? '0.5x' : '1.0x',
                          style: TextStyle(
                            color: _isSlowMotion
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Play / Pause
                    InkWell(
                      onTap: _togglePlay,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: AppTheme.primary,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Pro Canvas + Interactive Scrubber
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final double rawVal = _controller.value;
              final double t = Curves.easeInOutCubic.transform(rawVal);
              final bool isContracting =
                  _controller.status == AnimationStatus.forward ||
                      (!_isPlaying && rawVal >= 0.5);

              return Column(
                children: [
                  Container(
                    height: 240,
                    width: double.infinity,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                      gradient: const RadialGradient(
                        center: Alignment(0, -0.15),
                        radius: 1.0,
                        colors: [
                          Color(0xFF16202C),
                          Color(0xFF0A0E14),
                        ],
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CustomPaint(
                        painter: _ProExercisePainter(
                          type: ex.animationType,
                          t: t,
                          showGuides: _showGuides,
                        ),
                      ),
                    ),
                  ),

                  // Frame Scrubber Slider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 12),
                        activeTrackColor: AppTheme.primary,
                        inactiveTrackColor: AppTheme.surfaceLight,
                        thumbColor: AppTheme.primary,
                      ),
                      child: Slider(
                        value: rawVal.clamp(0.0, 1.0),
                        onChanged: _onScrub,
                      ),
                    ),
                  ),

                  // Phase Indicator & Legend
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isContracting
                                  ? const Color.fromRGBO(16, 185, 129, 0.16)
                                  : const Color.fromRGBO(59, 130, 246, 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isContracting
                                    ? const Color.fromRGBO(16, 185, 129, 0.4)
                                    : const Color.fromRGBO(59, 130, 246, 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isContracting
                                        ? AppTheme.primary
                                        : Colors.lightBlueAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    isContracting
                                        ? ex.phaseConcentricLabel
                                        : ex.phaseEccentricLabel,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isContracting
                                          ? AppTheme.primary
                                          : Colors.lightBlueAccent,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: const [
                            Icon(Icons.circle, color: AppTheme.danger, size: 9),
                            SizedBox(width: 4),
                            Text(
                              'العضلة العاملة',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProExercisePainter extends CustomPainter {
  final ExerciseAnimationType type;
  final double t;
  final bool showGuides;

  _ProExercisePainter({
    required this.type,
    required this.t,
    required this.showGuides,
  });

  static const Color _skinFront = Color(0xFFE2E8F0);
  static const Color _skinBack = Color(0xFF64748B);
  static const Color _shirtColor = Color(0xFF334155);
  static const Color _shortsColor = Color(0xFF1E293B);
  static const Color _shoeColor = Color(0xFF10B981);
  static const Color _metalDark = Color(0xFF475569);
  static const Color _metalLight = Color(0xFF94A3B8);
  static const Color _padColor = Color(0xFF1E293B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.03)
      ..strokeWidth = 1;
    for (double x = 0; x < w; x += 26) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y < h; y += 26) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final floorY = h * 0.85;
    canvas.drawRect(
      Rect.fromLTRB(0, floorY, w, h),
      Paint()..color = const Color(0xFF0D131C),
    );
    canvas.drawLine(
      Offset(12, floorY),
      Offset(w - 12, floorY),
      Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 2,
    );

    switch (type) {
      case ExerciseAnimationType.benchPress:
        _drawBenchPress(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.inclinePress:
        _drawInclinePress(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.cableFly:
        _drawCableFly(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.latPulldown:
        _drawLatPulldown(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.barbellRow:
        _drawBarbellRow(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.seatedRow:
        _drawSeatedRow(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.overheadPress:
        _drawOverheadPress(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.lateralRaise:
        _drawLateralRaise(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.facePull:
        _drawFacePull(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.squat:
        _drawSquat(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.rdl:
        _drawRdl(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.legPress:
        _drawLegPress(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.calfRaise:
        _drawCalfRaise(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.bicepCurl:
        _drawBicepCurl(canvas, w, h, floorY, t, isHammer: false);
        break;
      case ExerciseAnimationType.hammerCurl:
        _drawBicepCurl(canvas, w, h, floorY, t, isHammer: true);
        break;
      case ExerciseAnimationType.tricepPushdown:
        _drawTricepPushdown(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.overheadTricep:
        _drawOverheadTricep(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.cableCrunch:
        _drawCableCrunch(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.plank:
        _drawPlank(canvas, w, h, floorY, t);
        break;
      case ExerciseAnimationType.inclineWalk:
        _drawInclineWalk(canvas, w, h, floorY, t);
        break;
    }
  }

  void _drawCapsule(
    Canvas canvas,
    Offset start,
    Offset end,
    double rStart,
    double rEnd,
    Color fill, {
    bool outline = true,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 0.001) return;

    final nx = -dy / len;
    final ny = dx / len;

    final p1 = Offset(start.dx + nx * rStart, start.dy + ny * rStart);
    final p2 = Offset(end.dx + nx * rEnd, end.dy + ny * rEnd);
    final p3 = Offset(end.dx - nx * rEnd, end.dy - ny * rEnd);
    final p4 = Offset(start.dx - nx * rStart, start.dy - ny * rStart);

    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..close();

    final paint = Paint()
      ..color = fill
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
    canvas.drawCircle(start, rStart, paint);
    canvas.drawCircle(end, rEnd, paint);

    if (outline) {
      final stroke = Paint()
        ..color = const Color.fromRGBO(15, 23, 42, 0.55)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(p1, p2, stroke);
      canvas.drawLine(p3, p4, stroke);
    }
  }

  void _drawHead(Canvas canvas, Offset center, Offset neckBase,
      {double radius = 11.5}) {
    _drawCapsule(canvas, neckBase, center, 4.5, 4.0, _skinFront, outline: false);
    canvas.drawCircle(center, radius, Paint()..color = _skinFront);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color.fromRGBO(15, 23, 42, 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _drawShoe(Canvas canvas, Offset ankle, {bool facingRight = true}) {
    final dir = facingRight ? 1.0 : -1.0;
    final path = Path()
      ..moveTo(ankle.dx - 4 * dir, ankle.dy - 2)
      ..lineTo(ankle.dx + 14 * dir, ankle.dy + 1)
      ..quadraticBezierTo(
          ankle.dx + 16 * dir, ankle.dy + 6, ankle.dx + 11 * dir, ankle.dy + 6)
      ..lineTo(ankle.dx - 6 * dir, ankle.dy + 6)
      ..close();
    canvas.drawPath(path, Paint()..color = _shoeColor);
  }

  void _drawMuscleGlow(
      Canvas canvas, Offset center, double radius, double intensity) {
    final alpha = (0.28 + 0.52 * intensity).clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      radius * 1.25,
      Paint()
        ..color = Color.fromRGBO(239, 68, 68, alpha * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(
      center,
      radius * 0.65,
      Paint()
        ..color = Color.fromRGBO(248, 113, 113, alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      center,
      radius * 0.25,
      Paint()..color = Color.fromRGBO(254, 226, 226, (alpha + 0.1).clamp(0, 1)),
    );
  }

  void _drawMotionGuide(Canvas canvas, Offset from, Offset to) {
    if (!showGuides) return;
    final paint = Paint()
      ..color = const Color.fromRGBO(16, 185, 129, 0.45)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < 8) return;

    const dash = 5.0;
    const gap = 5.0;
    double cur = 0;
    while (cur < dist) {
      final next = math.min(cur + dash, dist);
      canvas.drawLine(
        Offset(from.dx + dx * (cur / dist), from.dy + dy * (cur / dist)),
        Offset(from.dx + dx * (next / dist), from.dy + dy * (next / dist)),
        paint,
      );
      cur += dash + gap;
    }

    final angle = math.atan2(dy, dx);
    const arrowLen = 7.0;
    final a1 = Offset(
      to.dx - arrowLen * math.cos(angle - 0.5),
      to.dy - arrowLen * math.sin(angle - 0.5),
    );
    final a2 = Offset(
      to.dx - arrowLen * math.cos(angle + 0.5),
      to.dy - arrowLen * math.sin(angle + 0.5),
    );
    canvas.drawLine(to, a1, paint);
    canvas.drawLine(to, a2, paint);
  }

  void _drawBarbellPlate(Canvas canvas, Offset center, {double radius = 16}) {
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(center, radius * 0.55,
        Paint()..color = const Color(0xFF334155));
    canvas.drawCircle(center, 4, Paint()..color = _metalLight);
  }

  void _drawDumbbell(Canvas canvas, Offset center, {bool vertical = false}) {
    final w = vertical ? 11.0 : 18.0;
    final h = vertical ? 18.0 : 11.0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w, height: h),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFF1E293B));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = AppTheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(center, 2.5, Paint()..color = _metalLight);
  }

  void _drawPulley(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 8, Paint()..color = _metalDark);
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = _metalLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(center, 2.5, Paint()..color = AppTheme.accent);
  }

  void _drawFlatBench(Canvas canvas, double left, double right, double topY,
      double floorY) {
    final legPaint = Paint()
      ..color = _metalDark
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left + 16, topY + 6), Offset(left + 16, floorY), legPaint);
    canvas.drawLine(Offset(right - 16, topY + 6), Offset(right - 16, floorY), legPaint);
    final pad = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, topY, right, topY + 11),
      const Radius.circular(4),
    );
    canvas.drawRRect(pad, Paint()..color = _padColor);
    canvas.drawRRect(
      pad,
      Paint()
        ..color = _metalLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawBenchPress(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final benchY = floorY - 38;
    _drawFlatBench(canvas, cx - 72, cx + 52, benchY, floorY);

    final shoulder = Offset(cx - 32, benchY - 9);
    final hip = Offset(cx + 28, benchY - 8);
    final knee = Offset(cx + 58, benchY + 4);
    final ankle = Offset(cx + 62, floorY - 6);
    final head = Offset(cx - 56, benchY - 12);

    _drawCapsule(canvas, hip, Offset(knee.dx - 4, knee.dy), 8, 6, _skinBack);
    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawCapsule(canvas, hip, knee, 9.5, 7, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.5, 4.5, _skinFront);
    _drawShoe(canvas, ankle, facingRight: true);
    _drawHead(canvas, head, Offset(cx - 42, benchY - 10), radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx - 18, benchY - 14), 16, t);
    _drawMotionGuide(canvas, Offset(cx - 24, benchY - 26), Offset(cx - 24, benchY - 82));

    final hand = Offset(cx - 24, benchY - 28 - t * 52);
    final elbow = Offset(cx - 28 - (1 - t) * 16, benchY - 10 - t * 26);

    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawBarbellPlate(canvas, hand, radius: 16);
  }

  void _drawInclinePress(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final seat = Offset(cx + 12, floorY - 30);
    final backTop = Offset(cx - 44, floorY - 76);

    final frame = Paint()
      ..color = _metalDark
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 24, floorY - 58), Offset(cx - 24, floorY), frame);
    canvas.drawLine(Offset(cx + 30, floorY - 30), Offset(cx + 30, floorY), frame);
    _drawCapsule(canvas, backTop, seat, 6, 6, _padColor);
    _drawCapsule(canvas, seat, Offset(cx + 42, floorY - 30), 6, 6, _padColor);

    final hip = Offset(cx + 10, floorY - 38);
    final shoulder = Offset(cx - 26, floorY - 70);
    final head = Offset(cx - 42, floorY - 84);
    final knee = Offset(cx + 46, floorY - 32);
    final ankle = Offset(cx + 52, floorY - 6);

    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawCapsule(canvas, hip, knee, 9.5, 7, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.5, 4.5, _skinFront);
    _drawShoe(canvas, ankle);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx - 16, floorY - 66), 15, t);
    _drawMotionGuide(canvas, Offset(cx - 22, floorY - 88), Offset(cx - 14, floorY - 138));

    final hand = Offset(cx - 22 + t * 8, floorY - 88 - t * 48);
    final elbow = Offset(cx - 34 + t * 8, floorY - 66 - t * 26);
    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawDumbbell(canvas, hand);
  }

  void _drawCableFly(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final lTower = Offset(w * 0.12, h * 0.42);
    final rTower = Offset(w * 0.88, h * 0.42);

    final towerPaint = Paint()
      ..color = _metalDark
      ..strokeWidth = 7;
    canvas.drawLine(Offset(w * 0.12, 16), Offset(w * 0.12, floorY), towerPaint);
    canvas.drawLine(Offset(w * 0.88, 16), Offset(w * 0.88, floorY), towerPaint);
    _drawPulley(canvas, lTower);
    _drawPulley(canvas, rTower);

    final neck = Offset(cx, h * 0.32);
    final head = Offset(cx, h * 0.21);
    final lSh = Offset(cx - 24, h * 0.36);
    final rSh = Offset(cx + 24, h * 0.36);
    final hip = Offset(cx, h * 0.58);

    _drawCapsule(canvas, Offset(cx - 10, hip.dy), Offset(cx - 16, floorY - 6), 8, 5, _shortsColor);
    _drawCapsule(canvas, Offset(cx + 10, hip.dy), Offset(cx + 16, floorY - 6), 8, 5, _shortsColor);
    _drawShoe(canvas, Offset(cx - 16, floorY - 6), facingRight: false);
    _drawShoe(canvas, Offset(cx + 16, floorY - 6), facingRight: true);

    final torsoPath = Path()
      ..moveTo(lSh.dx, lSh.dy)
      ..lineTo(rSh.dx, rSh.dy)
      ..lineTo(cx + 14, hip.dy)
      ..lineTo(cx - 14, hip.dy)
      ..close();
    canvas.drawPath(torsoPath, Paint()..color = _shirtColor);
    _drawHead(canvas, head, neck, radius: 11);

    _drawMuscleGlow(canvas, Offset(cx, h * 0.42), 18, t);

    final spread = (1 - t) * 62 + 10;
    final lHand = Offset(cx - spread, h * 0.45 + (1 - t) * 6);
    final rHand = Offset(cx + spread, h * 0.45 + (1 - t) * 6);

    final cable = Paint()
      ..color = AppTheme.accent
      ..strokeWidth = 2.2;
    canvas.drawLine(lTower, lHand, cable);
    canvas.drawLine(rTower, rHand, cable);

    _drawMotionGuide(canvas, Offset(cx - 66, h * 0.48), Offset(cx - 14, h * 0.45));
    _drawMotionGuide(canvas, Offset(cx + 66, h * 0.48), Offset(cx + 14, h * 0.45));

    _drawCapsule(canvas, lSh, lHand, 6.5, 4.5, _skinFront);
    _drawCapsule(canvas, rSh, rHand, 6.5, 4.5, _skinFront);
  }

  void _drawLatPulldown(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final pulleyPos = Offset(cx, 20);
    canvas.drawLine(Offset(cx - 50, 14), Offset(cx + 50, 14),
        Paint()..color = _metalDark..strokeWidth = 6);
    _drawPulley(canvas, pulleyPos);

    final barY = 44 + t * 48;
    canvas.drawLine(pulleyPos, Offset(cx, barY),
        Paint()..color = AppTheme.accent..strokeWidth = 2.5);
    _drawMotionGuide(canvas, Offset(cx - 56, 48), Offset(cx - 56, 92));

    final neck = Offset(cx, h * 0.48);
    final head = Offset(cx, h * 0.38);
    final lSh = Offset(cx - 24, h * 0.52);
    final rSh = Offset(cx + 24, h * 0.52);
    final hip = Offset(cx, h * 0.74);

    _drawFlatBench(canvas, cx - 28, cx + 28, h * 0.76, floorY);

    final torso = Path()
      ..moveTo(lSh.dx, lSh.dy)
      ..lineTo(rSh.dx, rSh.dy)
      ..lineTo(cx + 14, hip.dy)
      ..lineTo(cx - 14, hip.dy)
      ..close();
    canvas.drawPath(torso, Paint()..color = _shirtColor);
    _drawHead(canvas, head, neck, radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx - 18, h * 0.60), 13, t);
    _drawMuscleGlow(canvas, Offset(cx + 18, h * 0.60), 13, t);

    final lHand = Offset(cx - 48, barY);
    final rHand = Offset(cx + 48, barY);
    final lElbow = Offset(cx - 46 + t * 10, h * 0.48 + t * 24);
    final rElbow = Offset(cx + 46 - t * 10, h * 0.48 + t * 24);

    _drawCapsule(canvas, lSh, lElbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, lElbow, lHand, 5.5, 4.2, _skinFront);
    _drawCapsule(canvas, rSh, rElbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, rElbow, rHand, 5.5, 4.2, _skinFront);

    canvas.drawLine(
      Offset(cx - 58, barY),
      Offset(cx + 58, barY),
      Paint()
        ..color = AppTheme.primary
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawBarbellRow(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.52;
    final ankle = Offset(cx + 18, floorY - 6);
    final knee = Offset(cx + 4, floorY - 44);
    final hip = Offset(cx + 22, floorY - 82);
    final shoulder = Offset(cx - 26, floorY - 106);
    final head = Offset(cx - 42, floorY - 116);

    _drawCapsule(canvas, hip, knee, 10, 7, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.5, 4.5, _skinFront);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12.5, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx - 4, floorY - 95), 16, t);
    _drawMotionGuide(canvas, Offset(cx - 24, floorY - 46), Offset(cx - 10, floorY - 86));

    final hand = Offset(cx - 24 + t * 14, floorY - 46 - t * 38);
    final elbow = Offset(cx - 20 + t * 28, floorY - 76 - t * 32);

    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawBarbellPlate(canvas, hand, radius: 15);
  }

  void _drawSeatedRow(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.56;
    final pulley = Offset(w * 0.16, floorY - 54);

    canvas.drawLine(Offset(w * 0.16, 22), Offset(w * 0.16, floorY),
        Paint()..color = _metalDark..strokeWidth = 7);
    _drawPulley(canvas, pulley);
    _drawFlatBench(canvas, cx - 12, cx + 44, floorY - 26, floorY);

    final hip = Offset(cx + 16, floorY - 34);
    final shoulder = Offset(cx + 18, floorY - 86);
    final head = Offset(cx + 18, floorY - 104);
    final knee = Offset(cx - 24, floorY - 40);
    final ankle = Offset(w * 0.22, floorY - 24);

    _drawCapsule(canvas, hip, knee, 9.5, 7, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.5, 4.5, _skinFront);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx + 18, floorY - 68), 15, t);
    _drawMotionGuide(canvas, Offset(cx - 32, floorY - 56), Offset(cx + 10, floorY - 56));

    final hand = Offset(cx - 34 + t * 42, floorY - 56);
    final elbow = Offset(cx - 6 + t * 40, floorY - 56);

    canvas.drawLine(pulley, hand,
        Paint()..color = AppTheme.accent..strokeWidth = 2.5);
    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    canvas.drawCircle(hand, 5, Paint()..color = AppTheme.primary);
  }

  void _drawOverheadPress(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    _drawFlatBench(canvas, cx - 28, cx + 28, h * 0.76, floorY);

    final neck = Offset(cx, h * 0.44);
    final head = Offset(cx, h * 0.34);
    final lSh = Offset(cx - 24, h * 0.48);
    final rSh = Offset(cx + 24, h * 0.48);
    final hip = Offset(cx, h * 0.74);

    final torso = Path()
      ..moveTo(lSh.dx, lSh.dy)
      ..lineTo(rSh.dx, rSh.dy)
      ..lineTo(cx + 14, hip.dy)
      ..lineTo(cx - 14, hip.dy)
      ..close();
    canvas.drawPath(torso, Paint()..color = _shirtColor);
    _drawHead(canvas, head, neck, radius: 10.5);

    _drawMuscleGlow(canvas, lSh, 13, t);
    _drawMuscleGlow(canvas, rSh, 13, t);

    final handY = h * 0.42 - t * 62;
    final lHand = Offset(cx - 42 + t * 14, handY);
    final rHand = Offset(cx + 42 - t * 14, handY);
    final lElbow = Offset(cx - 46 + t * 10, h * 0.54 - t * 32);
    final rElbow = Offset(cx + 46 - t * 10, h * 0.54 - t * 32);

    _drawMotionGuide(canvas, Offset(cx - 42, h * 0.40), Offset(cx - 28, h * 0.14));
    _drawMotionGuide(canvas, Offset(cx + 42, h * 0.40), Offset(cx + 28, h * 0.14));

    _drawCapsule(canvas, lSh, lElbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, lElbow, lHand, 5.5, 4.2, _skinFront);
    _drawCapsule(canvas, rSh, rElbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, rElbow, rHand, 5.5, 4.2, _skinFront);
    _drawDumbbell(canvas, lHand);
    _drawDumbbell(canvas, rHand);
  }

  void _drawLateralRaise(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final neck = Offset(cx, h * 0.30);
    final head = Offset(cx, h * 0.20);
    final lSh = Offset(cx - 22, h * 0.34);
    final rSh = Offset(cx + 22, h * 0.34);
    final hip = Offset(cx, h * 0.58);

    _drawCapsule(canvas, Offset(cx - 10, hip.dy), Offset(cx - 14, floorY - 6), 8, 5, _shortsColor);
    _drawCapsule(canvas, Offset(cx + 10, hip.dy), Offset(cx + 14, floorY - 6), 8, 5, _shortsColor);
    _drawShoe(canvas, Offset(cx - 14, floorY - 6), facingRight: false);
    _drawShoe(canvas, Offset(cx + 14, floorY - 6), facingRight: true);

    final torso = Path()
      ..moveTo(lSh.dx, lSh.dy)
      ..lineTo(rSh.dx, rSh.dy)
      ..lineTo(cx + 13, hip.dy)
      ..lineTo(cx - 13, hip.dy)
      ..close();
    canvas.drawPath(torso, Paint()..color = _shirtColor);
    _drawHead(canvas, head, neck, radius: 10.5);

    _drawMuscleGlow(canvas, lSh, 13, t);
    _drawMuscleGlow(canvas, rSh, 13, t);

    final angle = (math.pi / 2) * (1 - t);
    const armLen = 58.0;
    final lHand = Offset(
        lSh.dx - math.cos(angle) * armLen, lSh.dy + math.sin(angle) * armLen);
    final rHand = Offset(
        rSh.dx + math.cos(angle) * armLen, rSh.dy + math.sin(angle) * armLen);

    _drawMotionGuide(canvas, Offset(lSh.dx - 10, lSh.dy + 54), Offset(lSh.dx - 58, lSh.dy));
    _drawMotionGuide(canvas, Offset(rSh.dx + 10, rSh.dy + 54), Offset(rSh.dx + 58, rSh.dy));

    _drawCapsule(canvas, lSh, lHand, 6.5, 4.5, _skinFront);
    _drawCapsule(canvas, rSh, rHand, 6.5, 4.5, _skinFront);
    _drawDumbbell(canvas, lHand);
    _drawDumbbell(canvas, rHand);
  }

  void _drawFacePull(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.64;
    final pulley = Offset(w * 0.16, h * 0.30);

    canvas.drawLine(Offset(w * 0.16, 16), Offset(w * 0.16, floorY),
        Paint()..color = _metalDark..strokeWidth = 7);
    _drawPulley(canvas, pulley);

    final ankle = Offset(cx, floorY - 6);
    final hip = Offset(cx, floorY - 64);
    final shoulder = Offset(cx + 4, floorY - 116);
    final head = Offset(cx + 4, floorY - 134);

    _drawCapsule(canvas, hip, ankle, 9, 5, _shortsColor);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 9.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, shoulder, 14, t);
    _drawMotionGuide(canvas, Offset(cx - 50, floorY - 126), Offset(cx - 10, floorY - 126));

    final hand = Offset(cx - 50 + t * 38, floorY - 126);
    final elbow = Offset(cx - 18 + t * 36, floorY - 118);

    canvas.drawLine(pulley, hand,
        Paint()..color = AppTheme.accent..strokeWidth = 2.5);
    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    canvas.drawCircle(hand, 4.5, Paint()..color = AppTheme.primary);
  }

  void _drawSquat(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final ankle = Offset(cx, floorY - 6);
    final knee = Offset(cx - 12 - t * 22, floorY - 44 + t * 6);
    final hip = Offset(cx + 6 + t * 28, floorY - 86 + t * 42);
    final shoulder = Offset(cx - 2 + t * 8, floorY - 138 + t * 50);
    final head = Offset(shoulder.dx - 4, shoulder.dy - 17);

    _drawCapsule(canvas, hip, Offset(knee.dx + 6, knee.dy), 9, 6.5, _skinBack);
    _drawCapsule(canvas, hip, knee, 10.5, 7.5, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.8, 4.5, _skinFront);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12.5, 10.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset((knee.dx + hip.dx) / 2, (knee.dy + hip.dy) / 2), 17, t);
    _drawMotionGuide(canvas, Offset(cx + 4, floorY - 140), Offset(cx + 4, floorY - 88));
    _drawBarbellPlate(canvas, Offset(shoulder.dx + 4, shoulder.dy - 2), radius: 16);
  }

  void _drawRdl(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final ankle = Offset(cx, floorY - 6);
    final knee = Offset(cx - 6, floorY - 44);
    final hip = Offset(cx + t * 26, floorY - 86 + t * 8);
    final shoulder = Offset(cx - t * 44, floorY - 138 + t * 48);
    final head = Offset(shoulder.dx - 12 * t, shoulder.dy - 15 + t * 6);

    _drawCapsule(canvas, hip, knee, 10, 7, _shortsColor);
    _drawCapsule(canvas, knee, ankle, 6.8, 4.5, _skinFront);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12.5, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset((knee.dx + hip.dx) / 2 + 8, (knee.dy + hip.dy) / 2), 16, t);
    _drawMotionGuide(canvas, Offset(cx - 24, floorY - 88), Offset(cx - 42, floorY - 38));

    final hand = Offset(shoulder.dx + 4, shoulder.dy + 52);
    _drawCapsule(canvas, shoulder, hand, 6.5, 4.5, _skinFront);
    _drawBarbellPlate(canvas, hand, radius: 15);
  }

  void _drawLegPress(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    _drawCapsule(canvas, Offset(cx - 70, floorY - 64), Offset(cx - 30, floorY - 18), 6, 6, _padColor);
    _drawCapsule(canvas, Offset(cx - 30, floorY - 18), Offset(cx + 8, floorY - 18), 6, 6, _padColor);

    final hip = Offset(cx - 24, floorY - 26);
    final shoulder = Offset(cx - 56, floorY - 64);
    final head = Offset(cx - 68, floorY - 78);

    final foot = Offset(cx + 18 + t * 38, floorY - 68 - t * 32);
    final knee = Offset(cx - 6 + t * 20, floorY - 68 - t * 6);

    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);
    _drawCapsule(canvas, hip, knee, 10.5, 7.5, _shortsColor);
    _drawCapsule(canvas, knee, foot, 6.8, 4.5, _skinFront);

    _drawMuscleGlow(canvas, Offset((hip.dx + knee.dx) / 2, (hip.dy + knee.dy) / 2), 16, t);
    _drawMotionGuide(canvas, Offset(cx + 22, floorY - 72), Offset(cx + 60, floorY - 104));

    canvas.drawLine(
      Offset(foot.dx - 10, foot.dy + 20),
      Offset(foot.dx + 16, foot.dy - 22),
      Paint()
        ..color = AppTheme.primary
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawCalfRaise(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 30, floorY - 16, 60, 16),
        const Radius.circular(4),
      ),
      Paint()..color = _metalDark,
    );

    final lift = t * 18;
    final ankle = Offset(cx + 4, floorY - 20 - lift);
    final knee = Offset(cx + 2, floorY - 62 - lift);
    final hip = Offset(cx + 2, floorY - 104 - lift);
    final shoulder = Offset(cx + 2, floorY - 148 - lift);
    final head = Offset(cx + 2, floorY - 164 - lift);

    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, knee, ankle, 7, 4.5, _skinFront);
    _drawCapsule(canvas, hip, knee, 10, 7.5, _shortsColor);
    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset(cx + 8, floorY - 40 - lift), 13, t);
    _drawMotionGuide(canvas, Offset(cx + 34, floorY - 36), Offset(cx + 34, floorY - 64));
  }

  void _drawBicepCurl(Canvas canvas, double w, double h, double floorY, double t,
      {required bool isHammer}) {
    final cx = w * 0.5;
    final ankle = Offset(cx, floorY - 6);
    final hip = Offset(cx, floorY - 64);
    final shoulder = Offset(cx, floorY - 118);
    final head = Offset(cx, floorY - 136);

    _drawCapsule(canvas, hip, ankle, 9.5, 5, _shortsColor);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 9.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    final elbow = Offset(cx - 2, floorY - 78);
    _drawCapsule(canvas, shoulder, elbow, 6.8, 5.5, _skinFront);

    _drawMuscleGlow(canvas, Offset(cx - 10, floorY - 96), 13, t);

    final angle = (math.pi * 0.45) - (t * math.pi * 0.80);
    const forearmLen = 40.0;
    final hand = Offset(
      elbow.dx - math.cos(angle) * forearmLen,
      elbow.dy + math.sin(angle) * forearmLen,
    );

    _drawMotionGuide(
        canvas, Offset(elbow.dx - 16, elbow.dy + 34), Offset(elbow.dx - 30, elbow.dy - 26));

    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawDumbbell(canvas, hand, vertical: isHammer);
  }

  void _drawTricepPushdown(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.62;
    final pulley = Offset(w * 0.24, 22);

    canvas.drawLine(Offset(w * 0.24, 16), Offset(w * 0.24, floorY),
        Paint()..color = _metalDark..strokeWidth = 7);
    _drawPulley(canvas, pulley);

    final ankle = Offset(cx, floorY - 6);
    final hip = Offset(cx, floorY - 64);
    final shoulder = Offset(cx - 6, floorY - 116);
    final head = Offset(cx - 8, floorY - 134);

    _drawCapsule(canvas, hip, ankle, 9.5, 5, _shortsColor);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 9.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    final elbow = Offset(cx - 10, floorY - 78);
    _drawCapsule(canvas, shoulder, elbow, 6.8, 5.5, _skinFront);

    _drawMuscleGlow(canvas, Offset(cx - 1, floorY - 96), 13, t);

    final angle = -0.2 + (t * 1.48);
    final hand = Offset(
      elbow.dx - math.cos(angle) * 38,
      elbow.dy + math.sin(angle) * 38,
    );

    _drawMotionGuide(
        canvas, Offset(elbow.dx - 38, elbow.dy - 8), Offset(elbow.dx - 12, elbow.dy + 38));

    canvas.drawLine(pulley, hand,
        Paint()..color = AppTheme.accent..strokeWidth = 2.5);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    canvas.drawCircle(hand, 4.5, Paint()..color = AppTheme.primary);
  }

  void _drawOverheadTricep(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final ankle = Offset(cx, floorY - 6);
    final hip = Offset(cx, floorY - 64);
    final shoulder = Offset(cx, floorY - 114);
    final head = Offset(cx - 4, floorY - 132);

    _drawCapsule(canvas, hip, ankle, 9.5, 5, _shortsColor);
    _drawShoe(canvas, ankle, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 9.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    final elbow = Offset(cx + 5, floorY - 154);
    _drawCapsule(canvas, shoulder, elbow, 6.8, 5.5, _skinFront);

    _drawMuscleGlow(canvas, Offset(cx + 10, floorY - 134), 13, t);
    _drawMotionGuide(canvas, Offset(cx + 30, floorY - 130), Offset(cx + 8, floorY - 186));

    final hand = Offset(cx + 28 - t * 24, floorY - 128 - t * 58);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawDumbbell(canvas, hand);
  }

  void _drawCableCrunch(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.56;
    final pulley = Offset(w * 0.24, 22);

    canvas.drawLine(Offset(w * 0.24, 16), Offset(w * 0.24, floorY),
        Paint()..color = _metalDark..strokeWidth = 7);
    _drawPulley(canvas, pulley);

    final knee = Offset(cx, floorY - 6);
    final foot = Offset(cx + 38, floorY - 6);
    final hip = Offset(cx + 10, floorY - 48);
    final shoulder = Offset(cx - 6 - t * 28, floorY - 102 + t * 38);
    final head = Offset(shoulder.dx - 6 - t * 6, shoulder.dy - 15 + t * 10);

    _drawCapsule(canvas, foot, knee, 6, 6.5, _skinFront);
    _drawCapsule(canvas, knee, hip, 8.5, 10, _shortsColor);
    _drawCapsule(canvas, shoulder, hip, 12, 10, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    _drawMuscleGlow(canvas, Offset((hip.dx + shoulder.dx) / 2 - 4, (hip.dy + shoulder.dy) / 2 + 4), 16, t);

    final hand = Offset(head.dx - 4, head.dy + 6);
    canvas.drawLine(pulley, hand,
        Paint()..color = AppTheme.accent..strokeWidth = 2.5);
    _drawCapsule(canvas, shoulder, hand, 6, 4.5, _skinFront);
  }

  void _drawPlank(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final pulse = math.sin(t * math.pi);

    final ankle = Offset(cx + 74, floorY - 8);
    final hip = Offset(cx + 8, floorY - 40);
    final shoulder = Offset(cx - 50, floorY - 48);
    final elbow = Offset(cx - 50, floorY - 8);
    final hand = Offset(cx - 74, floorY - 8);
    final head = Offset(cx - 68, floorY - 54);

    _drawCapsule(canvas, ankle, hip, 5.5, 9.5, _shortsColor);
    _drawCapsule(canvas, hip, shoulder, 10, 12, _shirtColor);
    _drawCapsule(canvas, shoulder, elbow, 6.5, 5.5, _skinFront);
    _drawCapsule(canvas, elbow, hand, 5.5, 4.2, _skinFront);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    if (showGuides) {
      _drawMotionGuide(canvas, Offset(cx - 70, floorY - 52), Offset(cx + 76, floorY - 10));
    }
    _drawMuscleGlow(canvas, Offset(cx - 14, floorY - 42), 18, pulse);
  }

  void _drawInclineWalk(Canvas canvas, double w, double h, double floorY, double t) {
    final cx = w * 0.5;
    final beltStart = Offset(cx - 72, floorY - 30);
    final beltEnd = Offset(cx + 72, floorY - 4);

    _drawCapsule(canvas, beltStart, beltEnd, 6, 6, _metalDark);
    canvas.drawLine(Offset(cx - 60, floorY - 28), Offset(cx - 68, floorY - 98),
        Paint()..color = _metalDark..strokeWidth = 6..strokeCap = StrokeCap.round);
    canvas.drawLine(Offset(cx - 74, floorY - 98), Offset(cx - 52, floorY - 92),
        Paint()..color = AppTheme.primary..strokeWidth = 5..strokeCap = StrokeCap.round);

    final stride = (t - 0.5) * 36;
    final hip = Offset(cx, floorY - 72);
    final shoulder = Offset(cx - 4, floorY - 122);
    final head = Offset(cx - 6, floorY - 138);

    final ankle1 = Offset(cx + stride, floorY - 20 + (stride * 0.17));
    final ankle2 = Offset(cx - stride, floorY - 20 - (stride * 0.17));

    _drawCapsule(canvas, hip, ankle2, 8.5, 4.8, _skinBack);
    _drawCapsule(canvas, hip, ankle1, 9.5, 5, _shortsColor);
    _drawShoe(canvas, ankle1, facingRight: false);
    _drawCapsule(canvas, shoulder, hip, 12, 9.5, _shirtColor);
    _drawHead(canvas, head, shoulder, radius: 10.5);

    final hand = Offset(cx - 4 - stride * 0.75, floorY - 82);
    _drawCapsule(canvas, shoulder, hand, 6.5, 4.5, _skinFront);
    _drawMuscleGlow(canvas, Offset(cx - 2, floorY - 48), 16, t);
  }

  @override
  bool shouldRepaint(covariant _ProExercisePainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.type != type ||
        oldDelegate.showGuides != showGuides;
  }
}
