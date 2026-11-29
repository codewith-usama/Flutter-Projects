import 'package:expiry_box/domain/local_date.dart';
import 'package:expiry_box/domain/models.dart';
import 'package:expiry_box/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty home explains value and offers item creation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            items: const [],
            now: DateTime(2026, 9, 19),
            onAdd: () {},
            onOpen: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Nothing expires unnoticed'), findsOneWidget);
    expect(find.text('Add first item'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('groups dated items without overflow at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime(2026, 9, 19);
    ExpiryItem item(
      String id,
      String title,
      ItemCategory category,
      LocalDate date,
    ) => ExpiryItem(
      id: id,
      title: title,
      category: category,
      expiryDate: date,
      createdAt: now,
      updatedAt: now,
    );
    final items = [
      item(
        '1',
        'Expired passport',
        ItemCategory.document,
        const LocalDate(2026, 9, 10),
      ),
      item(
        '2',
        'Car insurance',
        ItemCategory.insurance,
        const LocalDate(2026, 9, 20),
      ),
      item(
        '3',
        'Laptop warranty',
        ItemCategory.warranty,
        const LocalDate(2026, 10, 5),
      ),
      item(
        '4',
        'Professional certification',
        ItemCategory.certification,
        const LocalDate(2027, 1, 1),
      ),
    ];
    String? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(
            body: HomeScreen(
              items: items,
              now: now,
              onAdd: () {},
              onOpen: (value) => opened = value,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Overdue'), findsWidgets);
    expect(find.text('Next 7 days'), findsWidgets);
    expect(find.text('Next 30 days'), findsOneWidget);
    await tester.tap(find.text('Expired passport'));
    expect(opened, '1');
    await tester.scrollUntilVisible(find.text('Later'), 300);
    expect(find.text('Later'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
