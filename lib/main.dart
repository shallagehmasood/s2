// lib/main.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// --- تنظیمات ثابت ---
const List<String> PAIRS = [
  "EURUSD",
  "XAUUSD",
  "GBPUSD",
  "USDJPY",
  "USDCHF",
  "AUDUSD",
  "AUDJPY",
  "CADJPY",
  "EURJPY",
  "BTCUSD",
  "ETHUSD",
  "ADAUSD",
  "DowJones",
  "NASDAQ",
  "S&P500",
];

const List<String> TIMEFRAMES = [
  "M1",
  "M2",
  "M3",
  "M4",
  "M5",
  "M6",
  "M10",
  "M12",
  "M15",
  "M20",
  "M30",
  "H1",
  "H2",
  "H3",
  "H4",
  "H6",
  "H8",
  "H12",
  "D1",
  "W1",
];

const List<String> MODES = ["A1", "A2", "B", "C", "D", "E", "F", "G"];
const Map<String, String> DISPLAY_MODES = {
  "A1": "هیدن اول",
  "A2": "همه هیدن ها",
  "B": "دایورجنس نبودن نقطه 2 در مکدی دیفالت اول 1",
  "C": "دایورجنس نبودن نقطه 2 در مکدی چهار برابر",
  "D": "زده شدن سقف یا کف جدید نسبت به 52 کندل قبل",
  "E": "عدم تناسب در نقطه 3 بین مکدی دیفالت و مووینگ 60",
  "F": "از 2 تا 3 اصلاح مناسبی داشته باشد",
  "G": "دایورجنس نبودن نقطه 2 در مکدی دیفالت لول 2",
};

const List<String> SESSIONS = ["TOKYO", "LONDON", "NEWYORK", "SYDNEY"];
const Map<String, String> DISPLAY_SESSIONS = {
  "TOKYO": "سشن توکیو (03:00-10:00)",
  "LONDON": "سشن لندن (19:00 - 22:00)",
  "NEWYORK": "سشن نیویورک (15:00 - 00:00)",
  "SYDNEY": "سشن سیدنی (01:00 - 10:00)",
};

// --- API Base URL ---
const String API_BASE = "http://178.63.171.244:5000"; // برای اندروید ایمولاتور

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initUser();
  runApp(const MyApp());
}

String? _userId;

Future<void> initUser() async {
  final prefs = await SharedPreferences.getInstance();
  _userId = prefs.getString('user_id');
  if (_userId == null) {
    // ثبت‌نام کاربر جدید
    final response = await http.post(Uri.parse('$API_BASE/register'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _userId = data['user_id'];
      await prefs.setString('user_id', _userId!);
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'اولین هیدن',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اولین هیدن')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildMenuButton("درباره ما", () {
              _showMessage(
                context,
                "درباره ما",
                "دوستانی که روی سیستم فرکتالی یا پرایس استاد امینو مسلط هستند...",
              );
            }),
            _buildMenuButton("نحوه استفاده از بات", () {
              _showMessage(
                context,
                "راهنما",
                "جهت ران کردن ربات کلیپ‌های کانال را مشاهده کنید.",
              );
            }),
            _buildMenuButton("عضویت در کانال اولین هیدن", () {
              // می‌توانید لینک کانال را باز کنید
            }),
            const SizedBox(height: 10),
            // جفت‌ارزها
            for (var i = 0; i < PAIRS.length; i += 3)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (int j = i; j < i + 3 && j < PAIRS.length; j++)
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PairSettingsScreen(pair: PAIRS[j]),
                        ),
                      ),
                      child: Text(PAIRS[j]),
                    ),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ModeSettingsScreen(),
                    ),
                  ),
                  child: const Text("انتخاب مود"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SessionSettingsScreen(),
                    ),
                  ),
                  child: const Text("انتخاب سشن"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(String title, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[300],
          foregroundColor: Colors.black,
        ),
        child: Text(title),
      ),
    );
  }

  void _showMessage(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("بستن"),
          ),
        ],
      ),
    );
  }
}

// --- صفحه تنظیمات جفت‌ارز ---
class PairSettingsScreen extends StatefulWidget {
  final String pair;
  const PairSettingsScreen({super.key, required this.pair});

  @override
  State<PairSettingsScreen> createState() => _PairSettingsScreenState();
}

class _PairSettingsScreenState extends State<PairSettingsScreen> {
  late Map<String, bool> selectedTimeframes;
  late String signalType;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final timeframes = Map<String, dynamic>.from(data['timeframes'] ?? {});
      final pairTfs =
          (timeframes[widget.pair] as List<dynamic>?)?.cast<String>() ?? [];
      selectedTimeframes = {
        for (var tf in TIMEFRAMES) tf: pairTfs.contains(tf),
      };
      signalType =
          (data['signal_type'] as Map<String, dynamic>?)
              ?.cast<String, String>()?[widget.pair] ??
          "BUYSELL";
    } else {
      selectedTimeframes = {for (var tf in TIMEFRAMES) tf: false};
      signalType = "BUYSELL";
    }
    setState(() {});
  }

  Future<void> _saveSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    Map<String, dynamic> userData = {};
    if (response.statusCode == 200) {
      userData = jsonDecode(response.body);
    }

    // به‌روزرسانی timeframes
    userData['timeframes'] ??= {};
    userData['timeframes'][widget.pair] = selectedTimeframes.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    // به‌روزرسانی signal_type
    userData['signal_type'] ??= {};
    userData['signal_type'][widget.pair] = signalType;

    await http.post(
      Uri.parse('$API_BASE/user/$_userId/settings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'timeframes': userData['timeframes'],
        'modes': userData['modes'] ?? [],
        'sessions': userData['sessions'] ?? [],
        'signal_type': userData['signal_type'],
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("تنظیمات ${widget.pair}")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // تایم‌فریم‌ها
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var tf in TIMEFRAMES)
                  ChoiceChip(
                    label: Text(tf),
                    selected: selectedTimeframes[tf] ?? false,
                    onSelected: (selected) {
                      setState(() {
                        selectedTimeframes[tf] = selected;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // نوع سیگنال
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChoiceChip(
                  label: const Text("BUY"),
                  selected: signalType == "BUY",
                  onSelected: (_) => setState(() => signalType = "BUY"),
                ),
                ChoiceChip(
                  label: const Text("SELL"),
                  selected: signalType == "SELL",
                  onSelected: (_) => setState(() => signalType = "SELL"),
                ),
                ChoiceChip(
                  label: const Text("BUYSELL"),
                  selected: signalType == "BUYSELL",
                  onSelected: (_) => setState(() => signalType = "BUYSELL"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveSettings,
              child: const Text("ذخیره"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- صفحه تنظیمات مود ---
class ModeSettingsScreen extends StatefulWidget {
  const ModeSettingsScreen({super.key});

  @override
  State<ModeSettingsScreen> createState() => _ModeSettingsScreenState();
}

class _ModeSettingsScreenState extends State<ModeSettingsScreen> {
  late List<String> selectedModes;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      selectedModes = List<String>.from(data['modes'] ?? []);
    } else {
      selectedModes = [];
    }
    setState(() {});
  }

  Future<void> _saveSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    Map<String, dynamic> userData = {};
    if (response.statusCode == 200) {
      userData = jsonDecode(response.body);
    }

    // مدیریت A1/A2
    if (selectedModes.contains("A1") && selectedModes.contains("A2")) {
      selectedModes.remove("A2");
    }

    userData['modes'] = selectedModes;

    await http.post(
      Uri.parse('$API_BASE/user/$_userId/settings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'timeframes': userData['timeframes'] ?? {},
        'modes': selectedModes,
        'sessions': userData['sessions'] ?? [],
        'signal_type': userData['signal_type'] ?? {},
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("انتخاب مود")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // A1 و A2
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChoiceChip(
                  label: const Text("هیدن اول"),
                  selected: selectedModes.contains("A1"),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedModes.remove("A2");
                        selectedModes.add("A1");
                      } else {
                        selectedModes.remove("A1");
                      }
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text("همه هیدن ها"),
                  selected: selectedModes.contains("A2"),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedModes.remove("A1");
                        selectedModes.add("A2");
                      } else {
                        selectedModes.remove("A2");
                      }
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            // سایر مودها
            for (var mode in ["B", "C", "D", "E", "F", "G"])
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: ChoiceChip(
                  label: Text(DISPLAY_MODES[mode]!),
                  selected: selectedModes.contains(mode),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedModes.add(mode);
                      } else {
                        selectedModes.remove(mode);
                      }
                    });
                  },
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveSettings,
              child: const Text("ذخیره"),
            ),
          ],
        ),
      ),
    );
  }
}

// --- صفحه تنظیمات سشن ---
class SessionSettingsScreen extends StatefulWidget {
  const SessionSettingsScreen({super.key});

  @override
  State<SessionSettingsScreen> createState() => _SessionSettingsScreenState();
}

class _SessionSettingsScreenState extends State<SessionSettingsScreen> {
  late List<String> selectedSessions;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      selectedSessions = List<String>.from(data['sessions'] ?? []);
    } else {
      selectedSessions = [];
    }
    setState(() {});
  }

  Future<void> _saveSettings() async {
    final response = await http.get(Uri.parse('$API_BASE/user/$_userId'));
    Map<String, dynamic> userData = {};
    if (response.statusCode == 200) {
      userData = jsonDecode(response.body);
    }

    userData['sessions'] = selectedSessions;

    await http.post(
      Uri.parse('$API_BASE/user/$_userId/settings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'timeframes': userData['timeframes'] ?? {},
        'modes': userData['modes'] ?? [],
        'sessions': selectedSessions,
        'signal_type': userData['signal_type'] ?? {},
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("انتخاب سشن")),
      body: Column(
        children: [
          for (var session in SESSIONS)
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: ChoiceChip(
                label: Text(DISPLAY_SESSIONS[session]!),
                selected: selectedSessions.contains(session),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedSessions.add(session);
                    } else {
                      selectedSessions.remove(session);
                    }
                  });
                },
              ),
            ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _saveSettings, child: const Text("ذخیره")),
        ],
      ),
    );
  }
}
