import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/gallery_page.dart';
import 'pages/add_entry_page.dart';
import 'models/journal_entry.dart';

void main() {
  runApp(const PersonalJournalApp());
}

class PersonalJournalApp extends StatefulWidget {
  const PersonalJournalApp({Key? key}) : super(key: key);

  @override
  State<PersonalJournalApp> createState() => _PersonalJournalAppState();
}

class _PersonalJournalAppState extends State<PersonalJournalApp> {
  int _currentIndex = 0;
  final _pages = <Widget>[];

  @override
  void initState() {
    super.initState();
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return HomePage(onAddTapped: () => setState(() => _currentIndex = 1));
      case 1:
        // quick route to Add page (we'll push full screen)
        return Center(
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) {
                return AddEntryPage(onSave: (_) {});
              }));
            },
            child: const Text('Buka Tambah Catatan'),
          ),
        );
      case 2:
        return const GalleryPage();
      default:
        return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Journal',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: false,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Personal Journal'),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.info_outline))
          ],
        ),
        body: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _buildBody(), transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child)),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) {
            setState(() => _currentIndex = i);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Tambah'),
            BottomNavigationBarItem(icon: Icon(Icons.photo), label: 'Galeri'),
          ],
        ),
      ),
    );
  }
}
