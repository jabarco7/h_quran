
import 'package:flutter/material.dart';
import '../models/surah.dart';
import '../services/surah_downloader_service.dart';

/// Screen for downloading Quran surahs
/// Users can select which surahs to download for offline playback
class SurahDownloadScreen extends StatefulWidget {
  final List<Surah> surahs;

  const SurahDownloadScreen({super.key, required this.surahs});

  @override
  State<SurahDownloadScreen> createState() => _SurahDownloadScreenState();
}

class _SurahDownloadScreenState extends State<SurahDownloadScreen> {
  final SurahDownloaderService _downloader = SurahDownloaderService();
  final Map<int, bool> _downloadedSurahs = {};
  final Map<int, double> _downloadProgress = {};
  bool _isLoading = true;
  String _selectedSurahName = '';
  int _totalDownloadedSize = 0;

  @override
  void initState() {
    super.initState();
    _loadDownloadedSurahs();
  }

  Future<void> _loadDownloadedSurahs() async {
    setState(() => _isLoading = true);

    final downloaded = await _downloader.getDownloadedSurahs();
    final size = await _downloader.getTotalDownloadedSize();

    setState(() {
      for (var surah in widget.surahs) {
        _downloadedSurahs[surah.id] = downloaded.contains(surah.id);
      }
      _totalDownloadedSize = size;
      _isLoading = false;
    });
  }

  Future<void> _downloadSurah(Surah surah) async {
    setState(() {
      _selectedSurahName = surah.nameAr;
      _downloadProgress[surah.id] = 0.0;
    });

    try {
      await _downloader.downloadSurah(
        surah.id,
        surah.verses,
        onProgress: (current, total) {
          if (mounted) {
            setState(() {
              _downloadProgress[surah.id] = current / total;
            });
          }
        },
        onError: (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error), backgroundColor: Colors.red),
            );
          }
        },
      );

      if (mounted) {
        setState(() {
          _downloadedSurahs[surah.id] = true;
          _downloadProgress.remove(surah.id);
          _selectedSurahName = '';
        });

        // Update total size
        final size = await _downloader.getTotalDownloadedSize();
        setState(() => _totalDownloadedSize = size);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تحميل سورة ${surah.nameAr} بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloadProgress.remove(surah.id);
          _selectedSurahName = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل سورة ${surah.nameAr}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteSurah(Surah surah) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف سورة ${surah.nameAr}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _downloader.deleteSurah(surah.id);

        if (mounted) {
          setState(() {
            _downloadedSurahs[surah.id] = false;
          });

          // Update total size
          final size = await _downloader.getTotalDownloadedSize();
          setState(() => _totalDownloadedSize = size);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم حذف سورة ${surah.nameAr}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('فشل حذف سورة ${surah.nameAr}: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('تحميل السور'),
          backgroundColor: Colors.green.shade100,
          elevation: 0,
          bottom: _selectedSurahName.isNotEmpty
              ? PreferredSize(
                  preferredSize: Size.fromHeight(60),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('جاري تحميل: $_selectedSurahName'),
                        SizedBox(height: 8),
                        LinearProgressIndicator(
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    color: Colors.green.shade50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المساحة المستخدمة: ${_formatSize(_totalDownloadedSize)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${_downloadedSurahs.values.where((v) => v).length} سورة محملة',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: widget.surahs.length,
                      itemBuilder: (context, index) {
                        final surah = widget.surahs[index];
                        final isDownloaded = _downloadedSurahs[surah.id] ?? false;
                        final progress = _downloadProgress[surah.id] ?? 0.0;

                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(
                              surah.nameAr,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${surah.name} - ${surah.verses} آية',
                                  style: TextStyle(fontSize: 14),
                                ),
                                if (progress > 0 && progress < 1)
                                  Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: Colors.grey[200],
                                    ),
                                  ),
                              ],
                            ),
                            trailing: isDownloaded
                                ? IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteSurah(surah),
                                  )
                                : IconButton(
                                    icon: Icon(Icons.download, color: Colors.green),
                                    onPressed: progress > 0
                                        ? null
                                        : () => _downloadSurah(surah),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
