import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mydompetkilat/main.dart';
import 'package:mydompetkilat/screens/startup_screen.dart';

void main() {
  testWidgets('Startup waits for initialization, not an artificial timer', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      AppStartup(
        initialize: () {
          calls++;
          return pending.future;
        },
        ready: const MaterialApp(home: Text('Siap')),
      ),
    );
    expect(calls, 1);
    expect(find.text('Menyiapkan catatan keuanganmu…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Siap'), findsNothing);
    pending.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Siap'), findsOneWidget);
    expect(find.byType(StartupScreen), findsNothing);
  });

  testWidgets('Failure offers retry without exposing storage errors', (
    tester,
  ) async {
    var calls = 0;
    final retry = Completer<void>();
    await tester.pumpWidget(
      AppStartup(
        initialize: () async {
          calls++;
          if (calls == 1) throw StateError('private storage path');
          await retry.future;
        },
        ready: const MaterialApp(home: Text('Siap')),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isStateError);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.textContaining('private storage'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(calls, 2);
    expect(find.text('Coba lagi'), findsNothing);
    retry.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('Siap'), findsOneWidget);
  });

  testWidgets('Completing after disposal does not update unmounted startup', (
    tester,
  ) async {
    final pending = Completer<void>();
    await tester.pumpWidget(AppStartup(initialize: () => pending.future));
    await tester.pumpWidget(const SizedBox());
    pending.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Loading fits small screens, large text and reduced motion', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 480),
            disableAnimations: true,
            textScaler: TextScaler.linear(2),
          ),
          child: StartupScreen(onRetry: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<AnimatedLoadingMascot>(find.byType(AnimatedLoadingMascot))
          .animate,
      isFalse,
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0,
    );
  });

  testWidgets('Animation can stop and restart when motion preference changes', (
    tester,
  ) async {
    Widget mascot(bool animate) =>
        MaterialApp(home: AnimatedLoadingMascot(animate: animate));
    await tester.pumpWidget(mascot(true));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpWidget(mascot(false));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(mascot(true));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
