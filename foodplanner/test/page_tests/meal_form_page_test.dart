import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodplanner/pages/add_meal_form_page.dart';
import 'package:mockito/annotations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:foodplanner/components/button.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';


@GenerateMocks([http.Client])
void main() {

  MealFormPage createWidgetUnderTest() {
    return MealFormPage(
    );
  }
  group('MealFormPage ', () {
    group('contains widget: ', () {
      testWidgets('TextField prompt', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(home: createWidgetUnderTest()),
        );
        expect(find.text('Navn på madpakke'), findsOneWidget);
      });
      testWidgets('Navn fx. "Rugbrød med ost og grønt"', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(home: createWidgetUnderTest()),
        );
        expect(find.byType(TextField), findsOneWidget);
      });
      testWidgets('Button prompt', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(home: createWidgetUnderTest()),
        );
        expect(find.text('Fjern eller tilføj ingredienser'), findsOneWidget);
        await tester.tap(find.text('Fjern eller tilføj ingredienser'));
      });
      testWidgets('create meal button', (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(home: createWidgetUnderTest()),
        );
        expect(find.text('Opret madpakke'), findsAtLeastNWidgets(1));
      });
    });
  });
  group('navigates to:', () {
    testWidgets('CameraPage', (WidgetTester tester) async {
      const storageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      messenger.setMockMethodCallHandler(storageChannel, (call) async {
        if (call.method != 'read') return null;

        final args = call.arguments as Map<Object?, Object?>;
        return switch (args['key']) {
          '_selectedDate' => DateFormat('yyyy-MM-dd').format(DateTime.now()),
          'jwtToken' => 'test-token',
          _ => null,
        };
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(storageChannel, null);
      });
      
      final mockClient = MockClient((request) async {
        return http.Response('{"id": 1}', 200);
      });
      addTearDown(mockClient.close);

      await http.runWithClient(() async {
        await tester.pumpWidget(
          MaterialApp(home: createWidgetUnderTest()),
        );
        await tester.pumpAndSettle();

        final createButton =
            find.widgetWithText(CustomButton, 'Opret madpakke');
        await tester.ensureVisible(createButton);
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        expect(
          find.text('Vil du tilføje et billede af madpakken?'),
          findsOneWidget,
        );

        await tester.tap(find.text('Nej'));
        await tester.pumpAndSettle();
      }, () => mockClient);
    });

testWidgets('AddIngredientPage', (WidgetTester tester) async {
  const storageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(storageChannel, (call) async {
    if (call.method != 'read') return null;

    final args = call.arguments as Map<Object?, Object?>;
    return switch (args['key']) {
      '_selectedDate' => DateFormat('yyyy-MM-dd').format(DateTime.now()),
      'jwtToken' => 'test-token',
      _ => null,
    };
  });
  addTearDown(() {
    messenger.setMockMethodCallHandler(storageChannel, null);
  });

  final mockClient = MockClient((request) async {
    if (request.url.path.endsWith('/api/Ingredients/getAllByUser')) {
      return http.Response('[]', 200);
    }
    return http.Response('',404);
  });
  addTearDown(mockClient.close);

  await http.runWithClient(() async {
    await tester.pumpWidget(MaterialApp(home: createWidgetUnderTest()));

    final button = find.text('Fjern eller tilføj ingredienser');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('Ingredienser'), findsOneWidget);
    expect(find.text('Vælg ingredienser'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Tilføj ingrediens'), findsOneWidget);
  }, () => mockClient);
});});}