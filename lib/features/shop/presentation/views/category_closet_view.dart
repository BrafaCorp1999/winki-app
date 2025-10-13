import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';


class CategoryClosetView extends StatefulWidget {
  final String categoryName;
  final String iconPath; // Icono que usaremos en TryOn

  const CategoryClosetView({super.key, required this.categoryName, required this.iconPath});

  @override
  State<CategoryClosetView> createState() => _CategoryClosetViewState();
}

class _CategoryClosetViewState extends State<CategoryClosetView> {
  final ImagePicker _picker = ImagePicker();
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('closet_${widget.categoryName}') ?? [];

    final decodedList = savedList.map((e) {
      try {
        return jsonDecode(e) as Map<String, dynamic>;
      } catch (_) {
        return {'path': e, 'category': widget.categoryName, 'date': ''};
      }
    }).toList();

    setState(() => _items = decodedList);
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _items.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('closet_${widget.categoryName}', encoded);
  }

  Future<void> _saveImage(File imageFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
    final savedImage = await imageFile.copy('${appDir.path}/$fileName');

    final newItem = {
      'path': savedImage.path,
      'category': widget.categoryName,
      'date': DateTime.now().toIso8601String(),
    };

    setState(() => _items.add(newItem));
    await _saveItems();
  }

  Future<void> _addImageFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) await _saveImage(File(picked.path));
  }

  Future<void> _addImageFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) await _saveImage(File(picked.path));
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.black87),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _addImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.black87),
                title: const Text('Elegir de galería'),
                onTap: () {
                  Navigator.pop(context);
                  _addImageFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar prenda'),
        content: const Text('¿Deseas eliminar esta prenda del armario?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final deletedItem = _items.removeAt(index);
              final file = File(deletedItem['path']);
              if (await file.exists()) await file.delete();

              await _saveItems();
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

 @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF4EFE9),
    appBar: AppBar(
      backgroundColor: const Color(0xFFF4EFE9),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Image.asset(widget.iconPath, width: 28, height: 28),
          const SizedBox(width: 8),
          Text(widget.categoryName, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    ),
    body: _items.isEmpty
        ? Center(
            child: Text(
              'No registraste ninguna prenda en esta categoría.',
              style: TextStyle(color: Colors.grey[700], fontSize: 16,),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return GestureDetector(
                  onLongPress: () => _confirmDelete(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(File(item['path']), fit: BoxFit.cover),
                    ),
                  ),
                );
              },
            ),
          ),
    floatingActionButton: FloatingActionButton(
      onPressed: _showAddOptions,
      backgroundColor: const Color(0xFFFC857D),
      child: const Icon(Icons.add, color: Colors.white),
    ),
    floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
  );
}

}
