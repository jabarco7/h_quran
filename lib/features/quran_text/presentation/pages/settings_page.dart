import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double _totalSize = 0;

  @override
  void initState() {
    super.initState();
    _calculateSize();
  }

  Future<void> _calculateSize() async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${dir.path}/audio');
    if (!await audioDir.exists()) return;

    int total = 0;
    await for (var entity
        in audioDir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }

    setState(() {
      _totalSize = total / (1024 * 1024); // Size in MB
    });
  }

  Future<void> _deleteAllAudio() async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${dir.path}/audio');
    if (await audioDir.exists()) {
      await audioDir.delete(recursive: true);
    }
    _calculateSize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة التخزين')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('حجم الملفات الصوتية'),
            subtitle: Text('${_totalSize.toStringAsFixed(2)} MB'),
            trailing: const Icon(Icons.storage),
          ),
          const Divider(),
          ListTile(
            title: const Text('حذف جميع الملفات الصوتية'),
            subtitle: const Text('هذا الإجراء سيقوم بتفريغ مساحة التخزين'),
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('تأكيد الحذف'),
                  content:
                      const Text('هل أنت متأكد من حذف جميع الملفات الصوتية؟'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('إلغاء')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('حذف')),
                  ],
                ),
              );

              if (confirm == true) {
                await _deleteAllAudio();
              }
            },
          ),
        ],
      ),
    );
  }
}
