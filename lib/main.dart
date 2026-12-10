
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'map_page.dart';

const String supabaseUrl =
    'https://mntfywvzfuwsnsbvmota.supabase.co';

const String supabasePublishableKey =
    'sb_publishable_Wrx_uQtAGWQ2uWwx9wyzVg_T8ZYCxtY';

final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabasePublishableKey,
    );
    runApp(const TreasureHuntApp());
  } catch (e) {
    runApp(StartupErrorApp(error: e.toString()));
  }
}

class TreasureHuntApp extends StatelessWidget {
  const TreasureHuntApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Treasure Hunt',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  final String error;

  const StartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Connection error:\n$error'),
          ),
        ),
      ),
    );
  }
}

// AUTH GATE

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            snapshot.data?.session ?? supabase.auth.currentSession;

        if (session == null) {
          return const PlayerAuthPage();
        }

        return const HomeScreen();
      },
    );
  }
}

// PLAYER REGISTER AND LOGIN

class PlayerAuthPage extends StatefulWidget {
  const PlayerAuthPage({super.key});

  @override
  State<PlayerAuthPage> createState() => _PlayerAuthPageState();
}

class _PlayerAuthPageState extends State<PlayerAuthPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isRegister = true;
  bool loading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (isRegister && name.isEmpty) {
      showMessage('Enter your name');
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      showMessage('Enter email and password');
      return;
    }

    if (isRegister && password.length < 6) {
      showMessage('Password must have at least 6 characters');
      return;
    }

    setState(() => loading = true);

    try {
      if (isRegister) {
        final response = await supabase.auth.signUp(
          email: email,
          password: password,
          data: {'username': name},
        );

        if (!mounted) return;

        if (response.session == null) {
          showMessage(
            'Registration successful. Check your email to confirm your account.',
          );
        } else {
          showMessage('Account created successfully!');
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (!mounted) return;
        showMessage('Login successful!');
      }
    } catch (e) {
      if (mounted) {
        showMessage('Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.workspace_premium,
                size: 90,
                color: Colors.amber,
              ),
              const SizedBox(height: 15),
              const Text(
                'TREASURE HUNT',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isRegister ? 'CREATE PLAYER ACCOUNT' : 'PLAYER LOGIN',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 30),
              if (isRegister) ...[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Player Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
              ],
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(isRegister ? 'REGISTER' : 'LOGIN'),
                  ),
                ),
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : () {
                        setState(() {
                          isRegister = !isRegister;
                        });
                      },
                child: Text(
                  isRegister
                      ? 'Already have an account? Login'
                      : 'New player? Create account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final pages = const [
    TreasurePage(),
    HuntersPage(),
    PinPage(),
    MapPage(),
    QRScannerPage(),
    ProfilePage(),
  ];

  Future<void> openAdmin() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminLoginPage(),
      ),
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TREASURE HUNT',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: openAdmin,
            icon: const Icon(
              Icons.admin_panel_settings,
              color: Colors.amber,
            ),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Hunters',
          ),
          NavigationDestination(
            icon: Icon(Icons.key_outlined),
            selectedIcon: Icon(Icons.key),
            label: 'Enter PIN',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            selectedIcon: Icon(Icons.qr_code),
            label: 'Scan QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// TREASURE LIST

class TreasurePage extends StatefulWidget {
  const TreasurePage({super.key});

  @override
  State<TreasurePage> createState() => _TreasurePageState();
}

class _TreasurePageState extends State<TreasurePage> {
  late Future<List<Map<String, dynamic>>> treasures;

  @override
  void initState() {
    super.initState();
    loadTreasures();
  }

  void loadTreasures() {
    treasures = supabase
        .from('treasures')
        .select(
          'id, title, description, reward, clue, is_active, created_at',
        )
        .eq('is_active', true)
        .order('created_at', ascending: false);
  }

  Future<void> refreshTreasures() async {
    setState(loadTreasures);
    await treasures;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refreshTreasures,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: treasures,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.amber),
            );
          }

          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.all(25),
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.redAccent,
                  size: 60,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Could not load treasures',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20),
                ),
                Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(loadTreasures);
                  },
                  child: const Text('TRY AGAIN'),
                ),
              ],
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(25),
              children: const [
                SizedBox(height: 50),
                Icon(
                  Icons.workspace_premium,
                  color: Colors.amber,
                  size: 75,
                ),
                SizedBox(height: 20),
                Text(
                  'No Active Treasures Yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'New treasure hunts will appear here.',
                  textAlign: TextAlign.center,
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Icon(
                Icons.workspace_premium,
                color: Colors.amber,
                size: 65,
              ),
              const Text(
                'Find The Treasure!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ...items.map((item) => TreasureCard(item: item)),
            ],
          );
        },
      ),
    );
  }
}

class TreasureCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const TreasureCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final title = item['title']?.toString() ?? 'Treasure';
    final description = item['description']?.toString() ?? '';
    final reward = item['reward']?.toString() ?? '';
    final clue = item['clue']?.toString() ?? '';

    return Card(
      color: const Color(0xFF252525),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.diamond,
              color: Colors.amber,
              size: 42,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(description),
            ],
            if (reward.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Reward: $reward',
                style: const TextStyle(color: Colors.amber),
              ),
            ],
            if (clue.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('Clue: $clue'),
            ],
          ],
        ),
      ),
    );
  }
}

// HUNTERS

class HuntersPage extends StatelessWidget {
  const HuntersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: 65,
              color: Colors.amber,
            ),
            SizedBox(height: 15),
            Text(
              'Nearby Hunters',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Live GPS and nearby hunter sharing '
              'will be connected in the next phase.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

// PIN PAGE

class PinPage extends StatefulWidget {
  const PinPage({super.key});

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  final pinController = TextEditingController();

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock_open,
            color: Colors.amber,
            size: 75,
          ),
          const SizedBox(height: 20),
          const Text(
            'Enter Treasure PIN',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: pinController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Secret PIN',
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Secure server PIN verification '
            'will be added in the next phase.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// QR SCANNER

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  bool processing = false;
  Map<String, dynamic>? treasure;
  String? errorMessage;

  final MobileScannerController scannerController =
      MobileScannerController();

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  Future<void> scanQR(BarcodeCapture capture) async {
    if (processing || treasure != null) return;

    final codes = capture.barcodes;
    if (codes.isEmpty) return;

    final value = codes.first.rawValue?.trim();
    if (value == null || value.isEmpty) return;

    setState(() {
      processing = true;
      errorMessage = null;
    });

    // QR must contain a Treasure UUID.
    final uuidPattern = RegExp(
      r'^[0-9a-fA-F]{8}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{4}-'
      r'[0-9a-fA-F]{12}$',
    );

    if (!uuidPattern.hasMatch(value)) {
      setState(() {
        errorMessage =
            'Invalid QR Code. Please scan a valid Treasure QR.';
        processing = false;
      });
      return;
    }

    try {
      final result = await supabase
          .from('treasures')
          .select(
            'id, title, description, reward, clue, is_active',
          )
          .eq('id', value)
          .eq('is_active', true)
          .maybeSingle();

      if (!mounted) return;

      if (result == null) {
        setState(() {
          errorMessage =
              'Treasure not found or this hunt is inactive.';
          processing = false;
        });
        return;
      }

      setState(() {
        treasure = result;
        processing = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'QR scan error: $e';
        processing = false;
      });
    }
  }

  Future<void> scanAgain() async {
    setState(() {
      treasure = null;
      errorMessage = null;
      processing = false;
    });

    await scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 10),
        const Icon(
          Icons.qr_code_scanner,
          color: Colors.amber,
          size: 65,
        ),
        const SizedBox(height: 12),
        const Text(
          'SCAN TREASURE QR',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Scan the QR code placed by the Admin '
          'to discover your treasure clue.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 25),

        if (treasure == null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 320,
              child: MobileScanner(
                controller: scannerController,
                onDetect: scanQR,
              ),
            ),
          ),
          const SizedBox(height: 18),

          if (processing)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.amber,
              ),
            ),

          if (errorMessage != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: scanAgain,
              icon: const Icon(Icons.refresh),
              label: const Text('SCAN AGAIN'),
            ),
          ],
        ],

        if (treasure != null) ...[
          Card(
            color: const Color(0xFF252525),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Icon(
                      Icons.workspace_premium,
                      color: Colors.amber,
                      size: 65,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Center(
                    child: Text(
                      'TREASURE DISCOVERED!',
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(height: 30),
                  Text(
                    treasure!['title']?.toString() ?? 'Treasure',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'DESCRIPTION',
                    style: TextStyle(color: Colors.amber),
                  ),
                  Text(
                    treasure!['description']?.toString() ?? '',
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'YOUR CLUE',
                    style: TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    treasure!['clue']?.toString() ??
                        'No clue available.',
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'REWARD',
                    style: TextStyle(color: Colors.amber),
                  ),
                  Text(
                    treasure!['reward']?.toString() ?? '',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Search within the designated 100 metre '
                    'area. Follow the clue and stay safe.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: scanAgain,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Padding(
                padding: EdgeInsets.all(13),
                child: Text('SCAN ANOTHER QR'),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// PLAYER PROFILE

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = true;
  bool sharing = false;

  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    setState(() => loading = true);

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        if (mounted) {
          setState(() => loading = false);
        }
        return;
      }

      final data = await supabase
          .from('profiles')
          .select('username, player_code, share_location')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        profile = data;
        sharing = data?['share_location'] == true;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile error: $e')),
      );
    }
  }

  Future<void> updateSharing(bool value) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final oldValue = sharing;
    setState(() => sharing = value);

    try {
      await supabase
          .from('profiles')
          .update({'share_location': value})
          .eq('id', user.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Location sharing enabled'
                : 'Location sharing disabled',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => sharing = oldValue);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update error: $e')),
      );
    }
  }

  Future<void> copyCode() async {
    final code = profile?['player_code']?.toString();
    if (code == null || code.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: code));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Player Code copied!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.amber,
        ),
      );
    }

    final name = profile?['username']?.toString() ?? 'Player';
    final email = user?.email ?? 'No email';
    final code = profile?['player_code']?.toString() ?? '';

    return RefreshIndicator(
      onRefresh: loadProfile,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 48,
            backgroundColor: Colors.amber,
            child: Icon(
              Icons.person,
              size: 55,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 30),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.key,
                    color: Colors.amber,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'MY PLAYER CODE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 15),
                  SelectableText(
                    code.isEmpty ? 'Code unavailable' : code,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: code.isEmpty ? null : copyCode,
                      icon: const Icon(Icons.copy),
                      label: const Text('COPY MY CODE'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Keep this code private. You will need it '
                    'when confirming your treasure find.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.location_on,
                color: Colors.amber,
              ),
              title: const Text('Location Sharing'),
              subtitle: const Text(
                'Allow nearby hunters to see your approximate location',
              ),
              value: sharing,
              activeThumbColor: Colors.amber,
              onChanged: updateSharing,
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: loadProfile,
            icon: const Icon(Icons.refresh),
            label: const Text('REFRESH PROFILE'),
          ),
        ],
      ),
    );
  }
}

// ADMIN LOGIN

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Enter email and password');
      return;
    }

    setState(() => loading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('Login failed');
      }

      final admin = await supabase
          .from('admins')
          .select('user_id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (!mounted) return;

      if (admin == null) {
        await supabase.auth.signOut();
        showMessage('You are not an authorized admin');
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminDashboardPage(),
        ),
      );
    } catch (e) {
      showMessage('Login error: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADMIN LOGIN')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 85,
                color: Colors.amber,
              ),
              const SizedBox(height: 20),
              const Text(
                'Admin Access',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Admin Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : login,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text('LOGIN'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ADMIN DASHBOARD

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final rewardController = TextEditingController();
  final clueController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  bool isActive = true;
  bool saving = false;

  late Future<List<Map<String, dynamic>>> treasureList;

  @override
  void initState() {
    super.initState();
    loadTreasures();
  }

  void loadTreasures() {
    treasureList = supabase
        .from('treasures')
        .select(
          'id, title, description, reward, clue, is_active, created_at',
        )
        .order('created_at', ascending: false);
  }

  Future<void> refreshList() async {
    setState(loadTreasures);
    await treasureList;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    rewardController.dispose();
    clueController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> addTreasure() async {
    final title = titleController.text.trim();

    final latitude =
        double.tryParse(latitudeController.text.trim());

    final longitude =
        double.tryParse(longitudeController.text.trim());

    if (title.isEmpty || latitude == null || longitude == null) {
      showMessage('Enter title and valid GPS coordinates');
      return;
    }

    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      showMessage('Invalid GPS coordinates');
      return;
    }

    setState(() => saving = true);

    try {
      await supabase.from('treasures').insert({
        'title': title,
        'description': descriptionController.text.trim(),
        'reward': rewardController.text.trim(),
        'clue': clueController.text.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'is_active': isActive,
      });

      if (!mounted) return;

      titleController.clear();
      descriptionController.clear();
      rewardController.clear();
      clueController.clear();
      latitudeController.clear();
      longitudeController.clear();

      setState(() {
        isActive = true;
        loadTreasures();
      });

      showMessage('Treasure added successfully!');
    } catch (e) {
      showMessage('Could not add treasure: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Future<void> editTreasure(Map<String, dynamic> item) async {
    final id = item['id'];

    final title = TextEditingController(
      text: item['title']?.toString() ?? '',
    );

    final description = TextEditingController(
      text: item['description']?.toString() ?? '',
    );

    final reward = TextEditingController(
      text: item['reward']?.toString() ?? '',
    );

    final clue = TextEditingController(
      text: item['clue']?.toString() ?? '',
    );

    bool active = item['is_active'] == true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Treasure'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: title,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                      ),
                    ),
                    TextField(
                      controller: description,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    TextField(
                      controller: reward,
                      decoration: const InputDecoration(
                        labelText: 'Reward',
                      ),
                    ),
                    TextField(
                      controller: clue,
                      decoration: const InputDecoration(
                        labelText: 'Clue',
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Active'),
                      value: active,
                      onChanged: (value) {
                        setDialogState(() {
                          active = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, false),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, true),
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && title.text.trim().isNotEmpty) {
      try {
        await supabase
            .from('treasures')
            .update({
          'title': title.text.trim(),
          'description': description.text.trim(),
          'reward': reward.text.trim(),
          'clue': clue.text.trim(),
          'is_active': active,
        }).eq('id', id);

        if (!mounted) return;

        showMessage('Treasure updated successfully!');
        await refreshList();
      } catch (e) {
        if (mounted) {
          showMessage('Update error: $e');
        }
      }
    }

    title.dispose();
    description.dispose();
    reward.dispose();
    clue.dispose();
  }

  Future<void> deleteTreasure(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Treasure?'),
        content: Text(
          'Delete "${item['title']}" permanently?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase
          .from('treasures')
          .delete()
          .eq('id', item['id']);

      if (!mounted) return;

      showMessage('Treasure deleted');
      await refreshList();
    } catch (e) {
      if (mounted) {
        showMessage('Delete error: $e');
      }
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pop(context);
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget buildTreasureList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: treasureList,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Text('Load error: ${snapshot.error}');
        }

        final items = snapshot.data ?? [];

        if (items.isEmpty) {
          return const Text('No treasures found.');
        }

        return Column(
          children: items.map((item) {
            final active = item['is_active'] == true;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(
                  Icons.diamond,
                  color: active ? Colors.amber : Colors.grey,
                ),
                title: Text(
                  item['title']?.toString() ?? 'Treasure',
                ),
                subtitle: Text(
                  active ? 'ACTIVE' : 'INACTIVE',
                  style: TextStyle(
                    color: active ? Colors.green : Colors.grey,
                  ),
                ),
                trailing: Wrap(
                  spacing: 0,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.amber,
                      ),
                      onPressed: () => editTreasure(item),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => deleteTreasure(item),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADMIN DASHBOARD'),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.workspace_premium,
                color: Colors.amber,
                size: 65,
              ),
            ),
            const Center(
              child: Text(
                'Add New Treasure',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),
            buildField('Treasure Title', titleController),
            buildField(
              'Description',
              descriptionController,
              maxLines: 3,
            ),
            buildField('Reward', rewardController),
            buildField(
              'Clue',
              clueController,
              maxLines: 3,
            ),
            buildField(
              'Latitude',
              latitudeController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            buildField(
              'Longitude',
              longitudeController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Treasure Active'),
              value: isActive,
              activeThumbColor: Colors.amber,
              onChanged: (value) {
                setState(() => isActive = value);
              },
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saving ? null : addTreasure,
                icon: const Icon(Icons.add),
                label: Padding(
                  padding: const EdgeInsets.all(14),
                  child: saving
                      ? const CircularProgressIndicator()
                      : const Text('ADD TREASURE'),
                ),
              ),
            ),
            const Divider(height: 45),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Manage Treasures',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: refreshList,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 10),
            buildTreasureList(),
          ],
        ),
      ),
    );
  }
}
