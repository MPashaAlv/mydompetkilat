import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui.dart';

/// Shown only while real initialization is pending; never imposes a delay.
class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key, this.failed = false, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, constraints.maxHeight - 48),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: AnimatedLoadingMascot(
                          animate: !failed && !reducedMotion,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'my',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const TextSpan(text: 'dompet'),
                            const TextSpan(
                              text: 'kilat',
                              style: TextStyle(color: gold),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Catat keuangan, langkah demi langkah.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (!failed)
                        SizedBox(
                          width: 160,
                          child: LinearProgressIndicator(
                            // A static indicator avoids continuous motion when
                            // the user requests reduced animations.
                            value: reducedMotion ? 0 : null,
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(8),
                            semanticsLabel: 'Menyiapkan aplikasi',
                          ),
                        ),
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          failed
                              ? 'Data lokal belum bisa dibuka.\nSilakan coba lagi.'
                              : 'Menyiapkan catatan keuanganmu…',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: failed
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (failed) ...[
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Native Flutter animation keeps the existing transparent mascot artwork
/// intact. No video decoder, network request, or runtime animation package.
class AnimatedLoadingMascot extends StatefulWidget {
  const AnimatedLoadingMascot({super.key, this.animate = true});

  final bool animate;

  @override
  State<AnimatedLoadingMascot> createState() => _AnimatedLoadingMascotState();
}

class _AnimatedLoadingMascotState extends State<AnimatedLoadingMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(AnimatedLoadingMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate == widget.animate) return;
    if (widget.animate) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: 260,
      height: 260,
      child: AnimatedBuilder(
        animation: _controller,
        child: Image.asset(
          mascotAsset,
          width: 230,
          height: 230,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) =>
              const Icon(Icons.savings_rounded, size: 140, color: teal),
        ),
        builder: (context, child) {
          final wave = math.sin(_controller.value * math.pi * 2);
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: .07),
                ),
              ),
              Positioned(
                bottom: 10,
                child: Transform.scale(
                  scaleX: 1 - wave * .08,
                  child: Container(
                    width: 110,
                    height: 12,
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, -5 * wave),
                child: Transform.rotate(angle: wave * .025, child: child),
              ),
              Positioned(
                top: 26 + wave * 4,
                right: 20,
                child: Transform.rotate(
                  angle: wave * .12,
                  child: const Icon(Icons.auto_awesome, color: gold, size: 24),
                ),
              ),
              Positioned(
                left: 18,
                bottom: 64 - wave * 4,
                child: const Icon(Icons.add_rounded, color: teal, size: 20),
              ),
            ],
          );
        },
      ),
    ),
  );
}
