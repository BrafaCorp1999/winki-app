import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:wink/features/shop/presentation/views/ScanResultView.dart';
import 'dart:convert';


class BodyScanView extends StatefulWidget {
  const BodyScanView({Key? key}) : super(key: key);

  @override
  State<BodyScanView> createState() => _BodyScanViewState();
}

class _BodyScanViewState extends State<BodyScanView> {
  final picker = ImagePicker();
  final List<String> scanParts = ["Rostro", "Torso", "Piernas"];
  final Map<String, String> scannedImages = {};
  int currentStep = 0;
  bool scanning = false;

  Future<void> _capturePart(String part) async {
    setState(() => scanning = true);

    // Simula animación de escaneo
    await Future.delayed(const Duration(seconds: 2));

    // Abre cámara para capturar la parte actual
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      scannedImages[part] = picked.path;
      setState(() => currentStep++);
    }

    setState(() => scanning = false);

    // Si completó los 3 pasos → Generar modelo
    if (currentStep >= scanParts.length) {
      await _sendToBackend();
    }
  }

  Future<void> _sendToBackend() async {
    final uri = Uri.parse("https://wink-backend-1jao.onrender.com/api/generate-body-model");
    final request = http.MultipartRequest('POST', uri);

    for (var entry in scannedImages.entries) {
      request.files.add(await http.MultipartFile.fromPath(entry.key, entry.value));
    }

    final response = await request.send();
    final resBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = jsonDecode(resBody);
      final imageBase64 = data['image']?.split(',').last;
      final imageBytes = base64Decode(imageBase64);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScanView(imageBytes: imageBytes),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generando modelo: ${response.statusCode}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final part = scanParts[currentStep];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Escaneo Corporal"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              scanning
                  ? "Escaneando tu $part..."
                  : "Captura tu ${part.toLowerCase()}",
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // 🔹 Marco animado (ovalado para rostro, rectangular para otras partes)
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              width: currentStep == 0 ? 220 : 250,
              height: currentStep == 0 ? 280 : 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.cyanAccent, width: 3),
                borderRadius: BorderRadius.circular(currentStep == 0 ? 180 : 24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.6),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: scanning
                  ? Center(
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(
                          color: Colors.cyanAccent,
                          strokeWidth: 5,
                        ),
                      ),
                    )
                  : const Icon(Icons.camera_alt, color: Colors.white70, size: 80),
            ),

            const SizedBox(height: 40),

            // 🔹 Botón de escaneo / captura
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: scanning ? null : () => _capturePart(part),
              child: Text(
                scanning ? "Escaneando..." : "Escanear $part",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 40),

            // 🔹 Indicador de progreso
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: LinearProgressIndicator(
                value: (currentStep / scanParts.length).clamp(0, 1),
                color: Colors.cyanAccent,
                backgroundColor: Colors.white10,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "${currentStep}/${scanParts.length} completado",
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
