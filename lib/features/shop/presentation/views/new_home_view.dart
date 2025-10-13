import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wink/features/shop/presentation/views/BodyScanView.dart';
import 'package:wink/features/shop/presentation/views/ai_stylist_view.dart';
import 'package:wink/features/shop/presentation/views/all_brands_view.dart';

import 'package:wink/features/shop/presentation/views/my_ward_dropview.dart';
import 'package:wink/features/shop/presentation/widgets/quick_access_icon_button.dart';

class NewHomeView extends StatefulWidget {
  const NewHomeView({super.key});

  @override
  State<NewHomeView> createState() => _NewHomeViewState();
}

class _NewHomeViewState extends State<NewHomeView> {
  String? userPhotoPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con saludo y avatar
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage("assets/images/reviews/review_profile_image_2.jpeg"),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hola que tal,", style: TextStyle(fontSize: 12.5, color: Colors.black54)),
                        Text("¿Estas lista para probar\n un nuevo look?", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Buscador
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const TextField(
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: "Search...",
                      icon: Icon(Icons.search, color: Colors.black26),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Banners
              SizedBox(
                height: 180,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildBanner('assets/images/banners/banner1.png', "Sneakers\nof the week"),
                    const SizedBox(width: 12),
                    _buildBanner('assets/images/banners/banner2.png', "Dress\nof the week"),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Accesos Rápidos
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Accesos rápidos",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                height: 155,
                
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    QuickAccessIconButton(
  iconPath: "assets/icons/quick_access/star.png",
  label: "Wink (IA)",
  onPressed: () async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AIStylistView()),
    );
  },
),


                    QuickAccessIconButton(
                      iconPath: "assets/icons/quick_access/heart.png",
                      label: "Favoritos",
                      onPressed: () {},
                    ),
                    QuickAccessIconButton(
                      iconPath: "assets/icons/quick_access/shop.png",
                      label: "Tiendas",
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AllBrandsView()));
                      },
                    ),
                    // QuickAccessIconButton(
                    //   iconPath: "assets/icons/quick_access/search.png",
                    //   label: "Buscar",
                    //   onPressed: () {},
                    // ),
                    
                    QuickAccessIconButton(
  iconPath: "assets/icons/quick_access/wardrobe.png",
  label: "Mi Armario",
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    final userPhoto = prefs.getString('user_photo_path');

    if (userPhoto != null && userPhoto.isNotEmpty) {
      // ✅ Ya tiene foto guardada, ir directo
      Navigator.push(context, MaterialPageRoute(builder: (_) => MyClosetView()));
    } else {
      // 🚫 No tiene foto: mostrar modal para subirla
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              "Sube tu foto",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Debes subir una foto para poder probar tus outfits.",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFC857D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.upload, color: Colors.white),
                  label: const Text(
                    "Elegir foto",
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery);

                    if (picked != null) {
                      // Guardar ruta local de la imagen
                      await prefs.setString('user_photo_path', picked.path);

                      // Cerrar el diálogo
                      Navigator.pop(context);

                      // Mostrar un pequeño snackbar o mensaje
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Foto subida correctamente ✅"),
                          backgroundColor: Color(0xFFFC857D),
                        ),
                      );

                      // Ir a MyClosetView automáticamente
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MyClosetView()),
                      );
                    }
                  },
                ),
                ElevatedButton.icon(
  icon: const Icon(Icons.camera_alt),
  label: const Text("Escanear rostro y cuerpo ✨"),
  onPressed: () async {
    // Ir al flujo de escaneo
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BodyScanView()),
    );
  },
),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Cancelar",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
  },
),
QuickAccessIconButton(
                      iconPath: "assets/icons/quick_access/upload.png",
                      label: "Publicar Outfit",
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) =>  MyClosetView()));
                      },
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Categorías
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Categorías",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildCategoryCard('assets/images/categories/cat1.png', "ACCESORIES"),
                    const SizedBox(height: 16),
                    _buildCategoryCard('assets/images/categories/cat2.png', "PANTS"),
                    const SizedBox(height: 16),
                    _buildCategoryCard('assets/images/categories/cat3.png', "SHOES"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner(String imagePath, String text) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            imagePath,
            width: 300,
            height: 150,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String imagePath, String title) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            imagePath,
            width: double.infinity,
            height: 100,
            fit: BoxFit.cover,
          ),
          Container(
            width: double.infinity,
            height: 100,
            color: Colors.black.withOpacity(0.3),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
