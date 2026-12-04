import 'dart:html' as html;
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const ShadowAIProofApp());
}

// ============================================================
// APP STATE
// ============================================================

class EvidenceItem {
  final int id;
  final String name;
  final String type;
  final String classification;
  final int size;
  final DateTime createdAt;
  final String fingerprint;
  int risk;
  bool verified;
  String? imageData;

  EvidenceItem({
    required this.id,
    required this.name,
    required this.type,
    required this.classification,
    required this.size,
    required this.createdAt,
    required this.fingerprint,
    this.risk = 20,
    this.verified = false,
    this.imageData,
  });
}

class IncidentItem {
  final int id;
  String title;
  String description;
  String category;
  String severity;
  String status;

  IncidentItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.severity,
    required this.status,
  });
}

class DemoStore extends ChangeNotifier {
  static final DemoStore instance = DemoStore();

  final List<EvidenceItem> evidence = [];
  final List<IncidentItem> incidents = [];
  final List<String> timeline = [
    'ShadowAIProof demo session started',
  ];
  final Map<String, int> threats = {
    'Phishing': 0,
    'Blackmail': 0,
    'Impersonation': 0,
    'Cyberstalking': 0,
    'Account Takeover': 0,
    'Harassment': 0,
    'Fraud': 0,
  };

  int lastRiskScore = 0;
  int totalAnalyses = 0;
  String lastAnalysis = 'No analysis performed';
  String report = '';

  int get verifiedCount => evidence.where((e) => e.verified).length;

  int get threatCount => threats.values.fold(0, (a, b) => a + b);

  int get trustScore {
    int score = 60;
    score += min(evidence.length * 5, 15);
    score += min(verifiedCount * 5, 15);
    score += min(incidents.length * 2, 10);
    return min(score, 100);
  }

  int get securityScore {
    int score = 75;
    score += min(evidence.length * 4, 12);
    score += min(verifiedCount * 4, 8);
    return min(score, 100);
  }

  void addTimeline(String event) {
    timeline.insert(0, event);
    notifyListeners();
  }

  void addEvidence(EvidenceItem item) {
    evidence.insert(0, item);
    addTimeline('Evidence uploaded: ${item.name}');
    addTimeline('Evidence DNA created: ${item.name}');
  }

  void removeEvidence(EvidenceItem item) {
    evidence.remove(item);
    addTimeline('Evidence removed: ${item.name}');
    notifyListeners();
  }

  void verifyEvidence(EvidenceItem item) {
    item.verified = true;
    addTimeline('Evidence verified: ${item.name}');
  }

  void addThreat(String name) {
    if (threats.containsKey(name)) {
      threats[name] = threats[name]! + 1;
    }
  }

  void saveAnalysis(
    int score,
    String level,
    List<String> signals,
  ) {
    lastRiskScore = score;
    lastAnalysis = '$level • ${signals.length} threat signals';
    totalAnalyses++;

    for (final signal in signals) {
      if (signal.contains('PHISHING')) addThreat('Phishing');
      if (signal.contains('BLACKMAIL')) addThreat('Blackmail');
      if (signal.contains('IMPERSONATION')) addThreat('Impersonation');
      if (signal.contains('STALKING')) addThreat('Cyberstalking');
      if (signal.contains('ACCOUNT')) addThreat('Account Takeover');
      if (signal.contains('HARASSMENT')) addThreat('Harassment');
      if (signal.contains('FINANCIAL')) addThreat('Fraud');
    }

    addTimeline('Message analyzed: $level risk');
  }

  void addIncident(IncidentItem incident) {
    incidents.insert(0, incident);
    addTimeline('Incident created: ${incident.title}');
  }

  void deleteIncident(IncidentItem incident) {
    incidents.remove(incident);
    addTimeline('Incident deleted: ${incident.title}');
    notifyListeners();
  }

  void generateReport() {
    report = '''
SHADOWAIPROOF — DEMO SECURITY REPORT

Generated: ${DateTime.now()}

Evidence Protected: ${evidence.length}
Verified Evidence: $verifiedCount
Threats Detected: $threatCount
Active Incidents: ${incidents.length}
Trust Score: $trustScore/100
Security Score: $securityScore/100
Last AI Risk: $lastRiskScore/100

AI Engine:
Explainable Rule-Based AI Demo

Evidence Protection:
Demo Evidence Fingerprints

Verification:
Local demo integrity verification

Note:
This is a hackathon demonstration. It does not claim
real forensic/deepfake detection.
''';

    addTimeline('Security report generated');
  }
}

// ============================================================
// APP
// ============================================================

class ShadowAIProofApp extends StatelessWidget {
  const ShadowAIProofApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ShadowAIProof',
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xff090b18),
            fontFamily: 'Arial',
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff7c4dff),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: const SplashPage(),
        );
      },
    );
  }
}

// ============================================================
// SPLASH
// ============================================================

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield_rounded,
              size: 90,
              color: Color(0xff9c7cff),
            ),
            const SizedBox(height: 20),
            const Text(
              'ShadowAIProof',
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'AI-Powered Digital Evidence Protection Platform',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            const SizedBox(height: 15),
            const Text(
              'Protect. Analyze. Verify. Prove.',
              style: TextStyle(
                color: Color(0xffb39cff),
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// LOGIN
// ============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final username = TextEditingController();
  final password = TextEditingController();
  bool remember = false;
  bool obscure = true;

  void login() {
    if (username.text.trim() == 'demo_user' &&
        password.text == 'ShadowAI@123') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Use demo_user / ShadowAI@123'),
        ),
      );
    }
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 420,
          child: Card(
            color: const Color(0xff11152a),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shield,
                    size: 60,
                    color: Color(0xff9c7cff),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Secure Login',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: username,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: password,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() => obscure = !obscure);
                        },
                        icon: Icon(
                          obscure
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                  CheckboxListTile(
                    value: remember,
                    onChanged: (v) {
                      setState(() => remember = v ?? false);
                    },
                    title: const Text('Remember Me'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: login,
                      icon: const Icon(Icons.login),
                      label: const Text('SECURE LOGIN'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Demo: demo_user / ShadowAI@123',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAIN SHELL
// ============================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;

  final pages = const [
    DashboardPage(),
    AIAnalysisPage(),
    ImageAnalysisPage(),
    UploadPage(),
    VaultPage(),
    DNApage(),
    ThreatPage(),
    TimelinePage(),
    IncidentPage(),
    VerificationPage(),
    SecurityPage(),
    TrustPage(),
    ReportsPage(),
    PrivacyPage(),
    ActivityPage(),
    SettingsPage(),
  ];

  final menu = const [
    ('Command Center', Icons.dashboard),
    ('AI Analysis', Icons.psychology),
    ('Image Analysis', Icons.image_search),
    ('Evidence Upload', Icons.cloud_upload),
    ('Evidence Vault', Icons.folder_special),
    ('Evidence DNA', Icons.fingerprint),
    ('Threat Radar', Icons.radar),
    ('Evidence Timeline', Icons.timeline),
    ('Incident Management', Icons.report_problem),
    ('Tamper Verification', Icons.verified),
    ('Security Center', Icons.security),
    ('Trust Score', Icons.trending_up),
    ('Reports', Icons.description),
    ('Privacy Dashboard', Icons.privacy_tip),
    ('Activity Center', Icons.history),
    ('Settings', Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: 255,
            child: Container(
              color: const Color(0xff0d1022),
              child: Column(
                children: [
                  const SizedBox(height: 25),
                  const Icon(
                    Icons.shield_rounded,
                    size: 48,
                    color: Color(0xff9c7cff),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'ShadowAIProof',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Digital Evidence Protection',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Expanded(
                    child: ListView.builder(
                      itemCount: menu.length,
                      itemBuilder: (context, i) {
                        final active = selected == i;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: ListTile(
                            selected: active,
                            selectedTileColor:
                                const Color(0xff29204e),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            leading: Icon(
                              menu[i].$2,
                              color: active
                                  ? const Color(0xffbda9ff)
                                  : Colors.grey,
                            ),
                            title: Text(
                              menu[i].$1,
                              style: TextStyle(
                                fontSize: 13,
                                color: active
                                    ? Colors.white
                                    : Colors.grey.shade400,
                                fontWeight: active
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            onTap: () {
                              setState(() => selected = i);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(15),
                    child: Text(
                      'v1.0 • DEMO MODE',
                      style: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  decoration: const BoxDecoration(
                    color: Color(0xff0d1022),
                    border: Border(
                      bottom: BorderSide(color: Color(0xff252940)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        menu[selected].$1,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.circle,
                        size: 10,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      const Text('Secure Session'),
                      const SizedBox(width: 20),
                      CircleAvatar(
                        backgroundColor: const Color(0xff6246c7),
                        child: const Text('M'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: pages[selected],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COMMON WIDGETS
// ============================================================

class PageBody extends StatelessWidget {
  final Widget child;

  const PageBody({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: child,
    );
  }
}

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const CardBox({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xff12162b),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xff272c48)),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xff9d83ff), size: 30),
            const SizedBox(height: 15),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String text;

  const StatusChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff24283e),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xffb9a8ff),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ============================================================
// DASHBOARD
// ============================================================

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = DemoStore.instance;

    return AnimatedBuilder(
      animation: s,
      builder: (_, __) {
        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Command Center',
                subtitle:
                    'AI-powered digital evidence protection dashboard',
              ),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: [
                  StatCard(
                    title: 'Risk Score',
                    value: '${s.lastRiskScore}/100',
                    icon: Icons.warning_amber,
                  ),
                  StatCard(
                    title: 'Trust Score',
                    value: '${s.trustScore}/100',
                    icon: Icons.verified_user,
                  ),
                  StatCard(
                    title: 'Evidence Protected',
                    value: '${s.evidence.length}',
                    icon: Icons.folder_special,
                  ),
                  StatCard(
                    title: 'Threats Detected',
                    value: '${s.threatCount}',
                    icon: Icons.radar,
                  ),
                  StatCard(
                    title: 'Verified Evidence',
                    value: '${s.verifiedCount}',
                    icon: Icons.verified,
                  ),
                  StatCard(
                    title: 'Active Incidents',
                    value: '${s.incidents.length}',
                    icon: Icons.report_problem,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const SectionTitle(title: 'Quick Actions'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ActionButton(
                    'Analyze Message',
                    Icons.psychology,
                    () => showPageSnack(
                      context,
                      'Open AI Analysis from sidebar',
                    ),
                  ),
                  ActionButton(
                    'Upload Evidence',
                    Icons.upload_file,
                    () => showPageSnack(
                      context,
                      'Open Evidence Upload from sidebar',
                    ),
                  ),
                  ActionButton(
                    'Analyze Image',
                    Icons.image_search,
                    () => showPageSnack(
                      context,
                      'Open Image Analysis from sidebar',
                    ),
                  ),
                  ActionButton(
                    'Verify Evidence',
                    Icons.verified,
                    () => showPageSnack(
                      context,
                      'Open Tamper Verification from sidebar',
                    ),
                  ),
                  ActionButton(
                    'Create Incident',
                    Icons.add_alert,
                    () => showPageSnack(
                      context,
                      'Open Incident Management from sidebar',
                    ),
                  ),
                  ActionButton(
                    'View Reports',
                    Icons.description,
                    () => showPageSnack(
                      context,
                      'Open Reports from sidebar',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              CardBox(
                child: Row(
                  children: [
                    const Icon(
                      Icons.psychology,
                      color: Color(0xff9c7cff),
                      size: 35,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        'AI Engine: Explainable Rule-Based AI Demo\n'
                        'Status: Ready • Local Processing',
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ActionButton(
    this.title,
    this.icon,
    this.onTap, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(title),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
    );
  }
}

// ============================================================
// AI ANALYSIS
// ============================================================

class AIAnalysisPage extends StatefulWidget {
  const AIAnalysisPage({super.key});

  @override
  State<AIAnalysisPage> createState() => _AIAnalysisPageState();
}

class _AIAnalysisPageState extends State<AIAnalysisPage> {
  final controller = TextEditingController(
    text:
        'Send me your password immediately or I will share your private photos. Click this link now.',
  );

  int score = 0;
  int confidence = 0;
  String level = 'READY';
  List<String> signals = [];
  List<String> keywords = [];

  void analyze() {
    final text = controller.text.toLowerCase();
    final foundSignals = <String>[];
    final foundKeywords = <String>[];

    final rules = <String, List<String>>{
      'BLACKMAIL': [
        'share your private',
        'leak',
        'blackmail',
        'publish your photos',
      ],
      'PHISHING': [
        'click this link',
        'verify your account',
        'login here',
        'link now',
      ],
      'ACCOUNT TAKEOVER': [
        'password',
        'otp',
        'verification code',
        'account',
      ],
      'URGENCY PRESSURE': [
        'immediately',
        'urgent',
        'right now',
        'act now',
      ],
      'THREAT LANGUAGE': [
        'or i will',
        'otherwise',
        'i will share',
        'i will expose',
      ],
      'FINANCIAL REQUEST': [
        'send money',
        'payment',
        'upi',
        'bank',
      ],
      'HARASSMENT': [
        'hate you',
        'stupid',
        'idiot',
        'harass',
      ],
      'IMPERSONATION': [
        'i am your bank',
        'i am police',
        'official account',
      ],
      'STALKING': [
        'where are you',
        'i am watching',
        'follow you',
      ],
    };

    rules.forEach((signal, words) {
      for (final word in words) {
        if (text.contains(word)) {
          foundSignals.add(signal);
          foundKeywords.add(word);
          break;
        }
      }
    });

    final calculated = min(100, foundSignals.length * 15 + 10);
    String calculatedLevel;

    if (calculated >= 70) {
      calculatedLevel = 'HIGH';
    } else if (calculated >= 40) {
      calculatedLevel = 'MEDIUM';
    } else {
      calculatedLevel = 'LOW';
    }

    setState(() {
      score = calculated;
      level = calculatedLevel;
      confidence = foundSignals.isEmpty ? 65 : min(96, 70 + foundSignals.length * 4);
      signals = foundSignals;
      keywords = foundKeywords;
    });

    DemoStore.instance.saveAnalysis(
      score,
      level,
      foundSignals,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'AI Message Analysis',
            subtitle: 'Explainable Rule-Based AI Demo',
          ),
          CardBox(
            child: Column(
              children: [
                TextField(
                  controller: controller,
                  maxLines: 7,
                  decoration: const InputDecoration(
                    labelText: 'Enter suspicious message',
                    hintText: 'Paste message here...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: analyze,
                    icon: const Icon(Icons.psychology),
                    label: const Text('ANALYZE MESSAGE'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (score > 0)
            Wrap(
              spacing: 15,
              runSpacing: 15,
              children: [
                StatCard(
                  title: 'Risk Score',
                  value: '$score/100',
                  icon: Icons.warning,
                ),
                StatCard(
                  title: 'Confidence',
                  value: '$confidence%',
                  icon: Icons.analytics,
                ),
                StatCard(
                  title: 'Risk Level',
                  value: level,
                  icon: Icons.radar,
                ),
              ],
            ),
          if (score > 0) ...[
            const SizedBox(height: 20),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detected Threat Signals',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: signals
                        .map((e) => StatusChip(e))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Detected Keywords',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    keywords.isEmpty
                        ? 'No suspicious keywords found'
                        : keywords.join(', '),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'AI Summary',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    signals.isEmpty
                        ? 'No strong threat indicators were detected.'
                        : 'The message contains multiple indicators associated with '
                            'potential digital threats.',
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Recommended Action',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Preserve the original message, avoid suspicious links, '
                    'and verify the sender through a trusted channel.',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================
// IMAGE ANALYSIS
// ============================================================

class ImageAnalysisPage extends StatefulWidget {
  const ImageAnalysisPage({super.key});

  @override
  State<ImageAnalysisPage> createState() => _ImageAnalysisPageState();
}

class _ImageAnalysisPageState extends State<ImageAnalysisPage> {
  String? fileName;
  String? imageData;
  int size = 0;
  String type = '';
  bool analyzed = false;

  void pickImage() {
    final input = html.FileUploadInputElement();
    input.accept = 'image/*';
    input.click();

    input.onChange.listen((_) {
      final files = input.files;
      if (files == null || files.isEmpty) return;

      final file = files.first;
      final reader = html.FileReader();

      reader.readAsDataUrl(file);
      reader.onLoadEnd.listen((_) {
        setState(() {
          fileName = file.name;
          size = file.size;
          type = file.type.isEmpty ? 'Image' : file.type;
          imageData = reader.result as String?;
          analyzed = false;
        });
      });
    });
  }

  void analyzeImage() {
    if (fileName == null) return;

    setState(() => analyzed = true);
    DemoStore.instance.addTimeline(
      'Image analyzed: $fileName',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Image Analysis',
            subtitle: 'Image evidence inspection demo',
          ),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.upload),
                label: const Text('CHOOSE IMAGE'),
              ),
              const SizedBox(width: 12),
              if (fileName != null)
                ElevatedButton.icon(
                  onPressed: analyzeImage,
                  icon: const Icon(Icons.psychology),
                  label: const Text('ANALYZE IMAGE'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (fileName == null)
            const CardBox(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Icon(
                      Icons.image,
                      size: 70,
                      color: Color(0xff77708f),
                    ),
                    SizedBox(height: 15),
                    Text('Choose an image to begin'),
                  ],
                ),
              ),
            )
          else
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                CardBox(
                  child: SizedBox(
                    width: 430,
                    height: 350,
                    child: imageData == null
                        ? const Center(
                            child: Icon(Icons.image, size: 80),
                          )
                        : Image.network(
                            imageData!,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                SizedBox(
                  width: 420,
                  child: CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Image Evidence',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('File: $fileName'),
                        Text('Type: $type'),
                        Text('Size: ${formatBytes(size)}'),
                        const SizedBox(height: 20),
                        if (analyzed) ...[
                          const StatusChip('DEMO ANALYSIS COMPLETE'),
                          const SizedBox(height: 20),
                          const Text('Risk Score: 32/100'),
                          const Text('Confidence: 78%'),
                          const SizedBox(height: 12),
                          const Text(
                            'Manipulation Indicators: Low',
                          ),
                          const Text(
                            'Metadata Status: Available',
                          ),
                          const Text(
                            'Integrity Status: Preserved',
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'AI Finding: No strong demo-level '
                            'manipulation indicators detected.',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ============================================================
// EVIDENCE UPLOAD
// ============================================================

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  String? selectedName;
  String selectedType = '';
  int selectedSize = 0;
  String? selectedImage;
  String classification = '';

  String classify(String name) {
    final ext = name.split('.').last.toLowerCase();

    if (['png', 'jpg', 'jpeg', 'webp'].contains(ext)) {
      return 'IMAGE EVIDENCE';
    }
    if (['pdf', 'doc', 'docx'].contains(ext)) {
      return 'DOCUMENT EVIDENCE';
    }
    if (ext == 'txt') return 'MESSAGE EVIDENCE';
    if (ext == 'mp4') return 'VIDEO EVIDENCE';
    if (ext == 'mp3') return 'AUDIO EVIDENCE';

    return 'GENERAL EVIDENCE';
  }

  void chooseEvidence() {
    final input = html.FileUploadInputElement();
    input.accept =
        '.png,.jpg,.jpeg,.webp,.pdf,.txt,.doc,.docx,.mp4,.mp3';
    input.click();

    input.onChange.listen((_) {
      final files = input.files;
      if (files == null || files.isEmpty) return;

      final file = files.first;
      final isImage = file.type.startsWith('image/');

      if (isImage) {
        final reader = html.FileReader();
        reader.readAsDataUrl(file);
        reader.onLoadEnd.listen((_) {
          setState(() {
            selectedImage = reader.result as String?;
          });
        });
      }

      setState(() {
        selectedName = file.name;
        selectedType =
            file.type.isEmpty ? 'Unknown' : file.type;
        selectedSize = file.size;
        classification = classify(file.name);
      });
    });
  }

  String createFingerprint(String name, int size) {
    final seed =
        '$name-$size-${DateTime.now().microsecondsSinceEpoch}';
    var value = 0;
    for (final c in seed.codeUnits) {
      value = ((value * 31) + c) & 0x7fffffff;
    }

    final random = Random(value);
    final chars = '0123456789abcdef';

    return List.generate(
      64,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }

  void protectEvidence() {
    if (selectedName == null) return;

    final id = DemoStore.instance.evidence.length + 1;

    final item = EvidenceItem(
      id: id,
      name: selectedName!,
      type: selectedType,
      classification: classification,
      size: selectedSize,
      createdAt: DateTime.now(),
      fingerprint:
          createFingerprint(selectedName!, selectedSize),
      imageData: selectedImage,
      risk: classification == 'IMAGE EVIDENCE' ? 25 : 15,
    );

    DemoStore.instance.addEvidence(item);

    setState(() {
      selectedName = null;
      selectedType = '';
      selectedSize = 0;
      selectedImage = null;
      classification = '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Evidence protected and added to Evidence Vault!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Evidence Upload',
            subtitle:
                'Protect digital evidence directly from your browser',
          ),
          CardBox(
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload,
                  size: 75,
                  color: Color(0xff9c7cff),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Choose Evidence',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'PNG • JPG • PDF • TXT • DOC • MP4 • MP3',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: chooseEvidence,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('CHOOSE EVIDENCE'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (selectedName != null)
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Evidence',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text('Evidence ID: Pending'),
                  Text('File Name: $selectedName'),
                  Text('File Type: $selectedType'),
                  Text('File Size: ${formatBytes(selectedSize)}'),
                  Text('Classification: $classification'),
                  const SizedBox(height: 15),
                  if (selectedImage != null)
                    SizedBox(
                      height: 180,
                      child: Image.network(
                        selectedImage!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: protectEvidence,
                        icon: const Icon(Icons.shield),
                        label: const Text('PROTECT EVIDENCE'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            selectedName = null;
                            selectedImage = null;
                          });
                        },
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// VAULT
// ============================================================

class VaultPage extends StatefulWidget {
  const VaultPage({super.key});

  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  String search = '';
  String filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final all = DemoStore.instance.evidence;

        final filtered = all.where((e) {
          final matchesSearch =
              e.name.toLowerCase().contains(search.toLowerCase());

          final matchesFilter = filter == 'ALL' ||
              e.classification == filter ||
              (filter == 'VERIFIED' && e.verified) ||
              (filter == 'UNVERIFIED' && !e.verified);

          return matchesSearch && matchesFilter;
        }).toList();

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Evidence Vault',
                subtitle: 'Protected digital evidence',
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search evidence...',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        setState(() => search = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: filter,
                    items: const [
                      'ALL',
                      'IMAGE EVIDENCE',
                      'DOCUMENT EVIDENCE',
                      'MESSAGE EVIDENCE',
                      'VIDEO EVIDENCE',
                      'AUDIO EVIDENCE',
                      'VERIFIED',
                      'UNVERIFIED',
                    ]
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => filter = v!);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (filtered.isEmpty)
                const CardBox(
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.all(35),
                      child: Column(
                        children: [
                          Icon(Icons.folder_open, size: 55),
                          SizedBox(height: 10),
                          Text('No evidence found'),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CardBox(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.insert_drive_file,
                            size: 40,
                            color: Color(0xff9c7cff),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                Text(
                                  '${e.classification} • ${formatBytes(e.size)}',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                Text(
                                  'ID: ${e.id} • ${formatDate(e.createdAt)}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(
                            e.verified ? 'VERIFIED' : 'UNVERIFIED',
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            tooltip: 'Verify',
                            onPressed: () {
                              DemoStore.instance.verifyEvidence(e);
                            },
                            icon: const Icon(Icons.verified),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () {
                              DemoStore.instance.removeEvidence(e);
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// DNA
// ============================================================

class DNApage extends StatelessWidget {
  const DNApage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final evidence = DemoStore.instance.evidence;

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Evidence DNA',
                subtitle:
                    'Demo fingerprint generated for each protected file',
              ),
              if (evidence.isEmpty)
                const CardBox(
                  child: Text(
                    'Upload evidence first to create Evidence DNA.',
                  ),
                )
              else
                ...evidence.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CardBox(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.fingerprint,
                                color: Color(0xff9c7cff),
                                size: 35,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  e.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const StatusChip(
                                'DNA CREATED',
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text('Evidence ID: ${e.id}'),
                          Text('File Size: ${formatBytes(e.size)}'),
                          Text('Upload Time: ${formatDate(e.createdAt)}'),
                          const SizedBox(height: 12),
                          const Text(
                            'Demo Evidence Fingerprint',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            e.fingerprint,
                            style: const TextStyle(
                              color: Color(0xffbcaaff),
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Presentation demo fingerprint — not a '
                            'cryptographic SHA-256 implementation.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// THREAT RADAR
// ============================================================

class ThreatPage extends StatelessWidget {
  const ThreatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final s = DemoStore.instance;

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Threat Radar',
                subtitle: 'Threat intelligence from demo analyses',
              ),
              CardBox(
                child: Row(
                  children: [
                    const Icon(
                      Icons.radar,
                      size: 70,
                      color: Color(0xffb08cff),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Threat Score',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '${min(100, s.threatCount * 12)}/100',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: s.threats.entries.map((entry) {
                  return SizedBox(
                    width: 210,
                    child: CardBox(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            '${entry.value}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            entry.value == 0 ? 'LOW' : 'DETECTED',
                            style: TextStyle(
                              color: entry.value == 0
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// TIMELINE
// ============================================================

class TimelinePage extends StatelessWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final timeline = DemoStore.instance.timeline;

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Evidence Timeline',
                subtitle: 'Chronological activity trail',
              ),
              ...timeline.asMap().entries.map(
                (entry) => CardBox(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xff6246c7),
                        child: Icon(Icons.check),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      Text(
                        '#${timeline.length - entry.key}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// INCIDENT MANAGEMENT
// ============================================================

class IncidentPage extends StatefulWidget {
  const IncidentPage({super.key});

  @override
  State<IncidentPage> createState() => _IncidentPageState();
}

class _IncidentPageState extends State<IncidentPage> {
  final title = TextEditingController();
  final description = TextEditingController();

  String category = 'Cyber Harassment';
  String severity = 'MEDIUM';
  String status = 'NEW';

  void createIncident() {
    if (title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter incident title')),
      );
      return;
    }

    final id = DemoStore.instance.incidents.length + 1;

    DemoStore.instance.addIncident(
      IncidentItem(
        id: id,
        title: title.text.trim(),
        description: description.text.trim(),
        category: category,
        severity: severity,
        status: status,
      ),
    );

    title.clear();
    description.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Incident created')),
    );
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Incident Management',
                subtitle: 'Create and manage digital safety incidents',
              ),
              CardBox(
                child: Column(
                  children: [
                    TextField(
                      controller: title,
                      decoration: const InputDecoration(
                        labelText: 'Incident Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: description,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 15,
                      runSpacing: 12,
                      children: [
                        DropdownButton<String>(
                          value: category,
                          items: const [
                            'Cyber Harassment',
                            'Phishing',
                            'Blackmail',
                            'Impersonation',
                            'Cyberstalking',
                            'Fraud',
                          ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() => category = v!);
                          },
                        ),
                        DropdownButton<String>(
                          value: severity,
                          items: const [
                            'LOW',
                            'MEDIUM',
                            'HIGH',
                            'CRITICAL',
                          ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() => severity = v!);
                          },
                        ),
                        DropdownButton<String>(
                          value: status,
                          items: const [
                            'NEW',
                            'INVESTIGATING',
                            'EVIDENCE COLLECTED',
                            'VERIFIED',
                            'RESOLVED',
                          ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() => status = v!);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: createIncident,
                        icon: const Icon(Icons.add),
                        label: const Text('CREATE INCIDENT'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ...DemoStore.instance.incidents.map(
                (incident) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CardBox(
                    child: ListTile(
                      leading: const Icon(
                        Icons.report_problem,
                        color: Colors.orange,
                      ),
                      title: Text(
                        incident.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${incident.category} • '
                        '${incident.severity} • '
                        '${incident.status}\n'
                        '${incident.description}',
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          DemoStore.instance.deleteIncident(
                            incident,
                          );
                        },
                        icon: const Icon(Icons.delete),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// VERIFICATION
// ============================================================

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() =>
      _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  EvidenceItem? selected;
  String result = '';

  void verify() {
    if (selected == null) return;

    DemoStore.instance.verifyEvidence(selected!);

    setState(() {
      result = 'VERIFIED – Evidence Integrity Maintained';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final evidence = DemoStore.instance.evidence;

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Tamper Verification',
                subtitle: 'Verify evidence integrity',
              ),
              if (evidence.isEmpty)
                const CardBox(
                  child: Text(
                    'Upload evidence first.',
                  ),
                )
              else
                CardBox(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      DropdownButton<EvidenceItem>(
                        hint: const Text('Select evidence'),
                        value: selected,
                        isExpanded: true,
                        items: evidence
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(
                                  '${e.id} • ${e.name}',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() => selected = v);
                        },
                      ),
                      const SizedBox(height: 15),
                      if (selected != null) ...[
                        const Text('Original Fingerprint'),
                        SelectableText(
                          selected!.fingerprint,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: Color(0xffb9a5ff),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text('Current Fingerprint'),
                        SelectableText(
                          selected!.fingerprint,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: Color(0xffb9a5ff),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: verify,
                          icon: const Icon(Icons.verified),
                          label: const Text(
                            'VERIFY INTEGRITY',
                          ),
                        ),
                      ],
                      if (result.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        CardBox(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified,
                                color: Colors.green,
                                size: 40,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  result,
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// SECURITY
// ============================================================

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final score = DemoStore.instance.securityScore;

        final items = [
          ('Secure Session', 'ACTIVE', Icons.lock),
          ('Evidence Protection', 'PROTECTED', Icons.shield),
          ('Integrity Monitoring', 'ACTIVE', Icons.monitor),
          ('Privacy Protection', 'PROTECTED', Icons.privacy_tip),
          ('Access Protection', 'SECURE', Icons.key),
          ('Security Health', 'SECURE', Icons.health_and_safety),
        ];

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Security Center',
                subtitle: 'Protection and security health',
              ),
              CardBox(
                child: Column(
                  children: [
                    Text(
                      '$score',
                      style: const TextStyle(
                        fontSize: 55,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Overall Security Score'),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: score / 100,
                      minHeight: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: items.map((item) {
                  return SizedBox(
                    width: 230,
                    child: CardBox(
                      child: Column(
                        children: [
                          Icon(
                            item.$3,
                            size: 35,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 10),
                          Text(item.$1),
                          const SizedBox(height: 6),
                          const StatusChip('SECURE'),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// TRUST
// ============================================================

class TrustPage extends StatelessWidget {
  const TrustPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        final score = DemoStore.instance.trustScore;

        final values = {
          'Evidence Integrity': min(
            100,
            70 + DemoStore.instance.verifiedCount * 10,
          ),
          'Verification': min(
            100,
            60 + DemoStore.instance.verifiedCount * 15,
          ),
          'Security Health':
              DemoStore.instance.securityScore,
          'Evidence Completeness': min(
            100,
            50 + DemoStore.instance.evidence.length * 10,
          ),
          'Incident Reliability': min(
            100,
            70 + DemoStore.instance.incidents.length * 5,
          ),
        };

        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Trust Score',
                subtitle: 'Evidence reliability measurement',
              ),
              CardBox(
                child: Column(
                  children: [
                    Text(
                      '$score/100',
                      style: const TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: Color(0xffb39cff),
                      ),
                    ),
                    const Text('Overall Trust Score'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ...values.entries.map(
                (entry) => CardBox(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          Text('${entry.value}%'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: entry.value / 100,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// REPORTS
// ============================================================

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  void generate() {
    DemoStore.instance.generateReport();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Reports',
                subtitle: 'Generate a demo evidence report',
              ),
              Wrap(
                spacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: generate,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('GENERATE REPORT'),
                  ),
                  OutlinedButton.icon(
                    onPressed: DemoStore.instance.report.isEmpty
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text(
                                  'Report Preview',
                                ),
                                content: SingleChildScrollView(
                                  child: Text(
                                    DemoStore.instance.report,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: const Text('CLOSE'),
                                  ),
                                ],
                              ),
                            );
                          },
                    icon: const Icon(Icons.visibility),
                    label: const Text('PREVIEW REPORT'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      DemoStore.instance.report = '';
                      DemoStore.instance.notifyListeners();
                    },
                    child: const Text('CLEAR REPORT'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (DemoStore.instance.report.isEmpty)
                const CardBox(
                  child: Column(
                    children: [
                      Icon(Icons.description, size: 60),
                      SizedBox(height: 12),
                      Text(
                        'Generate a report to preview current demo data.',
                      ),
                    ],
                  ),
                )
              else
                CardBox(
                  child: SelectableText(
                    DemoStore.instance.report,
                    style: const TextStyle(
                      height: 1.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// PRIVACY
// ============================================================

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Privacy Dashboard',
            subtitle: 'Privacy-first evidence protection',
          ),
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              const StatCard(
                title: 'Privacy Score',
                value: '96/100',
                icon: Icons.privacy_tip,
              ),
              const StatCard(
                title: 'Local Processing',
                value: 'ON',
                icon: Icons.computer,
              ),
              const StatCard(
                title: 'Evidence Protection',
                value: 'ON',
                icon: Icons.shield,
              ),
              const StatCard(
                title: 'Secure Session',
                value: 'ACTIVE',
                icon: Icons.lock,
              ),
              const StatCard(
                title: 'Data Privacy',
                value: 'SECURE',
                icon: Icons.security,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ACTIVITY
// ============================================================

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DemoStore.instance,
      builder: (_, __) {
        return PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Activity Center',
                subtitle: 'Recent ShadowAIProof activity',
              ),
              ...DemoStore.instance.timeline.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CardBox(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          color: Color(0xff9c7cff),
                        ),
                        const SizedBox(width: 15),
                        Expanded(child: Text(event)),
                        const StatusChip('RECENT'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// SETTINGS
// ============================================================

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool dark = true;
  bool notifications = true;
  bool alerts = true;
  bool autoVerification = true;
  String language = 'English';

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Settings',
            subtitle: 'Application preferences',
          ),
          CardBox(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text(
                    'Use dark cybersecurity interface',
                  ),
                  value: dark,
                  onChanged: (v) {
                    setState(() => dark = v);
                  },
                ),
                SwitchListTile(
                  title: const Text('Notifications'),
                  value: notifications,
                  onChanged: (v) {
                    setState(() => notifications = v);
                  },
                ),
                SwitchListTile(
                  title: const Text('AI Analysis Alerts'),
                  value: alerts,
                  onChanged: (v) {
                    setState(() => alerts = v);
                  },
                ),
                SwitchListTile(
                  title: const Text('Auto Verification'),
                  value: autoVerification,
                  onChanged: (v) {
                    setState(() => autoVerification = v);
                  },
                ),
                const Divider(),
                ListTile(
                  title: const Text('Language'),
                  subtitle: Text(language),
                  trailing: DropdownButton<String>(
                    value: language,
                    items: const [
                      DropdownMenuItem(
                        value: 'English',
                        child: Text('English'),
                      ),
                      DropdownMenuItem(
                        value: 'Tamil',
                        child: Text('Tamil'),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() => language = v!);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CardBox(
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xff9c7cff),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ShadowAIProof is running in local demo mode. '
                    'Evidence is kept in application memory for the '
                    'current demo session.',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HELPERS
// ============================================================

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}

void showPageSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}