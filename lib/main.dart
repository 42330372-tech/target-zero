import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const TargetZeroApp());

class TargetZeroApp extends StatelessWidget {
  const TargetZeroApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Target Zero',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B0E13),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFEF4148),
            brightness: Brightness.dark,
          ),
        ),
        home: const TargetZeroHome(),
      );
}

enum Screen { intro, game, results }

class TargetZeroHome extends StatefulWidget {
  const TargetZeroHome({super.key});

  @override
  State<TargetZeroHome> createState() => _TargetZeroHomeState();
}

class _TargetZeroHomeState extends State<TargetZeroHome> {
  static const roundMs = 30000;
  final random = Random();
  Timer? timer;
  Screen screen = Screen.intro;
  DateTime started = DateTime.now();
  DateTime targetStarted = DateTime.now();
  Offset targetPosition = const Offset(.5, .5);

  int remainingMs = roundMs;
  int score = 0;
  int hits = 0;
  int misses = 0;
  int combo = 0;
  int bestCombo = 0;
  int reactionTotal = 0;

  int get attempts => hits + misses;
  double get accuracy => attempts == 0 ? 0 : hits / attempts * 100;
  int get averageReaction => hits == 0 ? 0 : (reactionTotal / hits).round();
  int get targetLifetime => max(850, 1800 - (hits ~/ 4) * 120);
  double get targetSize => max(44.0, 76.0 - (hits ~/ 4) * 5.0);
  String get timeText => '00:${(remainingMs / 1000).ceil().toString().padLeft(2, '0')}';

  void spawnTarget([DateTime? now]) {
    targetStarted = now ?? DateTime.now();
    targetPosition = Offset(.08 + random.nextDouble() * .84,
        .10 + random.nextDouble() * .80);
  }

  void startGame() {
    timer?.cancel();
    setState(() {
      screen = Screen.game;
      remainingMs = roundMs;
      score = hits = misses = combo = bestCombo = reactionTotal = 0;
      started = DateTime.now();
      spawnTarget(started);
    });

    timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final now = DateTime.now();
      final elapsed = now.difference(started).inMilliseconds;
      if (elapsed >= roundMs) {
        finishGame();
        return;
      }
      if (now.difference(targetStarted).inMilliseconds >= targetLifetime) {
        setState(() {
          misses++;
          combo = 0;
          spawnTarget(now);
          remainingMs = roundMs - elapsed;
        });
      } else {
        setState(() => remainingMs = roundMs - elapsed);
      }
    });
  }

  void hitTarget() {
    if (screen != Screen.game) return;
    final reaction = DateTime.now().difference(targetStarted).inMilliseconds;
    setState(() {
      hits++;
      combo++;
      bestCombo = max(bestCombo, combo);
      reactionTotal += reaction;
      score += 100 + max(0, 500 - reaction) ~/ 10 + (combo - 1) * 5;
      spawnTarget();
    });
  }

  void finishGame() {
    timer?.cancel();
    timer = null;
    if (!mounted) return;
    setState(() {
      remainingMs = 0;
      screen = Screen.results;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    header(),
                    const SizedBox(height: 22),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: switch (screen) {
                          Screen.intro => introView(),
                          Screen.game => gameView(),
                          Screen.results => resultsView(),
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget header() => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF202631),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.gps_fixed, color: Color(0xFFEF4148)),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TARGET ZERO',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 15)),
              Text('PRECISION TRAINING',
                  style: TextStyle(
                      color: Color(0xFF8993A3),
                      fontSize: 9,
                      letterSpacing: 1.5)),
            ],
          ),
          const Spacer(),
          const Chip(
            avatar: Icon(Icons.circle, size: 8, color: Color(0xFF63D69A)),
            label: Text('OFFLINE MODE'),
            visualDensity: VisualDensity.compact,
          ),
        ],
      );

  Widget footer() => const Row(
        children: [
          Text('CSCI 410  /  TARGET ZERO',
              style: TextStyle(
                  color: Color(0xFF667182),
                  fontSize: 9,
                  letterSpacing: 1)),
          Spacer(),
          Text('PRECISION. SPEED. ACCURACY.',
              style: TextStyle(
                  color: Color(0xFF667182),
                  fontSize: 9,
                  letterSpacing: 1)),
        ],
      );

  Widget introView() => SingleChildScrollView(
        key: const ValueKey('intro'),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                const SizedBox(height: 22),
                const TargetMark(size: 105),
                const SizedBox(height: 25),
                const Text('LOCK IN YOUR\nPRECISION.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 42,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.5)),
                const SizedBox(height: 14),
                const Text(
                  'A 30-second reflex challenge. Find the target, hit it fast, and build your score.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Color(0xFF9AA5B4), fontSize: 14, height: 1.6),
                ),
                const SizedBox(height: 26),
                const Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    InfoChip(icon: Icons.timer_outlined, text: '30 SECONDS'),
                    InfoChip(icon: Icons.ads_click, text: 'RANDOM TARGETS'),
                    InfoChip(icon: Icons.trending_up, text: 'RISING DIFFICULTY'),
                  ],
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171C25),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF303846)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HOW TO PLAY',
                          style: TextStyle(
                              color: Color(0xFFEF4148),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5)),
                      SizedBox(height: 14),
                      Instruction(number: '01', text: 'Wait for a target to appear.'),
                      Instruction(number: '02', text: 'Tap or click it before it disappears.'),
                      Instruction(number: '03', text: 'Hit as many targets as possible before time runs out.'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 250,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: startGame,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('START CHALLENGE',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4148),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('No account required  •  No internet required',
                    style: TextStyle(color: Color(0xFF697486), fontSize: 11)),
              ],
            ),
          ),
        ),
      );

  Widget gameView() => Column(
        key: const ValueKey('game'),
        children: [
          Row(
            children: [
              GameStat(label: 'SCORE', value: '$score'),
              const SizedBox(width: 8),
              GameStat(label: 'HITS', value: '$hits'),
              const SizedBox(width: 8),
              GameStat(label: 'MISSES', value: '$misses'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A171D),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(timeText,
                    style: const TextStyle(
                        color: Color(0xFFFF6B72),
                        fontSize: 18,
                        fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: remainingMs / roundMs,
              minHeight: 5,
              backgroundColor: const Color(0xFF2B3442),
              color: const Color(0xFFEF4148),
            ),
          ),
          const SizedBox(height: 13),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              final d = min(targetSize, min(c.maxWidth, c.maxHeight) * .28);
              final left = (targetPosition.dx * c.maxWidth - d / 2)
                  .clamp(0.0, max(0.0, c.maxWidth - d)).toDouble();
              final top = (targetPosition.dy * c.maxHeight - d / 2)
                  .clamp(0.0, max(0.0, c.maxHeight - d)).toDouble();
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    const Positioned.fill(child: CustomPaint(painter: GridPainter())),
                    Positioned(
                      left: 14,
                      top: 14,
                      child: Text('COMBO  $combo',
                          style: const TextStyle(
                              color: Color(0xFF9AA5B4),
                              fontSize: 10,
                              letterSpacing: 1)),
                    ),
                    Positioned(
                      right: 14,
                      top: 14,
                      child: Text('TARGET WINDOW  ${(targetLifetime / 1000).toStringAsFixed(2)}s',
                          style: const TextStyle(
                              color: Color(0xFF697486), fontSize: 9)),
                    ),
                    Positioned(
                      left: left,
                      top: top,
                      child: GestureDetector(
                        onTap: hitTarget,
                        child: TargetMark(size: d),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          const Text('HIT THE RED TARGET  •  MISSED TARGETS RESET YOUR COMBO',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF8993A3),
                  fontSize: 9,
                  letterSpacing: .8)),
        ],
      );

  Widget resultsView() {
    final rating = accuracy >= 90 && averageReaction > 0 && averageReaction < 450
        ? 'ELITE'
        : accuracy >= 75
            ? 'SHARP'
            : accuracy >= 50
                ? 'IMPROVING'
                : 'KEEP PRACTICING';

    return SingleChildScrollView(
      key: const ValueKey('results'),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              const SizedBox(height: 18),
              const Icon(Icons.flag_circle_outlined,
                  color: Color(0xFFEF4148), size: 48),
              const SizedBox(height: 10),
              const Text('ROUND COMPLETE',
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(rating,
                  style: const TextStyle(
                      color: Color(0xFF63D69A),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2)),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF171C25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF303846)),
                ),
                child: Column(
                  children: [
                    const Text('FINAL SCORE',
                        style: TextStyle(
                            color: Color(0xFF8993A3),
                            letterSpacing: 2,
                            fontSize: 10)),
                    Text('$score',
                        style: const TextStyle(
                            fontSize: 48, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ResultMetric(label: 'ACCURACY', value: '${accuracy.toStringAsFixed(0)}%', color: const Color(0xFF63D69A)),
                        ResultMetric(label: 'AVG. REACTION', value: hits == 0 ? '--' : '$averageReaction ms', color: const Color(0xFF75AEFF)),
                        ResultMetric(label: 'HITS', value: '$hits', color: Colors.white),
                        ResultMetric(label: 'MISSES', value: '$misses', color: const Color(0xFFFFC759)),
                        ResultMetric(label: 'BEST COMBO', value: '$bestCombo', color: const Color(0xFFEF8186)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 190,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: startGame,
                      icon: const Icon(Icons.replay),
                      label: const Text('PLAY AGAIN'),
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4148)),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => screen = Screen.intro),
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('MAIN MENU'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TargetMark extends StatelessWidget {
  const TargetMark({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0x22EF4148),
            border: Border.all(color: const Color(0xFFEF4148), width: 2.5),
            boxShadow: const [
              BoxShadow(color: Color(0x44EF4148), blurRadius: 18, spreadRadius: 2),
            ],
          ),
          child: Center(
            child: Container(
              width: size * .64,
              height: size * .64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Container(
                  width: size * .22,
                  height: size * .22,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Color(0xFFEF4148)),
                ),
              ),
            ),
          ),
        ),
      );
}

class InfoChip extends StatelessWidget {
  const InfoChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Chip(
        avatar: Icon(icon, size: 15, color: const Color(0xFFEF6269)),
        label: Text(text,
            style: const TextStyle(fontSize: 9, letterSpacing: .5)),
        side: const BorderSide(color: Color(0xFF303846)),
        backgroundColor: const Color(0xFF171C25),
      );
}

class Instruction extends StatelessWidget {
  const Instruction({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(number,
                style: const TextStyle(
                    color: Color(0xFFEF4148), fontWeight: FontWeight.w900)),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}

class GameStat extends StatelessWidget {
  const GameStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFF171C25),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2B3442)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF8993A3),
                      fontSize: 8,
                      letterSpacing: .8)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      );
}

class ResultMetric extends StatelessWidget {
  const ResultMetric(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 120,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF0B0E13),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF303846)),
        ),
        child: Column(
          children: [
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF8993A3), fontSize: 8)),
            const SizedBox(height: 7),
            FittedBox(
              child: Text(value,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w900, fontSize: 16)),
            ),
          ],
        ),
      );
}

class GridPainter extends CustomPainter {
  const GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF10151D));
    final paint = Paint()
      ..color = const Color(0xFF222B37)
      ..strokeWidth = .7;
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final ring = Paint()
      ..color = const Color(0xFF293341)
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, min(size.width, size.height) * .22, ring);
    canvas.drawCircle(center, min(size.width, size.height) * .36, ring);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
