import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  double progress = 0;
  Timer? timer;

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() {
        progress += 0.05;
        if (progress >= 1) {
          progress = 1;
          timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sending File")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Sending to: Abhinav’s Phone",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 12),
            Text("${(progress * 100).toInt()}%"),
            const Spacer(),
            ElevatedButton(onPressed: pickFile, child: const Text("Pick File")),
          ],
        ),
      ),
    );
  }
}
