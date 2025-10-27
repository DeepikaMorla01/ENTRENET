import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';
import 'dart:math';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const EntreNetApp());
}

class EntreNetApp extends StatelessWidget {
  const EntreNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EntreNet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const SplashScreen(), // Launch splash screen first
    );
  }
}

/* ---------------- SPLASH SCREEN ---------------- */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png', // Your app logo
              height: 120,
            ),
            const SizedBox(height: 20),
            const Text(
              'EntreNet Solutions',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- AUTH PAGE ---------------- */
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool showLogin = true;

  @override
  Widget build(BuildContext context) {
    return showLogin
        ? LoginPage(onSwitch: () => setState(() => showLogin = false))
        : SignupPage(onSwitch: () => setState(() => showLogin = true));
  }
}

/* ---------------- LOGIN PAGE ---------------- */
class LoginPage extends StatefulWidget {
  final VoidCallback onSwitch;
  const LoginPage({super.key, required this.onSwitch});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim());
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const MainTabs()));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text("Login")),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email")),
            TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _login, child: const Text("Login")),
            TextButton(
                onPressed: widget.onSwitch,
                child: const Text("Create account"))
          ]),
        ));
  }
}

/* ---------------- SIGNUP PAGE ---------------- */
class SignupPage extends StatefulWidget {
  final VoidCallback onSwitch;
  const SignupPage({super.key, required this.onSwitch});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _signup() async {
    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim());
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.email)
          .set({
        'name': nameController.text,
        'email': emailController.text,
        'bio': '',
        'skills': '',
      });
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const RoleSelectPage()));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text("Sign Up")),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Full Name")),
            TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email")),
            TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _signup, child: const Text("Sign Up")),
            TextButton(
                onPressed: widget.onSwitch,
                child: const Text("Already have an account? Login"))
          ]),
        ));
  }
}
Future<void> setUserRole(String role) async {
  final user = FirebaseAuth.instance.currentUser!;
  await FirebaseFirestore.instance.collection('users').doc(user.email).set({
    'role': role,
  }, SetOptions(merge: true));
}
class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar: AppBar(title: const Text('Select Role')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.email)
                    .set({'role': 'Entrepreneur'}, SetOptions(merge: true));

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainTabs()),
                );
              },
              child: const Text('Entrepreneur'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.email)
                    .set({'role': 'Mentor'}, SetOptions(merge: true));

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainTabs()),
                );
              },
              child: const Text('Mentor'),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- MAIN TABS ---------------- */
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _currentIndex = 0;
  final List<Widget> _tabs = [
    CompanyTab(),
    const UserTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey[600],
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Company'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'User'),
        ],
      ),
    );
  }
}

/* ---------------- COMPANY TAB ---------------- */
class CompanyTab extends StatelessWidget {
  final int initialTabIndex;
  CompanyTab({super.key, this.initialTabIndex = 0});

  @override
  Widget build(BuildContext context) {
    final List<Tab> companyTabs = const [
      Tab(text: 'Home'),
      Tab(text: 'About'),
      Tab(text: 'Services'),
      Tab(text: 'Notifications'),
      Tab(text: 'Contact Us'),
    ];

    final List<Widget> companyPages = [
      HomePage(),
      AboutPage(),
      ServicesPage(),
      NotificationsPage(),
      ContactUsPage(),
    ];

    return DefaultTabController(
      length: companyTabs.length,
      initialIndex: initialTabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('EntreNet Solutions'),
          bottom: TabBar(tabs: companyTabs, isScrollable: true),
        ),
        body: TabBarView(children: companyPages),
      ),
    );
  }
}


/* ---------------- USER TAB ---------------- */
class UserTab extends StatelessWidget {
  const UserTab({super.key});

  final List<Tab> userTabs = const [
    Tab(text: 'Projects'),
    Tab(text: 'Chat'),
    Tab(text: 'Profile'),
    Tab(text: 'Settings'),
    Tab(text: 'Events'),
  ];

  @override
  Widget build(BuildContext context) {
    final userPages = [
      const ProjectPage(),
      ChatPage(currentUserEmail: FirebaseAuth.instance.currentUser!.email!),
      const ProfilePageFirebase(),
      const SettingsPage(),
      const EventsPage(),
    ];

    return DefaultTabController(
      length: userTabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Dashboard'),
          bottom: TabBar(tabs: userTabs, isScrollable: true),
        ),
        body: TabBarView(children: userPages),
      ),
    );
  }
}

/* ---------------- PROFILE PAGE ---------------- */class ProfilePageFirebase extends StatefulWidget {
  const ProfilePageFirebase({super.key});
  @override
  State<ProfilePageFirebase> createState() => _ProfilePageFirebaseState();
}

class _ProfilePageFirebaseState extends State<ProfilePageFirebase> {
  final user = FirebaseAuth.instance.currentUser!;
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final skillsController = TextEditingController();
  final companyController = TextEditingController();
  final expertiseController = TextEditingController();
  final experienceController = TextEditingController();
  String role = 'User'; // default role

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.email)
        .get();
    if (doc.exists) {
      nameController.text = doc['name'] ?? '';
      bioController.text = doc['bio'] ?? '';
      skillsController.text = doc['skills'] ?? '';
      companyController.text = doc['company'] ?? '';
      expertiseController.text = doc['expertise'] ?? '';
      experienceController.text = doc['experience'] ?? '';
      role = doc['role'] ?? 'User';
      setState(() {});
    }
  }

  Future<void> _saveProfile() async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.email)
        .set({
      'name': nameController.text,
      'email': user.email,
      'bio': bioController.text,
      'skills': skillsController.text,
      'company': companyController.text,
      'expertise': expertiseController.text,
      'experience': experienceController.text,
      'role': role,
    }, SetOptions(merge: true));

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
          TextField(controller: bioController, decoration: const InputDecoration(labelText: "Bio")),
          TextField(controller: skillsController, decoration: const InputDecoration(labelText: "Skills")),
          TextField(controller: companyController, decoration: const InputDecoration(labelText: "Company")),
          TextField(controller: expertiseController, decoration: const InputDecoration(labelText: "Expertise")),
          TextField(controller: experienceController, decoration: const InputDecoration(labelText: "Experience")),

          const SizedBox(height: 16),

          // Role dropdown
          DropdownButtonFormField<String>(
            value: role,
            items: ['User', 'Mentor'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
            onChanged: (val) { if (val != null) setState(() => role = val); },
            decoration: const InputDecoration(labelText: "Role"),
          ),

          const SizedBox(height: 16),
          ElevatedButton(onPressed: _saveProfile, child: const Text("Save Profile")),
          const SizedBox(height: 16),
          ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => const AuthPage()));
              },
              child: const Text("Logout"))
        ],
      ),
    );
  }
}


/* ---------------- COMPANY PAGES ---------------- */
/* ---------------- COMPANY HOME PAGE ---------------- *///ensure this file exists or update import import exists

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<String> features = const [
    'Mentor matching based on startup stage',
    'Secure chat & video calls',
    'Resource library & events',
    'Personalized growth plans',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🔹 Project Logo and Title
        Center(
          child: Column(
            children: [
              Image.asset(
                'assets/images/logo.png', // ✅ Place your logo in assets folder
                height: 90,
              ),
              const SizedBox(height: 10),
              const Text(
                'EntreNet Solutions',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),

        // 🔹 Objectives Section
        Text(
          'Our Objectives',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'EntreNet Solutions helps early-stage entrepreneurs find mentors, '
              'network with peers, and access curated services to grow their startups.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),

        // 🔹 Why Choose Us Section
        Text(
          'Why choose us?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: features
                  .map(
                    (f) => ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: Colors.indigo),
                  title: Text(f),
                ),
              )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 🔹 Quick Actions Section
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.person_search),
              label: const Text('Find Mentor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final currentUserEmail = FirebaseAuth.instance.currentUser?.email ?? '';
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FindMentorPage(currentUserEmail: currentUserEmail),
                  ),
                );
              },
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.group),
              label: const Text('Find Peers'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final currentUserEmail = FirebaseAuth.instance.currentUser?.email ?? '';
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FindPeersPage(currentUserEmail: currentUserEmail),
                  ),
                );
              },
            ),
          ],
        ),
        // 🔹 Upcoming Events button removed

      ],
    );
  }
}

class FindPeersPage extends StatefulWidget {
  final String currentUserEmail;
  const FindPeersPage({super.key, required this.currentUserEmail});

  @override
  State<FindPeersPage> createState() => _FindPeersPageState();
}

class _FindPeersPageState extends State<FindPeersPage> {
  List<Map<String, String>> peers = [];

  @override
  void initState() {
    super.initState();
    _loadPeers();
  }

  Future<void> _loadPeers() async {
    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    peers.clear();
    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['email'] != widget.currentUserEmail) {
        peers.add({
          'name': data['name'],
          'email': data['email'],
          'role': data['role'] ?? ''
        });
      }
    }
    setState(() {});
  }

  void _openChat(String peerEmail, String peerName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          currentUserEmail: widget.currentUserEmail,
          receiverEmail: peerEmail,
          receiverName: peerName,
        ),
      ),
    );
  }

  void _viewProfile(String name, String role) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(name),
        content: Text('Role: $role'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Peers')),
      body: peers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: peers.length,
        itemBuilder: (_, i) {
          final peer = peers[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(peer['name']!),
              subtitle: Text(peer['role'] ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chat, color: Colors.indigo),
                    onPressed: () =>
                        _openChat(peer['email']!, peer['name']!),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info, color: Colors.green),
                    onPressed: () =>
                        _viewProfile(peer['name']!, peer['role']!),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


class FindMentorPage extends StatefulWidget {
  final String currentUserEmail;
  const FindMentorPage({super.key, required this.currentUserEmail});

  @override
  State<FindMentorPage> createState() => _FindMentorPageState();
}

class _FindMentorPageState extends State<FindMentorPage> {
  List<Map<String, dynamic>> mentors = [];
  List<Map<String, dynamic>> filteredMentors = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMentors();
  }

  Future<void> _loadMentors() async {
    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    mentors = snapshot.docs
        .where((doc) =>
    doc['role'] == 'Mentor' &&
        doc['email'] != widget.currentUserEmail)
        .map((doc) => doc.data())
        .toList();
    setState(() => filteredMentors = List.from(mentors));
  }

  void _filterMentors(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredMentors = mentors
          .where((m) => (m['name'] as String).toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Mentor')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Search mentors',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filterMentors,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredMentors.length,
              itemBuilder: (_, index) {
                final mentor = filteredMentors[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(mentor['name']),
                    subtitle: Text(mentor['company'] ?? mentor['email']),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MentorDetailsPage(
                            currentUserEmail: widget.currentUserEmail,
                            mentorData: mentor,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Mentor Details Page
class MentorDetailsPage extends StatelessWidget {
  final Map<String, dynamic> mentorData;
  final String currentUserEmail;
  const MentorDetailsPage({super.key, required this.mentorData, required this.currentUserEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(mentorData['name'])),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Name: ${mentorData['name']}", style: const TextStyle(fontSize: 18)),
            Text("Company: ${mentorData['company'] ?? 'N/A'}"),
            Text("Expertise: ${mentorData['expertise'] ?? 'N/A'}"),
            Text("Experience: ${mentorData['experience'] ?? 'N/A'}"),
            Text("Bio: ${mentorData['bio'] ?? 'N/A'}"),
            Text("Skills: ${mentorData['skills'] ?? 'N/A'}"),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text("Chat"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatWithMentorPage(
                        currentUserEmail: currentUserEmail,
                        mentorEmail: mentorData['email']!,
                        mentorName: mentorData['name']!,
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}


/// Chat page for a single mentor

class ChatWithMentorPage extends StatefulWidget {
  final String mentorName;
  final String mentorEmail;
  final String currentUserEmail;

  const ChatWithMentorPage({
    super.key,
    required this.mentorName,
    required this.mentorEmail,
    required this.currentUserEmail,
  });

  @override
  State<ChatWithMentorPage> createState() => _ChatWithMentorPageState();
}

class _ChatWithMentorPageState extends State<ChatWithMentorPage> {
  final TextEditingController messageController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser!;

  String chatId(String u1, String u2) =>
      u1.hashCode <= u2.hashCode ? '$u1-$u2' : '$u2-$u1';

  Future<void> _sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final id = chatId(widget.currentUserEmail, widget.mentorEmail);
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(id)
        .collection('messages')
        .add({
      'sender': widget.currentUserEmail,
      'receiver': widget.mentorEmail,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    messageController.clear();
  }

  Stream<QuerySnapshot> _getMessages() {
    final id = chatId(widget.currentUserEmail, widget.mentorEmail);
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(id)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.mentorName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getMessages(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('No messages yet'));

                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final isMe = data['sender'] == widget.currentUserEmail;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.indigo : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(color: isMe ? Colors.white : Colors.black),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class AboutPage extends StatelessWidget {
  AboutPage({super.key});

  final List<Map<String, String>> team = [
    {
      'name': 'Deepika Morla',
      'role': 'CEO',
      'image': 'assets/images/team_ceo.jpg',
      'bio': 'Founder & CEO — leads product and strategy.'
    },
    {
      'name': 'Varshini Durga',
      'role': 'CTO',
      'image': 'assets/images/team_cto.jpg',
      'bio': 'Head of engineering — builds scalable systems.'
    },
    {
      'name': 'Meena sai Reddy',
      'role': 'COO',
      'image': 'assets/images/team_coo.jpg',
      'bio': 'Operations & partnerships lead.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'About EntreNet Solutions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          'We are a small team of startup builders and mentors. '
              'Our structure is flat and focused on delivering mentorship and operational support.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Text(
          'Our Team',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Column(
          children: team.map((member) {
            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  radius: 30,
                  backgroundImage: AssetImage(member['image']!),
                ),
                title: Text(
                  member['name']!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(member['role']!),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      title: Text(member['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(member['image']!, height: 120, fit: BoxFit.cover),
                          ),
                          const SizedBox(height: 10),
                          Text(member['bio']!, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        )
                      ],
                    ),
                  );
                },
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class ServicesPage extends StatelessWidget {
  final List<Map<String, String>> services = [
    {'title': 'Mentorship Programs', 'desc': '1:1 mentoring, office hours, pitch feedback.'},
    {'title': 'Workshops & Events', 'desc': 'Topic-based workshops on fundraising, growth.'},
    {'title': 'Consulting', 'desc': 'Product-market fit, GTM strategy, hiring plans.'},
    {'title': 'Coaching Packages', 'desc': '3-6 months growth coaching for founders.'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: services.length,
      itemBuilder: (context, i) {
        final s = services[i];
        return Card(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: Icon(Icons.miscellaneous_services),
            title: Text(s['title']!),
            subtitle: Text(s['desc']!),
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s['title']!, style: Theme.of(context).textTheme.titleLarge),
                      SizedBox(height: 8),
                      Text(s['desc']!),
                      SizedBox(height: 12),
                      ElevatedButton(
                        child: Text('Request Service'),
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Request sent')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, String>> _notes = [
    {'title': 'New Mentor: Anita', 'time': '2 hrs ago'},
    {'title': 'Workshop: Pitching 101', 'time': 'Yesterday'},
    {'title': 'Message from Rohit', 'time': '3 days ago'},
  ];

  @override
  Widget build(BuildContext context) {
    return _notes.isEmpty
        ? const Center(child: Text('No notifications'))
        : ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _notes.length,
      itemBuilder: (context, i) {
        final n = _notes[i];
        return Dismissible(
          key: ValueKey(n['title']! + i.toString()),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => setState(() => _notes.removeAt(i)),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.notifications),
              title: Text(n['title']!),
              subtitle: Text(n['time']!),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Open: ${n['title']}')),
                );
              },
            ),
          ),
        );
      },
    );
  }
}


class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  final String email = 'contact@entrenet.co';
  final String phone = '+91-9876543210';
  final String address = 'Block A, Startup Hub, Hitech City, Hyderabad, India';
  final double lat = 17.448;
  final double lng = 78.391;

  Future<void> _openEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Enquiry from App&body=Hello EntreNet,',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint('Could not launch email app');
    }
  }

  Future<void> _openPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      debugPrint('Could not launch phone app');
    }
  }

  Future<void> _openMap() async {
    final Uri mapUri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch map');
    }
  }

  Future<void> _openWebsite() async {
    final Uri url = Uri.parse('https://example.com');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch website');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Contact Us', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(address),
            subtitle: const Text('Open: Mon-Fri 9:30 AM - 6 PM'),
            trailing: TextButton(
              onPressed: _openMap,
              child: const Text('Open map'),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.email),
            title: Text(email),
            onTap: _openEmail,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.phone),
            title: Text(phone),
            onTap: _openPhone,
          ),
        ),
        const SizedBox(height: 16),
        Text('Follow Us', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.link),
              label: const Text('Website'),
              onPressed: _openWebsite,
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.alternate_email),
              label: const Text('Email'),
              onPressed: _openEmail,
            ),
          ],
        ),
      ],
    );
  }
}


/* ---------------- USER PAGES ---------------- */
class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key});

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final TextEditingController _projectController = TextEditingController();
  List<String> _projects = ["Startup Alpha", "App Beta", "Consultancy Gamma"];

  void _addProject() {
    final name = _projectController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _projects.add(name);
    });
    _projectController.clear();
  }

  void _deleteProject(int index) {
    setState(() {
      _projects.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Entrepreneur Projects',
          style: TextStyle(color: Colors.white), // title text color
        ),
        backgroundColor: Colors.purple[200], // light purple
        iconTheme: const IconThemeData(color: Colors.white), // icons color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Input Field + Add Button
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _projectController,
                        decoration: const InputDecoration(
                          hintText: "Enter project name",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _addProject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Projects List
            Expanded(
              child: _projects.isEmpty
                  ? Center(
                child: Text(
                  "No projects added yet.",
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              )
                  : ListView.builder(
                itemCount: _projects.length,
                itemBuilder: (_, index) {
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo[100],
                        child: Icon(Icons.work, color: Colors.indigo[700]),
                      ),
                      title: Text(
                        _projects[index],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: const Text("Project description or role"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _deleteProject(index),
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
class ChatPage extends StatefulWidget {
  final String currentUserEmail;
  const ChatPage({super.key, required this.currentUserEmail});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final user = FirebaseAuth.instance.currentUser!;

  List<Map<String, String>> mentors = [];
  List<Map<String, String>> entrepreneurs = [];

  final List<Map<String, String>> leadership = [
    {
      'name': 'Deepika Morla',
      'role': 'CEO',
      'email': 'ceo@company.com',
      'image': 'assets/images/team_ceo.jpg'
    },
    {
      'name': 'Varshini Durga',
      'role': 'CTO',
      'email': 'cto@company.com',
      'image': 'assets/images/team_cto.jpg'
    },
    {
      'name': 'Meena Sai Reddy',
      'role': 'COO',
      'email': 'coo@company.com',
      'image': 'assets/images/team_coo.jpg'
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    mentors.clear();
    entrepreneurs.clear();
    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['role'] == 'Mentor' && data['email'] != widget.currentUserEmail) {
        mentors.add({'name': data['name'], 'email': data['email']});
      }
      if (data['role'] == 'Entrepreneur' && data['email'] != widget.currentUserEmail) {
        entrepreneurs.add({'name': data['name'], 'email': data['email']});
      }
    }
    setState(() {});
  }

  String chatId(String u1, String u2) =>
      u1.hashCode <= u2.hashCode ? '$u1-$u2' : '$u2-$u1';

  void _openChat(String peerName, String peerEmail) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(
          currentUserEmail: widget.currentUserEmail,
          receiverEmail: peerEmail,
          receiverName: peerName,
        ),
      ),
    );
  }

  Widget _buildListTab(List<Map<String, String>> users) {
    if (users.isEmpty) return const Center(child: CircularProgressIndicator());
    return ListView.separated(
      itemCount: users.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final u = users[i];
        return ListTile(
          leading: CircleAvatar(child: Text(u['name']![0])),
          title: Text(u['name']!),
          trailing: const Icon(Icons.chat),
          onTap: () => _openChat(u['name']!, u['email']!),
        );
      },
    );
  }

  Widget _buildLeadershipTab() {
    return ListView.separated(
      itemCount: leadership.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final l = leadership[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: AssetImage(l['image']!),
            radius: 25,
          ),
          title: Text(l['name']!),
          subtitle: Text(l['role']!),
          trailing: const Icon(Icons.chat),
          onTap: () => _openChat(l['name']!, l['email']!),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: Colors.indigo,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: 'AI Bot'),
              Tab(text: 'Mentors'),
              Tab(text: 'Entrepreneurs'),
              Tab(text: 'Leadership'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListTab([{'name': 'AI Bot', 'email': 'AI Bot'}]),
                _buildListTab(mentors),
                _buildListTab(entrepreneurs),
                _buildLeadershipTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatDetailPage extends StatefulWidget {
  final String currentUserEmail;
  final String receiverEmail;
  final String receiverName;

  const ChatDetailPage({
    super.key,
    required this.currentUserEmail,
    required this.receiverEmail,
    required this.receiverName,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _controller = TextEditingController();

  String chatId(String u1, String u2) => u1.hashCode <= u2.hashCode ? '$u1-$u2' : '$u2-$u1';

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final id = chatId(widget.currentUserEmail, widget.receiverEmail);

    // Add user message
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(id)
        .collection('messages')
        .add({
      'sender': widget.currentUserEmail,
      'receiver': widget.receiverEmail,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    _controller.clear();

    // ✅ Trigger AI bot response if chatting with AI Bot
    if (widget.receiverEmail == 'AI Bot') {
      _sendAiResponse(id, text);
    }
  }

// Sends AI Bot response immediately
  Future<void> _sendAiResponse(String chatId, String userMessage) async {
    final answer = _aiBotResponse(userMessage);

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'sender': 'AI Bot',
      'receiver': widget.currentUserEmail,
      'text': answer,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }


  // ✅ Enhanced AI bot logic

  String _aiBotResponse(String message) {
    final msg = message.toLowerCase();
    final random = Random();

    // Greeting responses
    final greetings = [
      "Hi there! How can I assist you today?",
      "Hello! How's your startup journey going?",
      "Hey! Hope you're having a productive day!"
    ];

    // How are you responses
    final howAreYou = [
      "I'm doing great! How about you?",
      "All systems running smoothly! How's your day?",
      "Feeling helpful today! How can I assist you?"
    ];

    // Mentor-related responses
    final mentorReplies = [
      "You can contact mentors from the mentor tab.",
      "Try sending a chat request to mentors to get guidance.",
      "Mentors are ready to help in the Mentors tab."
    ];

    // Startup-related responses
    final startupReplies = [
      "Focus on building an MVP, networking, and validating your idea.",
      "Early-stage startups should prioritize customer feedback and MVP.",
      "Networking with peers helps validate your startup quickly."
    ];

    // Leadership responses
    final leaderReplies = [
      "You can chat with company leaders in the Leadership tab.",
      "Check the Leadership tab to connect with CEO, CTO, and COO."
    ];

    // Casual conversation
    final casualReplies = [
      "Tell me more about your project.",
      "Do you need help with mentoring or networking?",
      "What stage is your startup at currently?"
    ];

    // Match messages
    if (msg.contains('hi') || msg.contains('hello') || msg.contains('hey')) {
      return greetings[random.nextInt(greetings.length)];
    }

    if (msg.contains('how are you')) {
      return howAreYou[random.nextInt(howAreYou.length)];
    }

    if (msg.contains('mentor')) {
      return mentorReplies[random.nextInt(mentorReplies.length)];
    }

    if (msg.contains('startup') || msg.contains('idea')) {
      return startupReplies[random.nextInt(startupReplies.length)];
    }

    if (msg.contains('leader') || msg.contains('ceo') || msg.contains('cto') || msg.contains('coo')) {
      return leaderReplies[random.nextInt(leaderReplies.length)];
    }

    // Default casual replies
    return casualReplies[random.nextInt(casualReplies.length)];
  }


  Stream<QuerySnapshot> _getMessages() {
    final id = chatId(widget.currentUserEmail, widget.receiverEmail);
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(id)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.receiverName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getMessages(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Center(child: Text('No messages yet'));

                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final isMe = data['sender'] == widget.currentUserEmail;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.indigo : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(color: isMe ? Colors.white : Colors.black),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



//import 'package:flutter/material.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  final user = FirebaseAuth.instance.currentUser!;

  void _changePasswordDialog() {
    final TextEditingController _passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Change Password"),
        content: TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: "Enter new password (min 6 chars)",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPass = _passwordController.text.trim();
              if (newPass.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password must be at least 6 characters")),
                );
                return;
              }
              try {
                await user.updatePassword(newPass);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password changed successfully!")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _openPrivacyPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(primary: Colors.indigo),
      ),
      theme: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(primary: Colors.indigo),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Settings",style:TextStyle(color: Colors.white),
          ),  backgroundColor: Colors.purple[200], // light purple
          iconTheme: const IconThemeData(color: Colors.white), // icons color
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "App Settings",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Dark Mode Toggle
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SwitchListTile(
                title: const Text("Dark Mode", style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text("Toggle between dark and light themes"),
                value: _isDarkMode,
                onChanged: (value) {
                  setState(() => _isDarkMode = value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(value ? "Dark Mode Enabled" : "Light Mode Enabled"),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                activeColor: Colors.indigo,
              ),
            ),
            const SizedBox(height: 12),

            // Notifications Toggle
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SwitchListTile(
                title: const Text("Push Notifications", style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text("Enable or disable notifications"),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(value ? "Notifications Enabled" : "Notifications Disabled"),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                activeColor: Colors.indigo,
              ),
            ),
            const SizedBox(height: 24),

            // Change Password Option
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.lock, color: Colors.indigo),
                title: const Text("Change Password"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: _changePasswordDialog,
              ),
            ),
            const SizedBox(height: 12),

            // Privacy Policy Option
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.privacy_tip, color: Colors.indigo),
                title: const Text("Privacy Policy"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: _openPrivacyPolicy,
              ),
            ),
            const SizedBox(height: 30),

            // Logout Button
            // Logout Button
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) {
                      // Navigate to AuthPage and remove all previous routes
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const AuthPage()),
                            (route) => false,
                      );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error signing out: $e")),
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.white), // Icon color white
                label: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.white), // Text color white
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[200], // Light purple background
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
//import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Text(
            '''
Privacy Policy

We respect your privacy and are committed to protecting your personal data.

1. **Information Collection**
   We collect information like name, email, and preferences to enhance user experience.

2. **Data Usage**
   Your data is used solely for improving services, personalization, and secure login.

3. **Data Protection**
   We use secure Firebase authentication and encryption for all user data.

4. **Third-Party Sharing**
   We do not sell or share your personal data with any third-party organizations.

5. **Your Rights**
   You can request data deletion or account removal anytime via the app settings.

6. **Policy Updates**
   This policy may change periodically, and updates will be notified in-app.

If you have any questions, contact us at: support@yourapp.com
            ''',
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ),
    );
  }
}


class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          "Upcoming Events",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        eventCard(
          "Startup Meet 2025",
          "A networking event for emerging entrepreneurs to connect with investors.",
          "November 10, 2025",
          "Hyderabad",
        ),
        eventCard(
          "Tech Innovators Summit",
          "Discuss trends in AI, Blockchain, and business growth.",
          "December 5, 2025",
          "Bangalore",
        ),
        eventCard(
          "Women Entrepreneurs Expo",
          "Empowering women-led startups and small businesses.",
          "January 15, 2026",
          "Delhi",
        ),
      ],
    );
  }

  Widget eventCard(String title, String desc, String date, String place) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(desc),
            const SizedBox(height: 6),
            Text("📅 $date"),
            Text("📍 $place"),
          ],
        ),
      ),
    );
  }
}
