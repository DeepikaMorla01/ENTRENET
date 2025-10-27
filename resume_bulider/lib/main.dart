import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  import 'package:flutter/material.dart';
  import 'package:provider/provider.dart';
  import 'package:fluttertoast/fluttertoast.dart';

  void main() {
    runApp(
      ChangeNotifierProvider(
        create: (_) => ResumeProvider(),
        child: const ResumeApp(),
      ),
    );
  }

// ----------------- App -----------------
  class ResumeApp extends StatelessWidget {
  const ResumeApp({super.key});

  @override
  Widget build(BuildContext context) {
  return MaterialApp(
  title: 'Resume Builder',
  debugShowCheckedModeBanner: false,
  theme: ThemeData(primarySwatch: Colors.teal),
  home: const MainScreen(),
  );
  }
  }

// ----------------- Provider -----------------
  class ResumeProvider extends ChangeNotifier {
  String name = '';
  String email = '';
  String phone = '';
  String education = '';
  String experience = '';
  String skills = '';

  void updatePersonal({required String name, required String email, required String phone}) {
  this.name = name;
  this.email = email;
  this.phone = phone;
  notifyListeners();
  }

  void updateEducation(String edu) {
  education = edu;
  notifyListeners();
  }

  void updateExperience(String exp) {
  experience = exp;
  notifyListeners();
  }

  void updateSkills(String skill) {
  skills = skill;
  notifyListeners();
  }
  }

// ----------------- MainScreen -----------------
  class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
  }

  class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
  const HomePage(),
  const PersonalInfoPage(),
  const EducationPage(),
  const ExperiencePage(),
  const SkillsPage(),
  const ResumePreviewPage(),
  ];

  final List<String> _titles = [
  'Home',
  'Personal Info',
  'Education',
  'Experience',
  'Skills',
  'Preview Resume',
  ];

  @override
  Widget build(BuildContext context) {
  return Scaffold(
  appBar: AppBar(title: Text(_titles[_currentIndex]), centerTitle: true),
  body: _pages[_currentIndex],
  bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  selectedItemColor: Colors.teal,
  currentIndex: _currentIndex,
  onTap: (index) => setState(() => _currentIndex = index),
  items: const [
  BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
  BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Personal'),
  BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Education'),
  BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Experience'),
  BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Skills'),
  BottomNavigationBarItem(icon: Icon(Icons.preview), label: 'Preview'),
  ],
  ),
  );
  }
  }

// ----------------- Pages -----------------
  class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
  return Center(
  child: Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: const [
  Icon(Icons.note_alt, size: 80, color: Colors.teal),
  SizedBox(height: 20),
  Text(
  'Welcome to Resume Builder App',
  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
  ),
  SizedBox(height: 10),
  Text('Fill in your details and preview your professional resume.'),
  ],
  ),
  );
  }
  }

  class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});
  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
  }

  class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
  nameController.dispose();
  emailController.dispose();
  phoneController.dispose();
  super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final provider = Provider.of<ResumeProvider>(context);

  return Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
  children: [
  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
  const SizedBox(height: 16),
  TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
  const SizedBox(height: 16),
  TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone')),
  const SizedBox(height: 24),
  ElevatedButton(
  onPressed: () {
  if (nameController.text.isEmpty || emailController.text.isEmpty || phoneController.text.isEmpty) {
  Fluttertoast.showToast(msg: "Please fill all fields");
  return;
  }
  provider.updatePersonal(
  name: nameController.text,
  email: emailController.text,
  phone: phoneController.text,
  );
  Fluttertoast.showToast(msg: "Personal info saved!");
  },
  child: const Text('Save Personal Info'),
  ),
  ],
  ),
  );
  }
  }

  class EducationPage extends StatefulWidget {
  const EducationPage({super.key});
  @override
  State<EducationPage> createState() => _EducationPageState();
  }

  class _EducationPageState extends State<EducationPage> {
  final eduController = TextEditingController();
  @override
  Widget build(BuildContext context) {
  final provider = Provider.of<ResumeProvider>(context);
  return Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
  children: [
  TextField(controller: eduController, decoration: const InputDecoration(labelText: 'Education')),
  const SizedBox(height: 24),
  ElevatedButton(
  onPressed: () {
  if (eduController.text.isEmpty) {
  Fluttertoast.showToast(msg: "Enter education details");
  return;
  }
  provider.updateEducation(eduController.text);
  Fluttertoast.showToast(msg: "Education saved!");
  },
  child: const Text('Save Education'),
  ),
  ],
  ),
  );
  }
  }

  class ExperiencePage extends StatefulWidget {
  const ExperiencePage({super.key});
  @override
  State<ExperiencePage> createState() => _ExperiencePageState();
  }

  class _ExperiencePageState extends State<ExperiencePage> {
  final expController = TextEditingController();
  @override
  Widget build(BuildContext context) {
  final provider = Provider.of<ResumeProvider>(context);
  return Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
  children: [
  TextField(controller: expController, decoration: const InputDecoration(labelText: 'Experience')),
  const SizedBox(height: 24),
  ElevatedButton(
  onPressed: () {
  if (expController.text.isEmpty) {
  Fluttertoast.showToast(msg: "Enter experience details");
  return;
  }
  provider.updateExperience(expController.text);
  Fluttertoast.showToast(msg: "Experience saved!");
  },
  child: const Text('Save Experience'),
  ),
  ],
  ),
  );
  }
  }

  class SkillsPage extends StatefulWidget {
  const SkillsPage({super.key});
  @override
  State<SkillsPage> createState() => _SkillsPageState();
  }

  class _SkillsPageState extends State<SkillsPage> {
  final skillController = TextEditingController();
  @override
  Widget build(BuildContext context) {
  final provider = Provider.of<ResumeProvider>(context);
  return Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
  children: [
  TextField(controller: skillController, decoration: const InputDecoration(labelText: 'Skills')),
  const SizedBox(height: 24),
  ElevatedButton(
  onPressed: () {
  if (skillController.text.isEmpty) {
  Fluttertoast.showToast(msg: "Enter skills");
  return;
  }
  provider.updateSkills(skillController.text);
  Fluttertoast.showToast(msg: "Skills saved!");
  },
  child: const Text('Save Skills'),
  ),
  ],
  ),
  );
  }
  }

  class ResumePreviewPage extends StatelessWidget {
  const ResumePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
  final provider = Provider.of<ResumeProvider>(context);

  return Padding(
  padding: const EdgeInsets.all(16),
  child: Card(
  elevation: 4,
  child: Padding(
  padding: const EdgeInsets.all(24),
  child: SingleChildScrollView(
  child: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  Text(provider.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
  const SizedBox(height: 8),
  Text('Email: ${provider.email}'),
  Text('Phone: ${provider.phone}'),
  const Divider(height: 24),
  Text('Education', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  Text(provider.education),
  const Divider(height: 24),
  Text('Experience', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  Text(provider.experience),
  const Divider(height: 24),
  Text('Skills', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
  Text(provider.skills),
  ],
  ),
  ),
  ),
  ),
  );
  }
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
