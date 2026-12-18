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
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemBuilder: (_, i) { final f = features[i]; final locked = f.pro && widget.tier == Tier.free;
        return InkWell(onTap: () { if (locked) { ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('Pro / Pro Max only'))); }
          else { Navigator.push(c, MaterialPageRoute(builder: (_) => FeatureScreen(f: f, tier: widget.tier))); } },
          child: Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(f.icon, size: 30), const SizedBox(height: 6),
            Text(locked ? '${f.name}\nPro' : f.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))]))); }),
    const SizedBox(height: 12),
    ...msgs.map((m) => Align(alignment: m.$2 ? Alignment.centerRight : Alignment.centerLeft,
      child: Card(color: m.$2 ? const Color(0xFF8B5CF6) : const Color(0xFF26264A),
        child: Padding(padding: const EdgeInsets.all(12), child: SelectableText(m.$1))))),
    Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
      Expanded(child: TextField(controller: input, decoration: const InputDecoration(hintText: 'Message GIWU...'), onSubmitted: (_) => send())),
      IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file)),
      IconButton(onPressed: sending ? null : send, icon: const Icon(Icons.send))])]);
}

class FeatureScreen extends StatefulWidget {
  final Feature f; final Tier tier;
  const FeatureScreen({super.key, required this.f, required this.tier});
  @override State<FeatureScreen> createState() => _FeatureScreenState();
}
class _FeatureScreenState extends State<FeatureScreen> {
  final text = TextEditingController(); String out = ''; int score = 0; final pts = <Offset>[]; bool loading = false;
  Future<void> run() async {
    final t = text.text.trim(); if (loading) return;
    if (widget.f.name == 'Security' && t.isEmpty) {
      setState(() => out = '15 security tools:\n1 Fake call in danger\n2 Live location to trusted people when travelling\n3 Scam alerts\n4 App scan\n5 Virus scan\n6 Intruder photo after failing password more than twice\n7 Account protection\n8 Password checker\n9 Suspicious link checker\n10 Permission checker\n11 Safe browsing alerts\n12 Emergency SOS\n13 Trusted contacts\n14 Login alerts\n15 Privacy check\n\nAdvanced ones: Pro and Pro Max.');
      return;
    }
    setState(() { loading = true; out = 'GIWU is working...'; });
    final prompt = 'You are GIWU AI feature: ${widget.f.name}. Feature description: ${widget.f.desc} User tier: ${tierName(widget.tier)}. Reply in same language as user. Be clear, simple, step by step. If Coding, give clean complete code and every step to run/build it, unique version ${Random().nextInt(999999)}. If Movie VJ, narrate like an exciting VJ with sounds in words. User request: $t';
    final r = await askGiwu(prompt);
    if (!mounted) return;
    setState(() { loading = false; out = r; });
  }
  @override Widget build(BuildContext c) => Scaffold(appBar: AppBar(title: Text(widget.f.name)),
    body: ListView(padding: const EdgeInsets.all(16), children: [Text(widget.f.desc), const SizedBox(height: 16),
      if (widget.f.name == 'Games') ...[Text('Tap game score: $score', style: const TextStyle(fontSize: 22)),
        ElevatedButton(onPressed: () => setState(() => score++), child: const Text('PLAY')),
        Text(widget.tier == Tier.free ? 'Online rewards: Pro and Pro Max only' : 'Online rewards unlocked')],
      if (widget.f.name == 'Drawing Search') GestureDetector(
        onPanUpdate: (d) => setState(() => pts.add(d.localPosition)),
        child: Container(height: 260, color: Colors.white, child: CustomPaint(painter: Painter(pts)))),
      TextField(controller: text, maxLines: 5, decoration: const InputDecoration(
        hintText: 'Describe what you want to make...', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      Row(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file)),
        Expanded(child: ElevatedButton(onPressed: loading ? null : run, child: Text(loading ? 'Working...' : 'Start with GIWU')))]),
      const SizedBox(height: 16), SelectableText(out)]));
}
class Painter extends CustomPainter { final List<Offset> pts; Painter(this.pts);
  @override void paint(Canvas cv, Size s) { final p = Paint()..color = Colors.black..strokeWidth = 4;
    for (final x in pts) cv.drawCircle(x, 3, p); }
  @override bool shouldRepaint(covariant CustomPainter o) => true; }

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});
  @override Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Discover'), actions: [PopupMenuButton<String>(
      onSelected: (v) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Rediscover GIWU: $v. Info, photos and videos from websites.'))),
      itemBuilder: (_) => ['Rediscover GIWU','Search discoveries','Scary facts','Impossible things','Aliens']
        .map((e) => PopupMenuItem(value: e, child: Text(e))).toList())]),
    body: PageView.builder(scrollDirection: Axis.vertical, itemCount: 10, itemBuilder: (_, i) => Stack(children: [
      Container(margin: const EdgeInsets.all(12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(colors: [Colors.black, Color(0xFF444466)])),
        child: Center(child: Text('Reel ${i + 1} by @creator\nConnect server for real reels', textAlign: TextAlign.center))),
      Positioned(right: 24, bottom: 110, child: Column(children: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.comment)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.share))])),
      Positioned(left: 24, bottom: 30, child: ElevatedButton(onPressed: () {}, child: const Text('Follow')))])));
}

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});
  @override Widget build(BuildContext c) => ListView(children: const [
    ListTile(leading: CircleAvatar(child: Text('G')), title: Text('GIWU AI'), subtitle: Text('Recent texts with GIWU')),
    ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Friend'), subtitle: Text('Follow in Discover to become friends and chat'))]);
}

class ProfileScreen extends StatelessWidget {
  final Tier tier; const ProfileScreen({super.key, required this.tier});
  @override Widget build(BuildContext c) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 52)), const SizedBox(height: 12),
    const Text('@you', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    Text(tierName(tier)), const Text('0 Following    0 Followers    0 Reels'), const SizedBox(height: 12),
    ElevatedButton(onPressed: () {}, child: const Text('Post Reel')),
    const SizedBox(height: 12),
    TextButton(onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('Logout'))]));
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override Widget build(BuildContext c) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (c, s) {
      if (s.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return s.hasData ? const MainScreen() : const LoginScreen();
    });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController(), code = TextEditingController();
  final email = TextEditingController(), pass = TextEditingController();
  String country = '+256', msg = '';
  String? verificationId;
  bool loading = false, useEmail = true, hidePass = true;

  String fullPhone() {
    var n = phone.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (n.startsWith('0')) n = n.substring(1);
    return '$country$n';
  }
  Future<void> saveUser(User u) => FirebaseFirestore.instance
    .collection('users').doc(u.uid).set({
      'email': u.email, 'phone': u.phoneNumber, 'countryCode': country,
      'tier': 'free', 'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

  String nice(Object e) {
    final s = e.toString();
    if (s.contains('invalid-email')) return 'Email is not correct.';
    if (s.contains('weak-password')) return 'Password needs at least 6 characters.';
    if (s.contains('email-already-in-use')) return 'Account exists. Tap Login.';
    if (s.contains('invalid-credential') || s.contains('wrong-password') || s.contains('user-not-found'))
      return 'Wrong email or password. New user? Tap Create account.';
    if (s.contains('operation-not-allowed')) return 'This login is not enabled in Firebase.';
    if (s.contains('invalid-phone-number')) return 'Phone number is not correct.';
    if (s.contains('too-many-requests')) return 'Too many tries. Wait and try again.';
    if (s.contains('network')) return 'No internet. Check data and try again.';
    return 'Failed. Check details and try again.';
  }

  Future<void> emailAuth(bool create) async {
    if (email.text.trim().isEmpty || pass.text.length < 6) {
      setState(() => msg = 'Enter email and password of 6+ characters.'); return;
    }
    setState(() { loading = true; msg = create ? 'Creating account...' : 'Logging in...'; });
    try {
      final r = create
        ? await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email.text.trim(), password: pass.text)
        : await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email.text.trim(), password: pass.text);
      if (r.user != null) await saveUser(r.user!);
    } catch (e) {
      if (mounted) setState(() { loading = false; msg = nice(e); });
    }
  }
  Future<void> resetPass() async {
    if (email.text.trim().isEmpty) { setState(() => msg = 'Type your email first.'); return; }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text.trim());
      setState(() => msg = 'Password reset email sent. Check inbox/spam.');
    } catch (e) { setState(() => msg = nice(e)); }
  }
  Future<void> sendCode() async {
    setState(() { loading = true; msg = 'Sending code to ${fullPhone()}...'; });
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: fullPhone(),
      verificationCompleted: (cred) async {
        final r = await FirebaseAuth.instance.signInWithCredential(cred);
        if (r.user != null) await saveUser(r.user!);
      },
      verificationFailed: (e) {
        if (mounted) setState(() { loading = false; msg = nice(e); });
      },
      codeSent: (id, token) {
        if (mounted) setState(() { loading = false; verificationId = id; msg = 'Code sent by SMS'; });
      },
      codeAutoRetrievalTimeout: (id) => verificationId = id,
    );
  }
  Future<void> verifyCode() async {
    if (verificationId == null) return;
    setState(() { loading = true; msg = 'Checking code...'; });
    try {
      final cred = PhoneAuthProvider.credential(
        verificationId: verificationId!, smsCode: code.text.trim());
      final r = await FirebaseAuth.instance.signInWithCredential(cred);
      if (r.user != null) await saveUser(r.user!);
    } catch (e) {
      if (mounted) setState(() { loading = false; msg = 'Wrong code. Try again.'; });
    }
  }

  @override Widget build(BuildContext c) => Scaffold(body: SafeArea(
    child: ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 40),
      const Text('GIWU AI', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
      const Text('Login with email or phone', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, icon: Icon(Icons.email), label: Text('Email')),
          ButtonSegment(value: false, icon: Icon(Icons.phone), label: Text('Phone')),
        ],
        selected: {useEmail},
        onSelectionChanged: (s) => setState(() { useEmail = s.first; msg = ''; }),
      ),
      const SizedBox(height: 24),
      if (useEmail) ...[
        TextField(controller: email, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email',
            hintText: 'you@example.com', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        TextField(controller: pass, obscureText: hidePass,
          decoration: InputDecoration(labelText: 'Password', border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(hidePass ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => hidePass = !hidePass)))),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: loading ? null : () => emailAuth(false),
          child: Text(loading ? 'Please wait...' : 'Login')),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: loading ? null : () => emailAuth(true),
          child: const Text('Create account')),
        TextButton(onPressed: loading ? null : resetPass,
          child: const Text('Forgot password?')),
      ] else ...[
        Container(decoration: BoxDecoration(border: Border.all(color: Colors.white38),
            borderRadius: BorderRadius.circular(4)),
          child: CountryCodePicker(
            onChanged: (c) => country = c.dialCode ?? '+256',
            initialSelection: 'UG',
            favorite: const ['UG','KE','TZ','RW','NG','GH','ZA','GB','US'],
            alignLeft: true, textStyle: const TextStyle(color: Colors.white),
            dialogBackgroundColor: const Color(0xFF1A1B33),
            dialogTextStyle: const TextStyle(color: Colors.white))),
        const SizedBox(height: 16),
        TextField(controller: phone, keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone number',
            hintText: '745508038', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: loading ? null : sendCode,
          child: Text(loading ? 'Please wait...' : 'Send SMS code')),
        if (verificationId != null) ...[
          const SizedBox(height: 24),
          TextField(controller: code, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'SMS code',
              border: OutlineInputBorder())),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: loading ? null : verifyCode,
            child: const Text('Verify and enter GIWU')),
        ],
      ],
      const SizedBox(height: 16),
      Text(msg, textAlign: TextAlign.center),
    ])));
}

Future<String> askGiwu(String message) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return 'Please login first.';
  final token = await user.getIdToken();
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 60);
  try {
    final req = await client.postUrl(Uri.parse('$serverUrl/chat'));
    req.headers.contentType = ContentType.json;
    req.headers.set('Authorization', 'Bearer $token');
    req.write(jsonEncode({'message': message}));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    final data = jsonDecode(body);
    if (res.statusCode == 200) return data['reply'] ?? 'No reply';
    return data['error'] ?? 'Server error ${res.statusCode}';
  } catch (e) {
    return 'Cannot reach GIWU server. It may be waking up, wait 30 seconds and try again.';
  } finally {
    client.close();
  }
}