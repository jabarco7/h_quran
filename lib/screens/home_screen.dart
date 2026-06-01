import 'package:flutter/material.dart';
import '../data/surahs_data.dart';
import 'enhanced_surah_screen_new.dart';
import 'surah_download_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Scroll to specific surah
  void _scrollToSurah(int surahId) {
    final index = SurahsData.surahs.indexWhere((s) => s.id == surahId);
    if (index != -1) {
      _scrollController.animateTo(
        index * 90.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showIndexDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فهرس السور', textAlign: TextAlign.center),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: SurahsData.surahs.length,
            itemBuilder: (context, index) {
              final surah = SurahsData.surahs[index];
              return ListTile(
                title: Text(
                  '${surah.id}. ${surah.nameAr}',
                  style: const TextStyle(fontSize: 16),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _scrollToSurah(surah.id);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'القرآن الكريم',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.green.shade100,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurahDownloadScreen(
                      surahs: SurahsData.surahs,
                    ),
                  ),
                );
              },
              tooltip: 'تحميل السور',
            ),
          ],
        ),
        body: SafeArea(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(12.0),
            itemCount: SurahsData.surahs.length,
            itemBuilder: (context, index) {
              final surah = SurahsData.surahs[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12.0),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                color: Colors.white,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EnhancedSurahScreen(surah: surah),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.shade300,
                        child: Text(
                          '${surah.id}',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        surah.nameAr,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        '${surah.nameEn} - ${surah.verses} آية',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showIndexDialog(),
          backgroundColor: Colors.green,
          child: const Icon(Icons.list, color: Colors.white),
        ),
      ),
    );
  }
}
