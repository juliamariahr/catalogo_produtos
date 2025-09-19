// Test file for the Catálogo de Produtos Flutter app.
//
// This file contains widget tests for the main application components.
// To run tests, use: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catalogo_produtos_flutter/main.dart';

void main() {
  testWidgets('App should load main components', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CatalogoProdutosApp());

    // Just pump once to build the initial widget tree
    await tester.pump();

    // Verify that the app bar is present with the correct title
    expect(find.text('Catálogo de Produtos'), findsOneWidget);

    // Verify that the floating action button is present
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('App should have proper theme colors', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CatalogoProdutosApp());
    await tester.pump();

    // Find the MaterialApp widget
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));

    // Verify that the theme uses pink colors
    expect(materialApp.theme?.colorScheme.primary, const Color(0xFFE8B4CB));
  });
}
