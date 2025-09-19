import 'package:flutter/material.dart';
import 'screens/product_list_screen.dart';

void main() {
  runApp(const CatalogoProdutosApp());
}

class CatalogoProdutosApp extends StatelessWidget {
  const CatalogoProdutosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Produtos',
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: const Color(0xFFE8B4CB),
              brightness: Brightness.light,
            ).copyWith(
              primary: const Color(0xFFE8B4CB),
              secondary: const Color(0xFFF2C2D0),
              surface: const Color(0xFFFDF2F8),
              onPrimary: Colors.white,
              onSecondary: const Color(0xFF4A1A2C),
              onSurface: const Color(0xFF4A1A2C),
            ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE8B4CB),
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: Color(0x40E8B4CB),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFD4949D),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE8B4CB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFDF2F8),
          elevation: 2,
          shadowColor: const Color(0x20E8B4CB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFDF2F8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8B4CB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE8B4CB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD4949D), width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFF4A1A2C)),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFFE8B4CB),
          contentTextStyle: TextStyle(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
      ),
      home: const ProductListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
