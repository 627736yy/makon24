import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uytop/core/app_theme.dart';
import 'package:uytop/features/auth/auth_screen.dart';
import 'package:uytop/models/property.dart';
import 'package:uytop/widgets/common.dart';
import 'package:uytop/widgets/property_card.dart';

Widget _wrap(Widget child) => MaterialApp(theme: buildAppTheme(), home: Scaffold(body: child));

void main() {
  testWidgets('rasmsiz e‘lon kartasida placeholder chiqadi (begona rasm emas)', (tester) async {
    const property = Property(
      id: 1,
      title: 'Rasmsiz kvartira',
      price: 650000000,
      propertyType: 'SALE',
      category: 'APARTMENT',
      city: 'Urganch',
      address: 'Markaz',
      rooms: 3,
      area: 85.5,
    );
    await tester.pumpWidget(_wrap(SingleChildScrollView(
      child: PropertyCard(property: property, onTap: () {}),
    )));

    expect(find.text('Rasmsiz kvartira'), findsOneWidget);
    expect(find.text('650 000 000 soʻm'), findsOneWidget);
    expect(find.text('Rasm yoʻq'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.text('85.5 m²'), findsOneWidget);
    expect(find.text('3 xona'), findsOneWidget);
  });

  testWidgets('ErrorView "Qayta urinish" tugmasi ishlaydi', (tester) async {
    var retried = 0;
    await tester.pumpWidget(_wrap(ErrorView(message: 'Server bilan bogʻlanib boʻlmadi', onRetry: () => retried++)));
    await tester.tap(find.text('Qayta urinish'));
    expect(retried, 1);
  });

  testWidgets('EmptyView harakat tugmasi', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(EmptyView(
      icon: Icons.inbox,
      title: 'Boʻsh',
      actionLabel: 'Eʼlon joylash',
      onAction: () => tapped = true,
    )));
    await tester.tap(find.text('Eʼlon joylash'));
    expect(tapped, isTrue);
  });

  testWidgets('Login formasi bo‘sh maydonlarda o‘zbekcha xato ko‘rsatadi', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(), home: const AuthScreen()));
    await tester.tap(find.widgetWithText(FilledButton, 'Kirish'));
    await tester.pump();
    expect(find.text('Telefon raqamni toʻgʻri kiriting'), findsOneWidget);
    expect(find.text('Parol kamida 8 ta belgidan iborat boʻlsin'), findsOneWidget);

    // Ro'yxatdan o'tish rejimida ism maydoni paydo bo'ladi.
    await tester.tap(find.text('Roʻyxatdan oʻtish').first);
    await tester.pumpAndSettle();
    expect(find.text('Toʻliq ismingiz'), findsOneWidget);
  });
}
