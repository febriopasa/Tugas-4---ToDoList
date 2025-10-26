import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final settingsBox = Hive.box('settingsBox');

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ValueListenableBuilder(
        valueListenable: settingsBox.listenable(),
        builder: (context, box, _) {
          final isDarkMode = box.get('isDarkMode', defaultValue: false);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Mode Gelap'),
                subtitle: const Text('Aktifkan tema gelap untuk tampilan nyaman di malam hari'),
                value: isDarkMode,
                onChanged: (val) {
                  box.put('isDarkMode', val);
                },
                secondary: const Icon(Icons.dark_mode),
              ),
              const Divider(height: 32),
              ListTile(
                leading: const Icon(Icons.feedback_outlined),
                title: const Text('Beri Masukan'),
                subtitle: const Text('Kirim ide atau laporan bug ke pengembang'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur ini belum tersedia.')),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
