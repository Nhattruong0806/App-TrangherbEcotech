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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 60-30-10 Color Scheme:
    // - 60% Dominant: Slate 50 (Scaffold background: #F8FAFC, Card: #FFFFFF)
    // - 30% Secondary: Slate 900 (#0F172A) for main text/headers, Slate 500 (#64748B) for labels
    // - 10% Accent: Accent Blue (#2563EB) for highlights, active elements, and key actions
    return MaterialApp(
      title: 'Ao cá thông minh',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB), // Accent Blue
          brightness: Brightness.light,
        ).copyWith(
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
          error: const Color(0xFFEF4444),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Slate 50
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
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0), width: 1), // Slate 200 thin border
          ),
          clipBehavior: Clip.antiAlias,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return const Color(0xFF94A3B8); // Slate 400
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const Color(0xFF2563EB);
            return const Color(0xFFE2E8F0); // Slate 200
          }),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            elevation: 0,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF475569),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
      ),
      home: const ControlScreen(),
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
    color: Color(0xFF2563EB), // Accent Blue
  ),
  PumpConfig(
    id: 'filter',
    name: 'Bơm tuần hoàn',
    description: 'Bể cá → bể lọc',
    icon: Icons.filter_alt_rounded,
    color: Color(0xFF8B5CF6), // Purple
  ),
  PumpConfig(
    id: 'mist',
    name: 'Bơm phun sương',
    description: 'Tưới rau tự động',
    icon: Icons.waves_rounded,
    color: Color(0xFF10B981), // Emerald Green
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text(successMessage)),
              ],
            ),
            backgroundColor: const Color(0xFF10B981), // Modern Emerald Green
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 10),
              const Expanded(child: Text('Không gửi được lệnh. Kiểm tra kết nối.')),
            ],
          ),
          backgroundColor: const Color(0xFFEF4444), // Modern Red
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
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
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF2563EB), size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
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
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                  const Text(
                    'Trạng thái hệ thống',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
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
                                color: statusColor.withValues(alpha: 0.6),
                                blurRadius: isOnline ? 4 + 6 * _pulseController.value : 4,
                                spreadRadius: isOnline ? 1 + 2 * _pulseController.value : 1,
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  value: (value.clamp(0, 100) / 100.0),
                  strokeWidth: 3.5,
                  backgroundColor: const Color(0xFFE2E8F0),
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

  // ===================== TAB 1: QUICK CONTROL DASHBOARD =====================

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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: actualState ? themeColor.withValues(alpha: 0.04) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: actualState ? themeColor.withValues(alpha: 0.6) : const Color(0xFFE2E8F0),
          width: actualState ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: actualState ? themeColor.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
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
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (secondaryIndicator != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFBFDBFE), width: 0.8),
                        ),
                        child: Text(
                          secondaryIndicator,
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1D4ED8),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isFeeding ? const Color(0xFFECFDF5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFeeding ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
          width: _isFeeding ? 1.5 : 1,
        ),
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
                  color: const Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.restaurant_rounded, color: Color(0xFF2563EB), size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cho ăn ngay lập tức',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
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
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isFeeding) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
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
          subtitle: 'Kích hoạt quay khay xả thức ăn trực tiếp',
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
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: value ? activeColor.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value ? activeColor.withValues(alpha: 0.2) : const Color(0xFFE2E8F0),
          width: 1,
        ),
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
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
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
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        style: IconButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF475569),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          side: const BorderSide(color: Color(0xFFCBD5E1)),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Switch(
            value: enabled,
            onChanged: onEnabledChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF2563EB),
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onTimeTap,
            icon: const Icon(Icons.access_time_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFEFF6FF),
              foregroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.schedule_rounded, color: Color(0xFFD97706), size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tự động cho cá ăn',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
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

    return ListView(
      key: const ValueKey('automation_tab'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // River Pump Automation Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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

  // ===================== CORE BUILD METHOD =====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TrangHerb Ecotech',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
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
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              tooltip: 'Tải lại dữ liệu',
              onPressed: () => _db.get(),
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF475569)),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _db.get(),
        color: const Color(0xFF2563EB),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _currentTab == 0 ? _buildControlTab() : _buildAutomationTab(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) {
          setState(() => _currentTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Điều khiển',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
