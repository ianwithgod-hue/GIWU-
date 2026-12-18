import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:country_code_picker/country_code_picker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCOi3TwaC4tl0KCyUd9FOexOWA6toVtIn8',
      appId: '1:343814388046:android:66a30c435d152074c8461f',
      messagingSenderId: '343814388046',
      projectId: 'giwu-9cb21',
      storageBucket: 'giwu-9cb21.firebasestorage.app',
    ),
  );
  runApp(const GiwuApp());
}
const serverUrl = 'https://giwu-server.onrender.com';

class GiwuApp extends StatelessWidget {
  const GiwuApp({super.key});
  @override
  Widget build(BuildContext c) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'GIWU AI',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0F1020),
      colorScheme: const ColorScheme.dark(primary: Color(0xFF8B5CF6))),
    home: const AuthGate());
}

enum Tier { free, pro, proMax }
String tierName(Tier t) => t == Tier.free ? 'GIWU Free' : t == Tier.pro ? 'GIWU Pro' : 'GIWU Pro Max';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int tab = 0; Tier tier = Tier.free;
  @override Widget build(BuildContext c) {
    final screens = [
      HomeScreen(tier: tier, onTier: (t) => setState(() => tier = t)),
      const DiscoverScreen(), const ChatsScreen(), ProfileScreen(tier: tier)];
    return Scaffold(body: SafeArea(child: screens[tab]),
      bottomNavigationBar: NavigationBar(selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile')]));
  }
}

class Feature { final String name, desc; final IconData icon; final bool pro;
  const Feature(this.name, this.icon, this.desc, [this.pro = false]); }

const features = [
  Feature('Games', Icons.sports_esports, 'Offline and online games. Online rewards only for Pro and Pro Max.'),
  Feature('Image Edit', Icons.image, 'Create and edit images, remove background, enhance. Advanced edit is Pro, unlimited best quality is Pro Max.'),
  Feature('Music', Icons.music_note, 'Create songs, lyrics, beats and edit music. Long studio songs are Pro and Pro Max.'),
  Feature('Movie VJ', Icons.movie, 'GIWU narrates a movie like a real VJ: intonation, funny moments, turns, fighting sounds and effects, in your language.', true),
  Feature('Drawing Search', Icons.draw, 'Draw something, GIWU searches what it is and explains it.'),
  Feature('Camera', Icons.camera_alt, 'Identify things, scan text, translate signs, solve homework from a photo.'),
  Feature('Translate', Icons.translate, 'Translate any language. GIWU replies in the language you use. Voice to voice.'),
  Feature('Voice Assistant', Icons.mic, 'Talk naturally like a human, full of emotion, following your flow and feelings. Some commands are Pro only, all are Pro Max.'),
  Feature('Research', Icons.search, 'Short, detailed, simple, well explained answers. Worldwide examples for everyone, plus reference photos and videos if possible.'),
  Feature('Security', Icons.shield, 'Phone, personal and online security. 15 tools below. Advanced tools are Pro and Pro Max.', true),
  Feature('Coding', Icons.code, 'Describe what you want to make. Clean code, no problems, dynamic code every time, every step to make an app, and fix errors easily.'),
  Feature('I am Bored', Icons.emoji_emotions, 'Chat naturally, jokes, stories, movie narration. Like normal humans talking.'),
  Feature('Teach Me', Icons.school, 'GIWU teaches anything: clear, simple, easily understood, natural jokes, not old fashioned. Short answers if you want.'),
  Feature('Discover Facts', Icons.public, 'Scary facts, impossible things, aliens, anything. Info, photos and videos from websites.'),
];

class HomeScreen extends StatefulWidget {
  final Tier tier; final ValueChanged<Tier> onTier;
  const HomeScreen({super.key, required this.tier, required this.onTier});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final input = TextEditingController();
  final msgs = <(String, bool)>[('Hi! I am GIWU. Ask me, say I am bored, tell me a movie, or teach me something.', false)];
  int ad = 0; Timer? timer; bool sending = false;
  final ads = ['Your Business Here\nPay to advertise on GIWU\nSee More / Contact',
    'GIWU Pro Max\nEverything unlocked\nSee More', 'Shop Example\nTap to contact us\nContact'];
  @override void initState() { super.initState();
    timer = Timer.periodic(const Duration(seconds: 5), (_) { if (mounted) setState(() => ad = (ad + 1) % ads.length); }); }
  @override void dispose() { timer?.cancel(); super.dispose(); }

  String get inspiration {
    final week = DateTime.now().difference(DateTime(2026)).inDays ~/ 7;
    final list = [
      'Inspiration\n\nVerse of the day:\nI can do all things through Christ.\nPhilippians 4:13\n\nWise quote:\nKnowledge is power.\nFrancis Bacon',
      'Inspiration\n\nVerse of the day:\nBe strong and courageous.\nJoshua 1:9\n\nWise quote:\nTime waits for no one.\nProverb'];
    return list[week % list.length];
  }

  Future<void> send() async {
    final t = input.text.trim(); if (t.isEmpty || sending) return; input.clear();
    setState(() { sending = true; msgs.add((t, true)); msgs.add(('GIWU is thinking...', false)); });
    final r = await askGiwu('User tier: ${tierName(widget.tier)}. Reply in same language as user. User: $t');
    if (!mounted) return;
    setState(() { sending = false; msgs[msgs.length - 1] = (r, false); });
  }

  @override Widget build(BuildContext c) => ListView(padding: const EdgeInsets.all(12), children: [
    Row(children: [const Expanded(child: Text('GIWU AI', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900))),
      DropdownButton<Tier>(value: widget.tier, onChanged: (t) => widget.onTier(t!),
        items: Tier.values.map((t) => DropdownMenuItem(value: t, child: Text(tierName(t)))).toList())]),
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Card(color: const Color(0xFF5B21B6), child: Padding(padding: const EdgeInsets.all(14), child: Text(inspiration)))),
      const SizedBox(width: 10),
      Expanded(child: GestureDetector(onTap: () => ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Opening advertiser: See More / Contact'))),
        child: Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(14),
          child: Text('ADVERTISEMENT\n\n${ads[ad]}', style: const TextStyle(color: Colors.black))))))]),
    const SizedBox(height: 12),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxis