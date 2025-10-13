import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

class AIResultView extends StatefulWidget {
  final String recommendation;
  final List<Uint8List> images;

  const AIResultView({
    super.key,
    required this.recommendation,
    required this.images,
  });

  @override
  State<AIResultView> createState() => _AIResultViewState();
}

class _AIResultViewState extends State<AIResultView> {
  bool _isFavorite = false;
  bool _modalVisible = false;

  String truncateText(String text, {int maxChars = 180}) {
    if (text.isEmpty) return '';
    return text.length > maxChars ? '${text.substring(0, maxChars)}...' : text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Outfit generado por Wink ✨",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Imagen principal con borde y corazón flotante
            Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFF8836F), width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: widget.images.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            widget.images[0],
                            width: 300,
                            height: 360,
                            fit: BoxFit.cover,
                          ),
                        )
                      : SizedBox(
                          width: 300,
                          height: 360,
                          child: Center(
                            child: Text(
                              "❌ No se generó imagen",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => setState(() => _isFavorite = !_isFavorite),
                    child: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.red : Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Texto de descripción resumido en español
            Text(
              truncateText(widget.recommendation),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Título Sugerencia de Prendas
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Sugerencia de Prendas",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),

            // Card de sugerencia tipo RN
            _buildSuggestionCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              "assets/images/products/product2.png",
              width: 60,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Pull and Bear",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  "\$24.90",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFF8836F)),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF8836F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => setState(() => _modalVisible = true),
                  child: const Text("Ver Tienda"),
                ),
              ],
            ),
          ),
          // // Modal de opciones de escaneo
          // _modalVisible
          //     ? _buildScanModal()
          //     : const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildScanModal() {
    return GestureDetector(
      onTap: () => setState(() => _modalVisible = false),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Escanear modelo",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB6C1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    setState(() => _modalVisible = false);
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (_) => const ScanScreen()));
                  },
                  child: const Text("Opción básica"),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB6C1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    setState(() => _modalVisible = false);
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (_) => const AdvancedScanScreen()));
                  },
                  child: const Text("Opción avanzada"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
