import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyOutfitsView extends StatefulWidget {
  const MyOutfitsView({super.key});

  @override
  State<MyOutfitsView> createState() => _MyOutfitsViewState();
}

class _MyOutfitsViewState extends State<MyOutfitsView> {
  List<String> savedOutfits = [];

  @override
  void initState() {
    super.initState();
    _loadOutfits();
  }

  Future<void> _loadOutfits() async {
    final prefs = await SharedPreferences.getInstance();
    final outfits = prefs.getStringList('my_outfits') ?? [];
    setState(() {
      savedOutfits = outfits;
    });

    debugPrint("my_outfits: "+outfits.toString());
  }

  Future<void> _deleteOutfit(int index) async {
    final prefs = await SharedPreferences.getInstance();
    savedOutfits.removeAt(index);
    await prefs.setStringList('my_outfits', savedOutfits);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Outfits'),
        backgroundColor: const Color(0xFFF4EFE9),
        elevation: 0,
      ),
      backgroundColor: Colors.black,
      body: savedOutfits.isEmpty
          ? const Center(
              child: Text(
                'No has guardado ningún outfit aún',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 por fila
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 250, // altura más grande para foto completa
              ),
              itemCount: savedOutfits.length,
              itemBuilder: (context, index) {
                final path = savedOutfits[index];
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(path),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.error, color: Colors.red)),
                        ),
                      ),
                    ),
                    // Botón para eliminar (opcional)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => _deleteOutfit(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(Icons.delete,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
