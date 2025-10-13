import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_spinkit/flutter_spinkit.dart';

const String BACKEND_URL = "https://wink-backend-1jao.onrender.com/api";

class TryOnView extends StatefulWidget {
  const TryOnView({super.key});

  @override
  State<TryOnView> createState() => _TryOnViewState();
}

class _TryOnViewState extends State<TryOnView> with SingleTickerProviderStateMixin {
  String? userPhotoPath;
  bool showClothesScroll = false;
  String selectedCategory = '';
  List<Map<String, dynamic>> clothesForCategory = [];
  List<Map<String, dynamic>> selectedClothes = []; // Prendas seleccionadas

  Uint8List? resultImage;
  bool _isLoading = false;
  bool _isFavorite = false;

  final Map<String, String> categoryIcons = {
    'Zapatos': 'assets/icons/zapatos.png',
    'Blusas': 'assets/icons/blusas.png',
    'Chamarras': 'assets/icons/chamarras.png',
    'Vestidos': 'assets/icons/vestidos.png',
    'Camisas': 'assets/icons/camisas.png',
    'Pantalones': 'assets/icons/pantalones.png',
    'Poleras': 'assets/icons/poleras.png',
    'Accesorios': 'assets/icons/accesorios.png',
  };

  late AnimationController _loadingAnimController;
  late Animation<double> _loadingAnim;

  @override
  void initState() {
    super.initState();
    _loadUserPhoto();
    _loadingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _loadingAnim = Tween<double>(begin: 0.5, end: 1.0).animate(_loadingAnimController);
  }

  @override
  void dispose() {
    _loadingAnimController.dispose();
    super.dispose();
  }

  Future<void> _loadUserPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final photo = prefs.getString('user_photo_path');
    setState(() {
      userPhotoPath = photo;
    });
  }

  Future<void> _openCategory(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList('closet_$category') ?? [];
    if (storedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No registraste ninguna prenda en $category")),
      );
      return;
    }
    final decodedList = storedList.map((e) {
      try {
        return jsonDecode(e) as Map<String, dynamic>;
      } catch (_) {
        return {'path': e, 'category': category, 'date': ''};
      }
    }).toList();
    setState(() {
      selectedCategory = category;
      showClothesScroll = true;
      clothesForCategory = decodedList;
    });
  }

  void _closeClothesScroll() {
    setState(() {
      showClothesScroll = false;
      selectedCategory = '';
      clothesForCategory = [];
    });
  }

  // Agregar o quitar prenda seleccionada
  void _toggleClothSelection(Map<String, dynamic> item) {
    setState(() {
      if (selectedClothes.any((e) => e['path'] == item['path'])) {
        selectedClothes.removeWhere((e) => e['path'] == item['path']);
        debugPrint("❌ Deseleccionada: ${item['category']} - ${item['path']}");
      } else {
        selectedClothes.add(item);
        debugPrint("✅ Seleccionada: ${item['category']} - ${item['path']}");
      }
    });
  }

  Future<void> _applyTryOn() async {
  if (userPhotoPath == null || selectedClothes.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Debes seleccionar al menos una prenda.")),
    );
    return;
  }

  setState(() => _isLoading = true);
  debugPrint("📤 Enviando request a backend con ${selectedClothes.length} prendas...");

  try {
    final uri = Uri.parse('$BACKEND_URL/try-on');
    final request = http.MultipartRequest('POST', uri);

    // Imagen del usuario
    request.files.add(await http.MultipartFile.fromPath(
      'person_image',
      userPhotoPath!,
      contentType: MediaType('image', 'jpeg'),
    ));

    // Agregar todas las prendas seleccionadas
    for (var cloth in selectedClothes) {
      debugPrint("📦 Agregando prenda: ${cloth['path']} (category: ${cloth['category']})");

      request.files.add(await http.MultipartFile.fromPath(
        'cloth_images', // backend acepta lista
        cloth['path'],
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    // Enviar todas las categorías como lista JSON
    final categories = selectedClothes.map((e) => e['category']).toList();
    request.fields['categories'] = jsonEncode(categories);

    // Otros campos
    request.fields['instructions'] =
        'Generate a realistic full-body try-on, strictly preserve face and body proportions.';
    request.fields['model_type'] = 'realistic';
    request.fields['gender'] = 'female';
    request.fields['garment_type'] = 'full_outfit';
    request.fields['style'] = 'modern';

    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    debugPrint("📨 Status: ${response.statusCode}, body: $resBody");

    if (response.statusCode == 200) {
      final data = jsonDecode(resBody);
      final imageBase64 = data['image']?.split(',').last;
      if (imageBase64 != null) {
           // Reset selección, scroll y corazón
    setState(() {
       resultImage = base64Decode(imageBase64);
     _isFavorite = false; // reset ❤️
      selectedClothes.clear();
      showClothesScroll = false;
    });
        debugPrint("✅ Imagen base64 guardada en memoria.");
      }
    } else {
      debugPrint("❌ Error ${response.statusCode}: $resBody");
    }
  } catch (e) {
    debugPrint("❌ Excepción en try-on: $e");
  } finally {
    setState(() => _isLoading = false);
  }
}


  Future<void> _saveOutfit() async {
    if (resultImage == null) return;

    // Guardar en disco
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'outfit_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File('${appDir.path}/$fileName');
    await file.writeAsBytes(resultImage!);

    final prefs = await SharedPreferences.getInstance();
    final savedOutfits = prefs.getStringList('my_outfits') ?? [];
    savedOutfits.add(file.path);
    await prefs.setStringList('my_outfits', savedOutfits);
   setState(() {

     _isFavorite = true; // reset ❤️

    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('❤️ Outfit guardado en Mis Outfits')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4EFE9),
        title: const Text('Probar Outfit', style: TextStyle(color: Colors.black87)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          

          // Imagen principal con zoom
          Positioned.fill(
            child: resultImage != null
                ? Stack(
                    children: [
                      PhotoView(
                        imageProvider: MemoryImage(resultImage!),
                        backgroundDecoration: const BoxDecoration(color: Colors.black),
                      ),
                      Positioned(
                        top: 90,
                        right: 25,
                        child: GestureDetector(
                          onTap: _saveOutfit,
                          child: Icon(
                            Icons.favorite,
                            color: _isFavorite ? Colors.red : Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                    ],
                  )
                : (userPhotoPath != null
                    ? PhotoView(
                        imageProvider: FileImage(File(userPhotoPath!)),
                        backgroundDecoration: const BoxDecoration(color: Colors.black),
                      )
                    : const Center(
                        child: Text(
                          "No se encontró la foto del usuario",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      )),
          ),

          // Scroll horizontal de categorías
          Positioned(
            left: 10,
            top: screenHeight * 0.2,
            bottom: screenHeight * 0.2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: categoryIcons.keys.take(4).map(_categoryButton).toList(),
            ),
          ),
          Positioned(
            right: 10,
            top: screenHeight * 0.2,
            bottom: screenHeight * 0.2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: categoryIcons.keys.skip(4).map(_categoryButton).toList(),
            ),
          ),
          // Texto superior
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              color: Colors.black45,
              child: const Text(
                '👗 Selecciona las prendas que quieras combinar para tu outfit',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(offset: Offset(2, 2), blurRadius: 5, color: Colors.black54),
                  ],
                ),
              ),
            ),
          ),

          // Scroll horizontal de prendas de la categoría
          if (showClothesScroll)
            Positioned(
              bottom: 70,
              left: 0,
              right: 0,
              height: 150,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_downward, color: Colors.white),
                        onPressed: _closeClothesScroll,
                      ),
                    ],
                  ),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: clothesForCategory.length,
                      itemBuilder: (context, index) {
                        final item = clothesForCategory[index];
                        final isSelected = selectedClothes.any((e) => e['path'] == item['path']);
                        return GestureDetector(
                          onTap: () => _toggleClothSelection(item),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 100,
                            decoration: BoxDecoration(
                              color: isSelected ? Color(0xFFFC857D).withOpacity(0.4) : Colors.white10,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: isSelected ? Color(0xFFFC857D) : Colors.white24, width: 2),
                            ),
                            child: Center(
                              child: Image.file(
                                File(item['path']),
                                width: 70,
                                height: 70,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

          // Scroll resumen de prendas seleccionadas
          if (selectedClothes.isNotEmpty)
            Positioned(
              bottom: 180,
              left: 70,
              right: 0,
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: selectedClothes.map((item) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFFFC857D)),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white24,
                    ),
                    child: Image.file(
                      File(item['path']),
                      width: 50,
                      height: 50,
                    ),
                  );
                }).toList(),
              ),
            ),

          // Botón generar outfit
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: _applyTryOn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFC857D),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text("Generar Outfit", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // Animación de carga con texto
          if (_isLoading)
            Positioned.fill(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScaleTransition(
                      scale: _loadingAnim,
                      child: const SpinKitFadingCircle(color: Colors.white, size: 80),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "✨ Combinando Outfit...",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _categoryButton(String category) {
    final iconPath = categoryIcons[category] ?? '';
    return GestureDetector(
      onTap: () => _openCategory(category),
      child: Container(
        width: 60,
        height: 60,
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconPath.isNotEmpty) Image.asset(iconPath, width: 36, height: 36),
            const SizedBox(height: 4),
            Text(category, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
