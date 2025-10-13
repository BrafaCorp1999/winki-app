import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wink/features/shop/presentation/views/BodyScanView.dart';
import 'package:wink/features/shop/presentation/views/ai_result_view.dart';
import 'package:wink/features/shop/presentation/widgets/custom_pill_appbar.dart';
import 'package:wink/services/image_generator_service.dart';
import 'package:wink/services/openai_service.dart';

class AIStylistView extends StatefulWidget {
  const AIStylistView({super.key});

  @override
  State<AIStylistView> createState() => _AIStylistViewState();
}

class _AIStylistViewState extends State<AIStylistView> {
  String? userPhotoPath;

  final Color lightFrenchBeige = const Color.fromARGB(255, 248, 211, 183);

  String? occasion;
  String? style;
  String? climate;
  List<String> selectedColors = [];
  String? otherStyle;

  final TextEditingController _otherStyleController = TextEditingController();
  final TextEditingController _otherOccasionController = TextEditingController();

  final List<String> colorOptions = [
    'blanco', 'negro', 'rojo', 'azul', 'verde', 
    'amarillo', 'beige', 'gris', 'rosado', 'marrón'
  ];

  String BACKEND_URL = "https://wink-backend-1jao.onrender.com/api";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserPhoto();
  }

  Future<void> _loadUserPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userPhotoPath = prefs.getString('userPhotoPath');
    });
  }

  String getMimeType(String path) {
  final ext = path.split('.').last.toLowerCase();
  switch (ext) {
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'png':
      return 'image/png';
    case 'webp':
      return 'image/webp';
    default:
      return 'image/jpeg'; // fallback seguro
  }
}

  bool isUserPhotoValid(String? path) {
    if (path == null) return false;
    final file = File(path);
    if (!file.existsSync()) return false;
    final sizeMB = file.lengthSync() / (1024 * 1024);
    final ext = path.split('.').last.toLowerCase();
    if (!(ext == 'jpg' || ext == 'jpeg' || ext == 'png')) return false;
    if (sizeMB > 10) return false;
    return true;
  }
Future<void> _showUploadPhotoDialog() async {
  final picker = ImagePicker();
  final prefs = await SharedPreferences.getInstance();

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text("Sube tu foto", style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Debes subir una foto para generar tu outfit.",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.upload),
            label: const Text("Elegir de galería"),
            onPressed: () async {
              final picked = await picker.pickImage(source: ImageSource.gallery);
              if (picked != null) {
                await prefs.setString('user_photo_path', picked.path);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Foto subida correctamente ✅")),
                );
              }
            },
          ),
          const SizedBox(height: 12),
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
        ],
      ),
    ),
  );
}

  Future<void> submit() async {
  final prefs = await SharedPreferences.getInstance();
  final userPhotoPath = prefs.getString('user_photo_path');

  // 1️⃣ Validación de foto
  if (userPhotoPath == null || !File(userPhotoPath).existsSync()) {
    // Mostrar modal para subir foto si no existe
    _showUploadPhotoDialog();
    return;
  }

  // 2️⃣ Validar extensión y tamaño
  if (!isUserPhotoValid(userPhotoPath)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("La foto del usuario no es válida (jpg/jpeg/png, max 10MB)."),
      ),
    );
    return;
  }

  // 3️⃣ Generar prompt
  final colorPreference = selectedColors.isNotEmpty
      ? selectedColors.join(', ')
      : "cualquiera";

  final prompt = """
Genera un outfit moderno para una ocasión '$occasion',
estilo '${style == "Otro" ? otherStyle : style}',
clima '$climate',
con colores preferidos: $colorPreference.
Máximo 2-3 líneas de texto descriptivo.
""";

  // 4️⃣ Mostrar loader
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final uri = Uri.parse('$BACKEND_URL/generate-image');
    debugPrint("[🎨] Enviando solicitud al backend: ${uri.toString()}");
    debugPrint("[📤] Imagen enviada: $userPhotoPath");
    debugPrint("[📤] Prompt: $prompt");

    final request = http.MultipartRequest('POST', uri);
    request.files.add(
  await http.MultipartFile.fromPath(
    'person_image',
    userPhotoPath!,
    contentType: MediaType(
      getMimeType(userPhotoPath!).split('/')[0],
      getMimeType(userPhotoPath!).split('/')[1],
    ),
  ),
);
    request.fields['prompt'] = prompt;

    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    debugPrint("[📥] Respuesta cruda del backend: $resBody");

    Navigator.pop(context); // cerrar loader

    if (response.statusCode == 200) {
      final data = jsonDecode(resBody);
      final imageBase64 = data['image']?.split(',').last;
      final textDescription = data['text'] ?? "";

      if (imageBase64 != null) {
        final imageBytes = base64Decode(imageBase64);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AIResultView(
              recommendation: textDescription,
              images: [imageBytes],
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se recibió imagen del backend.")),
        );
      }
    } else {
      debugPrint("[❌] Error del backend: ${response.statusCode}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generando outfit: ${response.statusCode}")),
      );
    }
  } catch (e) {
    Navigator.pop(context);
    debugPrint("[❌] Error general en generación IA: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Ocurrió un error generando el outfit: $e")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 253, 252, 246),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomPillAppBar(title: "Wink IA"),

            _buildQuestionSection(
              title: "¿Para qué ocasión es el outfit?",
              options: ["Casual", "Fiesta", "Trabajo", "Cena", "Otro"],
              selectedValue: occasion,
              onChanged: (value) {
                if (value == "Otro") {
                  _showCustomInputDialog(
                    context: context,
                    title: "Especifica la ocasión",
                    controller: _otherOccasionController,
                    onSave: () => setState(() => occasion = _otherOccasionController.text),
                  );
                } else {
                  setState(() => occasion = value);
                }
              },
            ),

            const SizedBox(height: 10),

            _buildQuestionSection(
              title: "¿Qué estilo prefieres?",
              options: ["Urbano", "Elegante", "Minimalista", "Streetwear", "Otro"],
              selectedValue: style,
              onChanged: (value) {
                if (value == "Otro") {
                  _showCustomInputDialog(
                    context: context,
                    title: "Especifica tu estilo",
                    controller: _otherStyleController,
                    onSave: () {
                      setState(() {
                        style = "Otro";
                        otherStyle = _otherStyleController.text;
                      });
                    },
                  );
                } else {
                  setState(() => style = value);
                }
              },
            ),

            const SizedBox(height: 10),

            _buildQuestionSection(
              title: "¿Cómo está el clima?",
              options: ["Frío", "Templado", "Cálido"],
              selectedValue: climate,
              onChanged: (value) => setState(() => climate = value),
            ),

            const SizedBox(height: 10),

            const Text(
              "¿Colores preferidos?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildColorSelection(),

            const SizedBox(height: 10),

            Center(
              child: ElevatedButton(
                onPressed: submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF8836F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Generar outfit", style: TextStyle(color: Colors.black)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionSection({
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            return ChoiceChip(
              label: Text(option),
              selected: selectedValue == option,
              onSelected: (selected) => onChanged(selected ? option : null),
              selectedColor: lightFrenchBeige,
              backgroundColor: const Color.fromARGB(255, 253, 252, 246),
              labelStyle: TextStyle(
                color: selectedValue == option ? Colors.black : Colors.black87,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorSelection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: colorOptions.map((color) {
        final isSelected = selectedColors.contains(color);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) selectedColors.remove(color);
            else selectedColors.add(color);
          }),
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: _getColorFromName(color),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Color.fromARGB(255, 239, 216, 216), size: 20)
                : null,
          ),
        );
      }).toList(),
    );
  }

  Color _getColorFromName(String colorName) {
    switch (colorName) {
      case 'blanco': return Colors.white;
      case 'negro': return Colors.black;
      case 'rojo': return Colors.red;
      case 'azul': return Colors.blue;
      case 'verde': return Colors.green;
      case 'amarillo': return Colors.yellow;
      case 'beige': return const Color(0xFFF5F5DC);
      case 'gris': return Colors.grey;
      case 'rosado': return Colors.pink;
      case 'marrón': return const Color(0xFFA52A2A);
      default: return Colors.white;
    }
  }

  void _showCustomInputDialog({
    required BuildContext context,
    required String title,
    required TextEditingController controller,
    required VoidCallback onSave,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Especifica aquí..."),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              onSave();
              Navigator.pop(context);
            },
            child: const Text("Aceptar"),
          ),
        ],
      ),
    );
  }
}
