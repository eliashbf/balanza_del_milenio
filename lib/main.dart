import 'package:flutter/material.dart';
import 'package:balanza_del_milenio/troll_and_toad.dart';
import 'package:balanza_del_milenio/card_data.dart';
import 'package:balanza_del_milenio/app_themes.dart';
import 'package:balanza_del_milenio/search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  List<CardData> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _dolarValue = 900.0;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _performSearch(String searchTerm) async {
    if (searchTerm.isEmpty) return;
    setState(() {
      _isLoading = true;
      _results = [];
      _errorMessage = null;
    });
    try {
      final html = await downloadSearchHtml(searchTerm);
      if (html != null) {
        final data = extractCardsData(html);
        setState(() {
          _results = data;
          if (data.isEmpty) {
            _errorMessage = "No se encontraron resultados para '$searchTerm'.";
          }
        });
      } else {
        setState(() {
          _errorMessage = "No se pudo contactar al servidor.";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Ocurrió un error inesperado.";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateDolarValue(double newValue) {
    setState(() {
      _dolarValue = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: Key(_themeMode.toString()),
      title: 'Precios Troll & Toad',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: _themeMode,
      home: SearchScreen(
        results: _results,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        dolarValue: _dolarValue,
        themeMode: _themeMode,
        onSearch: _performSearch,
        onDolarChanged: _updateDolarValue,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}
