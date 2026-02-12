import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SendTextPage(),
    );
  }
}

class SendTextPage extends StatefulWidget {
  const SendTextPage({super.key});

  @override
  State<SendTextPage> createState() => _SendTextPageState();
}

class _SendTextPageState extends State<SendTextPage> {
  final controllerText = TextEditingController();
  final controllerText2 = TextEditingController();
  final ipAddress = TextEditingController();
  bool loading = false;

  Future<void> sendText() async {
    if (controllerText.text.isEmpty && controllerText2.text.isEmpty && ipAddress.text.isEmpty) return;

    setState(() => loading = true);

    try {
      // final uri = Uri.parse("http://192.168.183.202/text");
      final uri = Uri.parse("http://${ipAddress.text}/text");

      final response = await http.post(
        uri,
        body: {
          'headerTxt': controllerText.text.toUpperCase(),
          'runningTxt': controllerText2.text.toUpperCase(),
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Text terkirim ke ESP32')),
        );
      } else {
        throw Exception('Gagal kirim');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ESP32 LCD Controller')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: ipAddress,
              maxLength: 15,
              decoration: const InputDecoration(
                labelText: 'IP Address ESP32',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controllerText,
              maxLength: 16,
              decoration: const InputDecoration(
                labelText: 'Header',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controllerText2,
              // maxLength: 32,
              decoration: const InputDecoration(
                labelText: 'Running Text',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: loading ? null : sendText,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('KIRIM KE ESP32'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
