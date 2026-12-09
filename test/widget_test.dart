import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/community/screens/community_screen.dart';
import 'package:gym_app/features/member/my_workouts/screens/all_workouts_screen.dart';
import 'package:gym_app/features/onboarding/presentation/screens/onboardscreeen.dart';
import 'package:gym_app/features/profile/screens/subscription_screen.dart';
import 'package:gym_app/main.dart';

void main() {
  testWidgets('Splash screen renders logo image and transitions to Onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GYMApp());
    expect(find.byType(Image), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Welcome to PureMove\nFitness app'), findsOneWidget);
  });

  testWidgets('AllWorkoutsScreen filters categories cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AllWorkoutsScreen()));
    expect(find.text('All Workouts'), findsOneWidget);
    expect(find.text('HIIT'), findsOneWidget);
    expect(find.text('Yoga'), findsOneWidget);
    expect(find.text('Strength'), findsOneWidget);

    await tester.tap(find.text('Yoga'));
    await tester.pump();
    expect(find.text('Yoga'), findsOneWidget);
  });

  testWidgets('CommunityScreen toggles Leaderboard and Challenges',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CommunityScreen()));
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Your Score: 220'), findsOneWidget);

    await tester.tap(find.text('Challenge'));
    await tester.pump();
    expect(find.text('Challenges'), findsOneWidget);
  });

  testWidgets('SubscriptionScreen renders plans and Subscribe Now button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SubscriptionScreen()));
    expect(find.text('Get PureMove Pro'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Subscribe Now'), findsOneWidget);
  });
}
