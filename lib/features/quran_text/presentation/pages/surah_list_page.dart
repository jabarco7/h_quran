import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/surah_bloc.dart';
import '../bloc/surah_state.dart';
import 'surah_detail_page.dart';
import 'settings_page.dart';

class SurahListPage extends StatelessWidget {
  const SurahListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<SurahBloc, SurahState>(
        builder: (context, state) {
          if (state is SurahLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SurahsLoaded) {
            return ListView.builder(
              itemCount: state.surahs.length,
              itemBuilder: (context, index) {
                final surah = state.surahs[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(surah.id.toString()),
                  ),
                  title: Text(surah.nameAr),
                  subtitle: Text('${surah.totalVerses} آية'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SurahDetailPage(surah: surah),
                      ),
                    );
                  },
                );
              },
            );
          } else if (state is SurahError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('جاري التحميل...'));
        },
      ),
    );
  }
}
