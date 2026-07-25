import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await FirebaseAuth.instance.signInAnonymously();
      print('✅ Anonymous sign-in success');
    } else {
      print('✅ Already signed in: ${user.uid}');
    }
  } catch (e) {
    print('❌ Anonymous sign-in failed: $e');
  }
  runApp(const MyApp());
}

int firebaseIntValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

bool firebaseBoolValue(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value == 'true' || value == '1';
  return false;
}

Map<String, Object?> firebaseMapValue(Object? value) {
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return const {};
}

final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier(ThemeMode.dark);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Ao cá thông minh',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2563EB), // Accent Blue
              brightness: Brightness.light,
            ).copyWith(
              primary: const Color(0xFF2563EB),
              surface: Colors.white,
              error: const Color(0xFFEF4444),
            ),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              foregroundColor: Color(0xFF0F172A),
              systemOverlayStyle: SystemUiOverlayStyle.dark,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              color: Colors.white,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
            ),
            switchTheme: SwitchThemeData(
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return Colors.white;
                return const Color(0xFF94A3B8);
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return const Color(0xFF2563EB);
                return const Color(0xFFE2E8F0);
              }),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                elevation: 0,
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF475569),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00D2FF), // Neon Blue
              brightness: Brightness.dark,
            ).copyWith(
              primary: const Color(0xFF00D2FF),
              surface: const Color(0xFF1B1D30),
              error: const Color(0xFFEF4444),
            ),
            scaffoldBackgroundColor: const Color(0xFF0F111E),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              foregroundColor: Colors.white,
              systemOverlayStyle: SystemUiOverlayStyle.light,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              color: const Color(0xFF1B1D30),
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFF2C2F48), width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
            ),
            switchTheme: SwitchThemeData(
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return Colors.white;
                return const Color(0xFF475569);
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return const Color(0xFF00D2FF);
                return const Color(0xFF2C2F48);
              }),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00D2FF),
                foregroundColor: const Color(0xFF0F111E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                elevation: 0,
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                side: const BorderSide(color: Color(0xFF2C2F48), width: 1.2),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF161827),
              indicatorColor: const Color(0xFF00D2FF).withValues(alpha: 0.15),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(color: Color(0xFF00D2FF), fontWeight: FontWeight.bold, fontSize: 12);
                }
                return const TextStyle(color: Color(0xFF64748B), fontSize: 12);
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: Color(0xFF00D2FF));
                }
                return const IconThemeData(color: Color(0xFF64748B));
              }),
            ),
          ),
          home: const SplashWrapper(),
        );
      },
    );
  }
}

// ===================== SPLASH SCREEN WIDGETS =====================
class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const NewSplashPage();
    }
    return const ControlScreen();
  }
}

class NewSplashPage extends StatefulWidget {
  const NewSplashPage({super.key});

  @override
  State<NewSplashPage> createState() => _NewSplashPageState();
}

class _NewSplashPageState extends State<NewSplashPage> with TickerProviderStateMixin {
  static const Color _bgTop = Color(0xFF02051A);
  static const Color _bgBottom = Color(0xFF04122A);
  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _progressController]),
      builder: (context, child) {
        final pulse = Curves.easeInOut.transform(_pulseController.value);
        final progress = _progressController.value;
        return Scaffold(
          backgroundColor: _bgTop,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: _bgBottom,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _SplashBackground(),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 22,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B0E24),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF171A31), width: 1),
                              ),
                              child: const Icon(
                                Icons.fiber_manual_record,
                                size: 10,
                                color: Color(0xFF3F425C),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(flex: 2),
                        Transform.scale(
                          scale: 1.0 + (pulse * 0.04),
                          child: const _SplashLogo(),
                        ),
                        const SizedBox(height: 26),
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'TRANGHERB ',
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: 'ECOTECH',
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.4,
                                  color: Color(0xFF18D4A5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'SMART SYSTEM',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF5F667D),
                            letterSpacing: 4.2,
                          ),
                        ),
                        const Spacer(flex: 2),
                        _SplashProgress(progress: progress),
                        const SizedBox(height: 128),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SplashBackground extends StatelessWidget {
  const _SplashBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SplashBackgroundPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF02051A), Color(0xFF021025), Color(0xFF041A33)],
      stops: [0.0, 0.58, 1.0],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    final diagonal = Paint()..color = const Color(0xFF040B28).withOpacity(0.88);
    final path = Path()
      ..moveTo(0, size.height * 0.18)
      ..lineTo(size.width * 0.72, size.height * 0.42)
      ..lineTo(size.width, size.height * 0.35)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, diagonal);

    final band = Paint()..color = const Color(0xFF031B2D).withOpacity(0.72);
    final bandPath = Path()
      ..moveTo(0, size.height * 0.66)
      ..lineTo(size.width * 0.50, size.height * 0.54)
      ..lineTo(size.width, size.height * 0.76)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bandPath, band);
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) => false;
}

class _SplashLogo extends StatelessWidget {
  const _SplashLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF0D2A37).withOpacity(0.55),
                  const Color(0xFF0A2030).withOpacity(0.18),
                  Colors.transparent,
                ],
                stops: const [0.42, 0.72, 1.0],
              ),
            ),
          ),
          Container(
            width: 182,
            height: 182,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF0B7F6D), width: 1.1),
              boxShadow: const [
                BoxShadow(color: Color(0x1A00D9A6), blurRadius: 24, spreadRadius: 2),
                BoxShadow(color: Color(0x1400D9A6), blurRadius: 54, spreadRadius: 10),
              ],
            ),
          ),
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF02051A),
              border: Border.all(color: const Color(0xFF00C995), width: 1.0),
              boxShadow: const [
                BoxShadow(color: Color(0x5900C995), blurRadius: 18, spreadRadius: -2),
              ],
            ),
          ),
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF0BD0A0),
              boxShadow: [
                BoxShadow(color: Color(0xAA00FFB4), blurRadius: 16, spreadRadius: -4),
              ],
            ),
            child: const Icon(
              Icons.eco_rounded,
              color: Color(0xFF063B2F),
              size: 34,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashProgress extends StatelessWidget {
  const _SplashProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 3,
              color: const Color(0xFF1A2340),
              child: Stack(
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.12,
                    alignment: Alignment(progress * 2 - 1, 0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF18D4A5),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(color: Color(0x6618D4A5), blurRadius: 8, spreadRadius: 1),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== CẤU HÌNH BƠM =====================
class PumpConfig {
  const PumpConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
}

const List<PumpConfig> pumpConfigs = [
  PumpConfig(
    id: 'river',
    name: 'Bơm cấp nước',
    description: 'Từ sông lên bể cá',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF00D2FF), // Neon Blue
  ),
  PumpConfig(
    id: 'filter',
    name: 'Bơm tuần hoàn',
    description: 'Bể cá → bể lọc',
    icon: Icons.filter_alt_rounded,
    color: Color(0xFFD946EF), // Neon Pink/Purple
  ),
  PumpConfig(
    id: 'mist',
    name: 'Bơm phun sương',
    description: 'Tưới rau tự động',
    icon: Icons.waves_rounded,
    color: Color(0xFF10B981), // Neon Green
  ),
];

const List<String> deviceIds = ['device_1'];

// ===================== MÀN HÌNH CHÍNH =====================
class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  StreamSubscription<DatabaseEvent>? _systemSubscription;
  Map<String, Object?> _data = const {};
  final String _selectedDevice = deviceIds.first;
  final Set<String> _busyPaths = {};
  bool _isFeeding = false;
  int _moisturePercent = 0;
  bool _waterLevel = false;
  late final AnimationController _pulseController;
  int _currentTab = 0; // 0: Control Dashboard, 1: Automation Settings



  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _ensureDefaults();
    _systemSubscription = _db.onValue.listen((event) {
      if (!mounted) return;
      setState(() {
        _data = firebaseMapValue(event.snapshot.value);
        _isFeeding = firebaseBoolValue(_valueAt('feeder/state/running'));
        _moisturePercent = firebaseIntValue(
          _valueAt('sensors/moisturePercent'),
        );
        _waterLevel = firebaseBoolValue(_valueAt('sensors/waterLevel'));
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _systemSubscription?.cancel();
    super.dispose();
  }

  Future<void> _ensureDefaults() async {
    try {
      for (final deviceId in deviceIds) {
        final snapshot = await _db.child(deviceId).get();
        if (snapshot.exists) continue;
        await _db.child(deviceId).update(_defaultDeviceData());
      }
    } catch (e) {
      print('Lỗi khởi tạo dữ liệu mặc định: $e');
    }
  }

  Map<String, Object?> _defaultDeviceData() {
    final updates = <String, Object?>{};
    updates['pumps/river/autoMode'] = true;
    updates['pumps/river/desired'] = false;
    updates['pumps/river/state'] = false;
    updates['pumps/filter/timerEnabled'] = true;
    updates['pumps/filter/desired'] = false;
    updates['pumps/filter/onMinutes'] = 30;
    updates['pumps/filter/offMinutes'] = 30;
    updates['pumps/filter/state'] = false;
    updates['pumps/mist/autoMode'] = true;
    updates['pumps/mist/threshold'] = 50;
    updates['pumps/mist/desired'] = false;
    updates['pumps/mist/state'] = false;
    updates['feeder/config/runMs'] = 5000;
    updates['feeder/schedules/morning/enabled'] = true;
    updates['feeder/schedules/morning/hour'] = 8;
    updates['feeder/schedules/morning/minute'] = 0;
    updates['feeder/schedules/afternoon/enabled'] = true;
    updates['feeder/schedules/afternoon/hour'] = 16;
    updates['feeder/schedules/afternoon/minute'] = 0;
    updates['device/online'] = false;
    updates['sensors/moisturePercent'] = 0;
    updates['sensors/waterLevel'] = false;
    return updates;
  }

  Object? _valueAt(String path) {
    Object? current = _data[_selectedDevice];
    for (final segment in path.split('/')) {
      if (current is! Map) return null;
      current = current[segment];
    }
    return current;
  }

  bool _boolAt(String path) => firebaseBoolValue(_valueAt(path));
  int _intAt(String path, int fallback) {
    final value = firebaseIntValue(_valueAt(path));
    return value == 0 ? fallback : value;
  }

  bool _isDeviceOnline() {
    if (!_boolAt('device/online')) return false;
    final lastSeen = firebaseIntValue(_valueAt('device/lastSeen'));
    if (lastSeen == 0) return true;
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return nowSeconds - lastSeen <= 35;
  }

  String _path(String subPath) => '$_selectedDevice/$subPath';

  bool _isBusy(String path) => _busyPaths.contains(path);

  void _showOverlayPopup({required String message, required bool isSuccess}) {
    if (!mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final iconColor = isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final iconBg = iconColor.withValues(alpha: 0.15);

    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          right: 0,
          child: Material(
            color: Colors.black.withValues(alpha: 0.4),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1.0),
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: child,
                  );
                },
                child: Container(
                  width: 240,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: borderColor, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: iconBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSuccess ? Icons.check_rounded : Icons.close_rounded,
                          color: iconColor,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(overlayEntry);

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }

  Future<void> _runCommand(
    String path,
    Future<void> Function(DatabaseReference ref) action, {
    String? successMessage,
  }) async {
    if (!mounted) return;
    setState(() => _busyPaths.add(path));
    try {
      await action(_db.child(_path(path)));
      if (!mounted) return;
      if (successMessage != null) {
        _showOverlayPopup(message: successMessage, isSuccess: true);
      }
    } catch (error) {
      if (!mounted) return;
      _showOverlayPopup(message: 'Không gửi được lệnh. Kiểm tra kết nối.', isSuccess: false);
    } finally {
      if (mounted) setState(() => _busyPaths.remove(path));
    }
  }

  Future<void> _setPumpDesired(String id, bool value) async {
    await _runCommand(
      'pumps/$id/desired',
      (ref) => ref.set(value),
      successMessage: value ? 'Đã gửi lệnh bật máy' : 'Đã gửi lệnh tắt máy',
    );
  }

  Future<void> _setPumpAutoMode(String id, bool value) async {
    await _runCommand('pumps/$id/autoMode', (ref) => ref.set(value));
  }

  Future<void> _setTimerEnabled(String id, bool value) async {
    await _runCommand('pumps/$id', (ref) async {
      await ref.update({'timerEnabled': value, if (!value) 'desired': false});
    });
  }

  Future<void> _setTimerMinutes(
    String id, {
    required String key,
    required int value,
  }) async {
    await _runCommand('pumps/$id/$key', (ref) => ref.set(value.clamp(1, 360)));
  }

  Future<void> _setThreshold(int value) async {
    await _runCommand(
      'pumps/mist/threshold',
      (ref) => ref.set(value.clamp(10, 90)),
    );
  }

  Future<void> _feedNow() async {
    final commandId = DateTime.now().millisecondsSinceEpoch;
    await _runCommand(
      'feeder/command',
      (ref) => ref.update({
        'feedNowId': commandId,
        'requestedAt': ServerValue.timestamp,
      }),
      successMessage: 'Đã gửi lệnh cho cá ăn',
    );
  }

  Future<void> _setScheduleEnabled(String id, bool value) async {
    await _runCommand('feeder/schedules/$id/enabled', (ref) => ref.set(value));
  }

  Future<void> _pickScheduleTime(String id) async {
    final current = TimeOfDay(
      hour: _intAt('feeder/schedules/$id/hour', id == 'morning' ? 8 : 16),
      minute: _intAt('feeder/schedules/$id/minute', 0),
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    await _runCommand(
      'feeder/schedules/$id',
      (ref) => ref.update({'hour': picked.hour, 'minute': picked.minute}),
    );
  }

  Future<void> _setRunMs(int value) async {
    await _runCommand(
      'feeder/config/runMs',
      (ref) => ref.set(value.clamp(1000, 30000)),
    );
  }

  // ===================== COMMON WIDGETS =====================

  Widget _buildSectionTitle({required IconData icon, required String title, required String subtitle}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final primaryColor = isDark ? const Color(0xFF00D2FF) : const Color(0xFF2563EB);

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusDashboard() {
    final isOnline = _isDeviceOnline();
    final statusColor = isOnline ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D30) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.sensors_rounded, color: Color(0xFF64748B), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Trạng thái hệ thống',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              // Pulse Glow Online/Offline indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withValues(alpha: 0.8),
                                blurRadius: isOnline ? 6 + 10 * _pulseController.value : 6,
                                spreadRadius: isOnline ? 2 + 3 * _pulseController.value : 2,
                              )
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOnline ? 'ONLINE' : 'OFFLINE',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildWaterLevelSensor(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMoistureSensor(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterLevelSensor() {
    final hasWater = _waterLevel;
    final themeColor = hasWater ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161827) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: themeColor.withValues(alpha: 0.2),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ],
            ),
            child: Icon(
              hasWater ? Icons.opacity_rounded : Icons.warning_amber_rounded,
              color: themeColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mực nước ao',
                  style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 1),
                Text(
                  hasWater ? 'Đầy Đủ' : 'Thấp',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: themeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoistureSensor() {
    final value = _moisturePercent;
    final isLow = value < 40;
    final themeColor = isLow ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161827) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: themeColor.withValues(alpha: 0.25),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: (value.clamp(0, 100) / 100.0),
                    strokeWidth: 3.5,
                    backgroundColor: isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0),
                    color: themeColor,
                  ),
                ),
                Text(
                  '$value%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: themeColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Độ ẩm đất',
                  style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 1),
                Text(
                  isLow ? 'Đất Khô' : 'Đủ Ẩm',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: themeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickControlTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool actualState,
    required bool desiredState,
    required bool isBusy,
    required Color themeColor,
    required ValueChanged<bool> onChanged,
    String? secondaryIndicator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final cardBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);
    final iconBgInactive = isDark ? const Color(0xFF161827) : const Color(0xFFF1F5F9);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        gradient: actualState ? LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeColor.withValues(alpha: isDark ? 0.12 : 0.08),
            cardBg,
          ],
        ) : null,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: actualState ? themeColor : borderCol,
          width: 2.0, // Thick 2.0 outline
        ),
        boxShadow: actualState ? [
          BoxShadow(
            color: themeColor.withValues(alpha: isDark ? 0.25 : 0.15),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ] : null,
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: actualState ? themeColor.withValues(alpha: 0.15) : iconBgInactive,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: actualState ? themeColor : const Color(0xFF64748B),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          // Info Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    if (secondaryIndicator != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: themeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: themeColor.withValues(alpha: 0.3), width: 0.8),
                        ),
                        child: Text(
                          secondaryIndicator,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: themeColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          // Switch Control
          Switch(
            value: desiredState,
            onChanged: isBusy ? null : onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: themeColor,
          ),
        ],
      ),
    );
  }

  Widget _buildFeederQuickCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final cardBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);
    final iconBgInactive = isDark ? const Color(0xFF161827) : const Color(0xFFF1F5F9);
    final themeColor = const Color(0xFFF59E0B);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        gradient: _isFeeding ? LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            themeColor.withValues(alpha: isDark ? 0.12 : 0.08),
            cardBg,
          ],
        ) : null,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isFeeding ? themeColor : borderCol,
          width: 2.0, // Thick 2.0 outline
        ),
        boxShadow: _isFeeding ? [
          BoxShadow(
            color: themeColor.withValues(alpha: isDark ? 0.25 : 0.15),
            blurRadius: 10,
            spreadRadius: 1,
          )
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _isFeeding ? themeColor.withValues(alpha: 0.15) : iconBgInactive,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.restaurant_rounded,
                  color: _isFeeding ? themeColor : const Color(0xFF64748B),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cho ăn ngay lập tức',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textColor),
                    ),
                    Text(
                      _isFeeding ? 'Máy đang quay xả thức ăn...' : 'Nhấn nút để kích hoạt khay quay',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: FilledButton(
              onPressed: _isFeeding || _isBusy('feeder/command') ? null : _feedNow,
              style: FilledButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: isDark ? const Color(0xFF0F111E) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isFeeding) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: isDark ? const Color(0xFF0F111E) : Colors.white, strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    const Text('MÁY ĐANG QUAY...'),
                  ] else ...[
                    const Icon(Icons.restaurant_menu_rounded, size: 18),
                    const SizedBox(width: 8),
                    const Text('CHO CÁ ĂN NGAY'),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlTab() {
    final riverActual = _boolAt('pumps/river/state');
    final riverDesired = _boolAt('pumps/river/desired');
    final riverAuto = _boolAt('pumps/river/autoMode');
    final riverBusy = _isBusy('pumps/river/desired') || _isBusy('pumps/river/autoMode');

    final filterActual = _boolAt('pumps/filter/state');
    final filterDesired = _boolAt('pumps/filter/desired');
    final filterTimer = _boolAt('pumps/filter/timerEnabled');
    final filterBusy = _isBusy('pumps/filter') || _isBusy('pumps/filter/desired');

    final mistActual = _boolAt('pumps/mist/state');
    final mistDesired = _boolAt('pumps/mist/desired');
    final mistAuto = _boolAt('pumps/mist/autoMode');
    final mistBusy = _isBusy('pumps/mist/desired') || _isBusy('pumps/mist/autoMode');

    return ListView(
      key: const ValueKey('control_tab'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _buildStatusDashboard(),
        const SizedBox(height: 20),
        _buildSectionTitle(
          icon: Icons.power_rounded,
          title: 'Bảng điều khiển nhanh',
          subtitle: 'Gõ bật/tắt thủ công (Ghi đè chế độ tự động)',
        ),
        const SizedBox(height: 10),
        // River Pump Quick Control
        _buildQuickControlTile(
          icon: pumpConfigs[0].icon,
          title: pumpConfigs[0].name,
          subtitle: riverActual ? 'Máy đang cấp nước lên ao' : 'Bơm cấp nước đang tắt',
          actualState: riverActual,
          desiredState: riverAuto ? riverActual : riverDesired,
          isBusy: riverBusy,
          themeColor: pumpConfigs[0].color,
          secondaryIndicator: riverAuto ? 'TỰ ĐỘNG' : null,
          onChanged: (value) {
            if (riverAuto) {
              _setPumpAutoMode('river', false);
            }
            _setPumpDesired('river', value);
          },
        ),
        const SizedBox(height: 12),
        // Filter Pump Quick Control
        _buildQuickControlTile(
          icon: pumpConfigs[1].icon,
          title: pumpConfigs[1].name,
          subtitle: filterActual ? 'Đang lọc nước tuần hoàn' : 'Bơm tuần hoàn đang tắt',
          actualState: filterActual,
          desiredState: filterTimer ? filterActual : filterDesired,
          isBusy: filterBusy,
          themeColor: pumpConfigs[1].color,
          secondaryIndicator: filterTimer ? 'CHU KỲ' : null,
          onChanged: (value) {
            if (filterTimer) {
              _setTimerEnabled('filter', false);
            }
            _setPumpDesired('filter', value);
          },
        ),
        const SizedBox(height: 12),
        // Mist Pump Quick Control
        _buildQuickControlTile(
          icon: pumpConfigs[2].icon,
          title: pumpConfigs[2].name,
          subtitle: mistActual ? 'Đang phun sương tưới cây' : 'Bơm phun sương đang tắt',
          actualState: mistActual,
          desiredState: mistAuto ? mistActual : mistDesired,
          isBusy: mistBusy,
          themeColor: pumpConfigs[2].color,
          secondaryIndicator: mistAuto ? 'TỰ ĐỘNG' : null,
          onChanged: (value) {
            if (mistAuto) {
              _setPumpAutoMode('mist', false);
            }
            _setPumpDesired('mist', value);
          },
        ),
        const SizedBox(height: 20),
        _buildSectionTitle(
          icon: Icons.fastfood_rounded,
          title: 'Cho cá ăn khẩn cấp',
          subtitle: 'Kích hoạt xả thức ăn trực tiếp',
        ),
        const SizedBox(height: 10),
        _buildFeederQuickCard(),
      ],
    );
  }

  // ===================== TAB 2: AUTOMATION & SETTINGS =====================

  Widget _buildAutomationHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color themeColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: themeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: themeColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModeSwitch({
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required Color activeColor,
    required ValueChanged<bool>? onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final containerBg = isDark ? const Color(0xFF161827) : const Color(0xFFF8FAFC);
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: value ? activeColor.withValues(alpha: 0.5) : borderCol,
          width: 1.2,
        ),
        boxShadow: value ? [
          BoxShadow(
            color: activeColor.withValues(alpha: isDark ? 0.15 : 0.08),
            blurRadius: 8,
            spreadRadius: 1,
          )
        ] : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: value ? activeColor : const Color(0xFF64748B),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: activeColor,
          ),
        ],
      ),
    );
  }

  Widget _buildNumberStepper({
    required String label,
    required int value,
    required String suffix,
    required bool isBusy,
    required ValueChanged<int> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final containerBg = isDark ? const Color(0xFF161827) : const Color(0xFFF8FAFC);
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$value $suffix',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildRoundStepperButton(
                icon: Icons.remove_rounded,
                onPressed: isBusy ? null : () => onChanged(value - 1),
              ),
              const SizedBox(width: 8),
              _buildRoundStepperButton(
                icon: Icons.add_rounded,
                onPressed: isBusy ? null : () => onChanged(value + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoundStepperButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFCBD5E1);
    final iconColor = isDark ? Colors.white : const Color(0xFF475569);

    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        style: IconButton.styleFrom(
          backgroundColor: buttonBg,
          foregroundColor: iconColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: borderCol, width: 1.2),
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildScheduleTile({
    required String label,
    required bool enabled,
    required TimeOfDay time,
    required ValueChanged<bool> onEnabledChanged,
    required VoidCallback onTimeTap,
    required BuildContext context,
  }) {
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(time);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final containerBg = isDark ? const Color(0xFF161827) : const Color(0xFFF8FAFC);
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);
    final activeColor = isDark ? const Color(0xFF00D2FF) : const Color(0xFF2563EB);
    final editButtonBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final editButtonBorder = isDark ? const Color(0xFF2C2F48) : const Color(0xFFCBD5E1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderCol, width: 1.2),
      ),
      child: Row(
        children: [
          Switch(
            value: enabled,
            onChanged: onEnabledChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: activeColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedTime,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: activeColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onTimeTap,
            icon: const Icon(Icons.access_time_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: editButtonBg,
              foregroundColor: activeColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: editButtonBorder, width: 1.2),
              padding: const EdgeInsets.all(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeederConfigCard() {
    final runMs = _intAt('feeder/config/runMs', 5000);
    final morningEnabled = _boolAt('feeder/schedules/morning/enabled');
    final afternoonEnabled = _boolAt('feeder/schedules/afternoon/enabled');
    final morningTime = TimeOfDay(
      hour: _intAt('feeder/schedules/morning/hour', 8),
      minute: _intAt('feeder/schedules/morning/minute', 0),
    );
    final afternoonTime = TimeOfDay(
      hour: _intAt('feeder/schedules/afternoon/hour', 16),
      minute: _intAt('feeder/schedules/afternoon/minute', 0),
    );
    final isBusy = _isBusy('feeder/command') ||
        _isBusy('feeder/config/runMs') ||
        _isBusy('feeder/schedules/morning/enabled') ||
        _isBusy('feeder/schedules/morning') ||
        _isBusy('feeder/schedules/afternoon/enabled') ||
        _isBusy('feeder/schedules/afternoon');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final cardBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderCol, width: 2.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.schedule_rounded, color: Color(0xFFF59E0B), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tự động cho cá ăn',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const Text(
                      'Đặt giờ xả thức ăn tự động mỗi ngày',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildNumberStepper(
            label: 'Thời gian quay xả',
            value: (runMs / 1000).round(),
            suffix: 'giây',
            isBusy: isBusy,
            onChanged: (value) => _setRunMs(value * 1000),
          ),
          const SizedBox(height: 12),
          _buildScheduleTile(
            label: 'Cài đặt giờ ăn sáng',
            enabled: morningEnabled,
            time: morningTime,
            onEnabledChanged: isBusy ? (_) {} : (v) => _setScheduleEnabled('morning', v),
            onTimeTap: isBusy ? () {} : () => _pickScheduleTime('morning'),
            context: context,
          ),
          const SizedBox(height: 10),
          _buildScheduleTile(
            label: 'Cài đặt giờ ăn chiều',
            enabled: afternoonEnabled,
            time: afternoonTime,
            onEnabledChanged: isBusy ? (_) {} : (v) => _setScheduleEnabled('afternoon', v),
            onTimeTap: isBusy ? () {} : () => _pickScheduleTime('afternoon'),
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildAutomationTab() {
    final riverAuto = _boolAt('pumps/river/autoMode');
    final riverBusy = _isBusy('pumps/river/autoMode');

    final filterTimer = _boolAt('pumps/filter/timerEnabled');
    final filterOnMinutes = _intAt('pumps/filter/onMinutes', 30);
    final filterOffMinutes = _intAt('pumps/filter/offMinutes', 30);
    final filterBusy = _isBusy('pumps/filter') ||
        _isBusy('pumps/filter/onMinutes') ||
        _isBusy('pumps/filter/offMinutes');

    final mistAuto = _boolAt('pumps/mist/autoMode');
    final mistThreshold = _intAt('pumps/mist/threshold', 50);
    final mistBusy = _isBusy('pumps/mist/autoMode') || _isBusy('pumps/mist/threshold');

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final borderCol = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);

    return ListView(
      key: const ValueKey('automation_tab'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // River Pump Automation Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderCol, width: 2.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAutomationHeader(
                icon: pumpConfigs[0].icon,
                title: 'Tự động cấp nước ao',
                subtitle: 'Cấp nước từ sông lên ao cá tự động',
                themeColor: pumpConfigs[0].color,
              ),
              const SizedBox(height: 14),
              _buildModeSwitch(
                title: 'Chạy tự động theo phao',
                subtitle: riverAuto ? 'Tự động bơm khi phao báo thiếu nước' : 'Đang ở chế độ điều khiển thủ công',
                value: riverAuto,
                icon: Icons.loop_rounded,
                activeColor: pumpConfigs[0].color,
                onChanged: riverBusy ? null : (v) => _setPumpAutoMode('river', v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Filter Pump Automation Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderCol, width: 2.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAutomationHeader(
                icon: pumpConfigs[1].icon,
                title: 'Hẹn giờ chu kỳ lọc nước',
                subtitle: 'Bật/tắt bơm lọc tự động tuần hoàn',
                themeColor: pumpConfigs[1].color,
              ),
              const SizedBox(height: 14),
              _buildModeSwitch(
                title: 'Kích hoạt hẹn giờ chu kỳ',
                subtitle: filterTimer ? 'Hệ thống tự động bật/tắt luân phiên' : 'Chỉ điều khiển bật/tắt thủ công',
                value: filterTimer,
                icon: Icons.timer_outlined,
                activeColor: pumpConfigs[1].color,
                onChanged: filterBusy ? null : (v) => _setTimerEnabled('filter', v),
              ),
              if (filterTimer) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildNumberStepper(
                        label: 'Thời gian chạy',
                        value: filterOnMinutes,
                        suffix: 'phút',
                        isBusy: filterBusy,
                        onChanged: (v) => _setTimerMinutes('filter', key: 'onMinutes', value: v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildNumberStepper(
                        label: 'Thời gian nghỉ',
                        value: filterOffMinutes,
                        suffix: 'phút',
                        isBusy: filterBusy,
                        onChanged: (v) => _setTimerMinutes('filter', key: 'offMinutes', value: v),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Mist Pump Automation Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderCol, width: 2.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAutomationHeader(
                icon: pumpConfigs[2].icon,
                title: 'Tự động phun sương tưới rau',
                subtitle: 'Kích hoạt tưới dựa trên độ ẩm đất',
                themeColor: pumpConfigs[2].color,
              ),
              const SizedBox(height: 14),
              _buildModeSwitch(
                title: 'Tự động theo cảm biến độ ẩm',
                subtitle: mistAuto ? 'Phun sương khi đất khô hơn ngưỡng cài' : 'Chỉ điều khiển bật/tắt thủ công',
                value: mistAuto,
                icon: Icons.settings_input_antenna_rounded,
                activeColor: pumpConfigs[2].color,
                onChanged: mistBusy ? null : (v) => _setPumpAutoMode('mist', v),
              ),
              if (mistAuto) ...[
                const SizedBox(height: 14),
                _buildNumberStepper(
                  label: 'Ngưỡng bật máy bơm',
                  value: mistThreshold,
                  suffix: '% độ ẩm',
                  isBusy: mistBusy,
                  onChanged: _setThreshold,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Feeder Automation Card
        _buildFeederConfigCard(),
      ],
    );
  }

  Widget _buildBottomNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentTab == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final activeColor = isDark ? const Color(0xFF00D2FF) : const Color(0xFF0F5A47); // Premium dark teal/green
    final inactiveColor = isDark ? const Color(0xFF64748B) : const Color(0xFF475569);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _currentTab = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== CORE BUILD METHOD =====================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final appBarIconColor = isDark ? Colors.white : const Color(0xFF475569);
    final appBarBtnBg = isDark ? const Color(0xFF1B1D30) : Colors.white;
    final appBarBtnBorder = isDark ? const Color(0xFF2C2F48) : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            gradient: isDark
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B1D30), Color(0xFF0F111E)],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFA7F3D0), Color(0xFF6EE7B7)], // Mint / Teal brand gradient
                  ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'TrangHerb Ecotech',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textColor,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              _currentTab == 0 ? 'Bảng điều khiển nhanh' : 'Cấu hình tự động hóa',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          // Theme Toggle Button
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: appBarBtnBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: appBarBtnBorder, width: 1.2),
            ),
            child: IconButton(
              tooltip: 'Đổi giao diện Sáng/Tối',
              onPressed: () {
                themeModeNotifier.value = themeModeNotifier.value == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark;
              },
              icon: Icon(
                themeModeNotifier.value == ThemeMode.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: appBarIconColor,
              ),
            ),
          ),
          // Refresh Button
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: appBarBtnBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: appBarBtnBorder, width: 1.2),
            ),
            child: IconButton(
              tooltip: 'Tải lại dữ liệu',
              onPressed: () => _db.get(),
              icon: Icon(Icons.refresh_rounded, color: appBarIconColor),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F111E), Color(0xFF17192C)],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
                ),
        ),
        child: RefreshIndicator(
          onRefresh: () => _db.get(),
          color: isDark ? const Color(0xFF00D2FF) : const Color(0xFF2563EB),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _currentTab == 0 ? _buildControlTab() : _buildAutomationTab(),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161827) : const Color(0xFFA7F3D0),
          gradient: isDark
              ? null
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFA7F3D0), Color(0xFF6EE7B7)],
                ),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          border: Border.all(
            color: isDark ? const Color(0xFF2C2F48) : const Color(0xFF6EE7B7),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                _buildBottomNavItem(
                  index: 0,
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard_rounded,
                  label: 'Điều khiển',
                ),
                _buildBottomNavItem(
                  index: 1,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  label: 'Cài đặt',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
