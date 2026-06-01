
import 'package:flutter/material.dart';
import '../models/verse.dart';
import '../services/quran_audio_controller.dart';

/// Widget for displaying a single ayah (verse) with audio playback
/// Tapping on the ayah plays its audio
class AyahWidget extends StatelessWidget {
  final Verse verse;
  final int surahNumber;
  final QuranAudioController audioController;
  final bool isPlaying;
  final bool isActive;
  final VoidCallback? onTap;

  const AyahWidget({
    super.key,
    required this.verse,
    required this.surahNumber,
    required this.audioController,
    this.isPlaying = false,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => _handleTap(context),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12.0),
        elevation: isPlaying ? 6 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: isPlaying
              ? const BorderSide(color: Colors.green, width: 2)
              : BorderSide.none,
        ),
        color: isPlaying ? Colors.green.shade50 : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isPlaying
                          ? Colors.green
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${verse.verseNumber}',
                      style: TextStyle(
                        color: isPlaying
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isActive)
                    const Icon(Icons.volume_up, color: Colors.green, size: 24),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Text(
                  verse.text,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isPlaying ? Colors.green.shade900 : Colors.black87,
                    height: 1.8,
                    fontFamily: 'Traditional Arabic',
                  ),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleTap(BuildContext context) async {
    try {
      await audioController.playAyah(surahNumber, verse.verseNumber);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل الصوت: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
