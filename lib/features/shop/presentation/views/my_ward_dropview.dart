import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wink/features/personalization/presentation/views/new_settings_view.dart';
import 'package:wink/features/shop/presentation/views/TryOnView.dart';
import 'package:wink/features/shop/presentation/views/all_brands_view.dart';
import 'package:wink/features/shop/presentation/views/category_closet_view.dart';
import 'package:wink/features/shop/presentation/views/my_outfits_listview.dart';
import 'package:wink/features/shop/presentation/views/new_home_view.dart';

class MyClosetView extends StatefulWidget {
  const MyClosetView({super.key});

  @override
  State<MyClosetView> createState() => _MyClosetViewState();
}

class _MyClosetViewState extends State<MyClosetView> {
  int _selectedIndex = 2;
  String? userPhoto;

  final List<Widget> _screens = [
    const NewHomeView(),
    const AllBrandsView(),
    Container(),
    const NewSettingsView(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserPhoto();
  }

  Future<void> _loadUserPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final photo = prefs.getString('user_photo_path');
    setState(() {
      userPhoto = photo;
    });
  }

  void _onItemTapped(int index) {
    if (index == 2) return; // bag, ya estamos aquí
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => _screens[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFE9),
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(40),
        child: Container(
          margin: const EdgeInsets.only(top: 16, left: 16, right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF4EFE9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Mi Armario',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  _buildCategoryItem(context, 'Zapatos', 'assets/icons/zapatos.png'),
                  _buildCategoryItem(context, 'Blusas', 'assets/icons/blusas.png'),
                  _buildCategoryItem(context, 'Chamarras', 'assets/icons/chamarras.png'),
                  _buildCategoryItem(context, 'Vestidos', 'assets/icons/vestidos.png'),
                  _buildCategoryItem(context, 'Camisas', 'assets/icons/camisas.png'),
                  _buildCategoryItem(context, 'Pantalones', 'assets/icons/pantalones.png'),
                  _buildCategoryItem(context, 'Poleras', 'assets/icons/poleras.png'),
                  _buildCategoryItem(context, 'Accesorios', 'assets/icons/accesorios.png'),
                ],
              ),
            ),
          ),
          // 🔹 Botón Probar Outfit
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: ElevatedButton.icon(
              icon: const Text("✨", style: TextStyle(fontSize: 22)),
              label: const Text("Probar Outfit", style: TextStyle(fontSize: 16)),
              onPressed: () {
                if (userPhoto != null && userPhoto!.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TryOnView()),
                  );
                } else {
                  // Modal para subir foto si no hay
                  _showUploadPhotoDialog();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFC857D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: ElevatedButton.icon(
              icon: const Text("", style: TextStyle(fontSize: 22)),
              label: const Text("Mis Outfits", style: TextStyle(fontSize: 16)),
              onPressed: () {
                 Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyOutfitsView()),
                  );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 238, 203, 106),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ],
      ),
      // bottomNavigationBar: Container(
      //   margin: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
      //   decoration: BoxDecoration(
      //     color: Colors.white,
      //     borderRadius: BorderRadius.circular(24),
      //     boxShadow: [
      //       BoxShadow(
      //         color: Colors.black.withOpacity(0.1),
      //         blurRadius: 8,
      //         offset: const Offset(0, 4),
      //       ),
      //     ],
      //   ),
      //   child: ClipRRect(
      //     borderRadius: BorderRadius.circular(24),
      //     child: BottomNavigationBar(
      //       type: BottomNavigationBarType.fixed,
      //       currentIndex: _selectedIndex,
      //       onTap: _onItemTapped,
      //       selectedItemColor: const Color(0xFFFC857D),
      //       unselectedItemColor: Colors.grey,
      //       showUnselectedLabels: true,
      //       backgroundColor: Colors.white,
      //       items: const [
      //         BottomNavigationBarItem(
      //           icon: Icon(Icons.home),
      //           label: 'Home',
      //         ),
      //         BottomNavigationBarItem(
      //           icon: Icon(Icons.grid_view),
      //           label: 'Categorías',
      //         ),
      //         BottomNavigationBarItem(
      //           icon: Icon(Icons.shopping_bag),
      //           label: 'Bag',
      //         ),
      //         BottomNavigationBarItem(
      //           icon: Icon(Icons.person),
      //           label: 'Me',
      //         ),
      //       ],
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, String title, String iconPath) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryClosetView(categoryName: title, iconPath: iconPath,),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Image.asset(iconPath, width: 70, height: 70),
          ],
        ),
      ),
    );
  }

  void _showUploadPhotoDialog() async {
    final prefs = await SharedPreferences.getInstance();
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
                    await prefs.setString('user_photo_path', picked.path);
                    Navigator.pop(context);
                    setState(() {
                      userPhoto = picked.path;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Foto subida correctamente ✅"),
                        backgroundColor: Color(0xFFFC857D),
                      ),
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TryOnView()),
                    );
                  }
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
}
