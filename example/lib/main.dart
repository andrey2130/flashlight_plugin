import 'package:flashlight_plugin/flashlight_plugin.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ExampleScreen());
  }
}

// Мінімальний приклад: кнопка перемикає ліхтарик,
// помилки показуються в діалозі, а не валять застосунок.
class ExampleScreen extends StatelessWidget {
  const ExampleScreen({super.key});

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final isOn = await FlashlightPlugin.toggle();
      messenger.showSnackBar(
        SnackBar(content: Text(isOn ? 'Flashlight on' : 'Flashlight off')),
      );
    } on FlashlightException catch (e) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Flashlight unavailable'),
          content: Text(e.error.name),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flashlight_plugin example')),
      body: Center(
        child: FilledButton.icon(
          onPressed: () => _toggle(context),
          icon: const Icon(Icons.flashlight_on),
          label: const Text('Toggle'),
        ),
      ),
    );
  }
}
