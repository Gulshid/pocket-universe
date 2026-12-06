import 'package:flutter/material.dart';
import '../widgets/universe_canvas.dart';

class SandboxScreen extends StatelessWidget {
  const SandboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080C19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080C19),
        foregroundColor: Colors.white,
        title: const Text('Universe Sandbox'),
        centerTitle: true,
      ),
      body: const UniverseCanvas(),
    );
  }
}