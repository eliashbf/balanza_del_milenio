import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:balanza_del_milenio/card_data.dart';
import 'package:balanza_del_milenio/fullscreen_image_viewer.dart';

class SearchScreen extends StatefulWidget {
  final List<CardData> results;
  final bool isLoading;
  final String? errorMessage;
  final double dolarValue;
  final ThemeMode themeMode;
  final Future<void> Function(String) onSearch;
  final Function(double) onDolarChanged;
  final VoidCallback onThemeChanged;

  const SearchScreen({
    super.key,
    required this.results,
    required this.isLoading,
    required this.errorMessage,
    required this.dolarValue,
    required this.themeMode,
    required this.onSearch,
    required this.onDolarChanged,
    required this.onThemeChanged,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _dolarController = TextEditingController();
  bool _isDolarInputVisible = false;

  @override
  void initState() {
    super.initState();
    _dolarController.text = widget.dolarValue.toStringAsFixed(0);
  }

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dolarValue != oldWidget.dolarValue) {
      _dolarController.text = widget.dolarValue.toStringAsFixed(0);
    }
  }

  Future<void> _launchURL(String? urlString) async {
    if (urlString == null) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir el enlace: $urlString')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _dolarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Precios Troll & Toad'),
        actions: [
          IconButton(
            icon: Icon(
              widget.themeMode == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: widget.onThemeChanged,
            tooltip: 'Cambiar tema',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => widget.onSearch(_searchController.text),
                ),
              ),
              onSubmitted: widget.onSearch,
            ),
            const SizedBox(height: 10),
            _buildDolarInputWidget(),
            const SizedBox(height: 10),
            Expanded(child: _buildResults()),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Hecho por Apul ',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                FaIcon(
                  FontAwesomeIcons.octopusDeploy,
                  color: Colors.purpleAccent,
                  size: 16.0,
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildDolarInputWidget() {
    return Align(
      alignment: Alignment.centerRight,
      child:
          _isDolarInputVisible
              ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 100,
                    child: TextField(
                      controller: _dolarController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Valor Dólar',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () {
                      final newValue = double.tryParse(_dolarController.text);
                      if (newValue != null && newValue > 0) {
                        widget.onDolarChanged(newValue);
                        setState(() {
                          _isDolarInputVisible = false;
                        });
                        FocusScope.of(context).unfocus();
                      }
                    },
                  ),
                ],
              )
              : InkWell(
                onTap: () {
                  setState(() {
                    _isDolarInputVisible = true;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8.0,
                    horizontal: 4.0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Valor Dólar: ${widget.dolarValue.toStringAsFixed(0)}',
                      ),
                      const Icon(Icons.expand_more),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildResults() {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.errorMessage != null) {
      return Center(
        child: Text(widget.errorMessage!, textAlign: TextAlign.center),
      );
    }
    if (widget.results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/icon.png', width: 150),
            const SizedBox(height: 20),
            const Text('Busca cartas por nombre o código.'),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: widget.results.length,
      itemBuilder: (context, index) {
        final card = widget.results[index];
        String clpPriceFormatted = '';
        final usdPriceDouble = double.tryParse(card.price.replaceAll('\$', ''));
        if (usdPriceDouble != null) {
          final clpPrice = usdPriceDouble * widget.dolarValue;
          clpPriceFormatted = NumberFormat.currency(
            locale: 'es_CL',
            symbol: '',
            decimalDigits: 0,
          ).format(clpPrice);
        }
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    if (card.image != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  FullScreenImageViewer(imageUrl: card.image!),
                        ),
                      );
                    }
                  },
                  child: SizedBox(
                    width: 70,
                    height: 100,
                    child:
                        card.image != null
                            ? Image.network(
                              card.image!,
                              fit: BoxFit.contain,
                              loadingBuilder:
                                  (context, child, progress) =>
                                      progress == null
                                          ? child
                                          : const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                              errorBuilder:
                                  (context, error, stackTrace) => const Icon(
                                    Icons.image_not_supported,
                                    size: 50,
                                  ),
                            )
                            : const Icon(Icons.image_not_supported, size: 50),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        card.product ?? 'N/A',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        card.code,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        card.edition,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Row(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                card.price,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (clpPriceFormatted.isNotEmpty)
                                Text(
                                  '(\$${clpPriceFormatted.trim()})',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                            ],
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _launchURL(card.link),
                            child: const Text('Ver en Troll'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
