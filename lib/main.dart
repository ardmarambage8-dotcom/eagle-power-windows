import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

const String kFirebaseBaseUrl =
    'https://eagle-power-maduruoya-default-rtdb.asia-southeast1.firebasedatabase.app';

void main() {
  runApp(const EaglePowerMasterApp());
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}

class EaglePowerMasterApp extends StatelessWidget {
  const EaglePowerMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eagle Power - Master Operations Dashboard',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F4F8),
        fontFamily: 'Segoe UI',
      ),
      home: const MasterDashboardScreen(),
    );
  }
}

// ==========================================
// CUSTOM EP (EAGLE POWER) LOGO WIDGET
// ==========================================
class EpLogoWidget extends StatelessWidget {
  final double size;
  final String? badge;

  const EpLogoWidget({super.key, this.size = 48, this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomPaint(
            size: Size(size * 0.72, badge != null ? size * 0.50 : size * 0.65),
            painter: _EpLogoPainter(),
          ),
          if (badge != null)
            Text(
              badge!,
              style: TextStyle(
                fontSize: size * 0.22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0D47A1),
                height: 1.0,
              ),
            ),
        ],
      ),
    );
  }
}

class _EpLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final redPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final wavePath = Path();
    wavePath.moveTo(w * 0.44, h * 0.35);
    wavePath.lineTo(w * 0.50, h * 0.35);
    wavePath.lineTo(w * 0.56, h * 0.20);
    wavePath.lineTo(w * 0.62, h * 0.40);
    wavePath.lineTo(w * 0.68, h * 0.08);
    wavePath.lineTo(w * 0.74, h * 0.42);
    wavePath.lineTo(w * 0.80, h * 0.15);
    wavePath.lineTo(w * 0.88, h * 0.35);
    canvas.drawPath(wavePath, redPaint);

    final bluePaint = Paint()
      ..color = const Color(0xFF29B6F6)
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final eRect = Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.44, h * 0.68);
    canvas.drawArc(eRect, 1.74, 2.8, false, bluePaint);
    canvas.drawLine(
      Offset(w * 0.16, h * 0.52),
      Offset(w * 0.46, h * 0.52),
      bluePaint,
    );

    final greenPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final pRect = Rect.fromLTWH(w * 0.48, h * 0.36, w * 0.30, h * 0.36);
    canvas.drawArc(pRect, 0, 3.14159 * 2, false, greenPaint);
    canvas.drawLine(
      Offset(w * 0.48, h * 0.54),
      Offset(w * 0.48, h * 0.92),
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// ANIMATED SIDEBAR NAVIGATION CARD (NO ICONS, BOLD TEXT)
// ==========================================
class SidebarNavCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const SidebarNavCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<SidebarNavCard> createState() => _SidebarNavCardState();
}

class _SidebarNavCardState extends State<SidebarNavCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected || _isHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          transform: _isHovered && !widget.isSelected
              ? (Matrix4.identity()..translate(4.0, -2.0)..scale(1.02))
              : (widget.isSelected
                  ? (Matrix4.identity()..scale(1.02))
                  : Matrix4.identity()),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isSelected
                  ? [widget.accentColor, widget.accentColor.withOpacity(0.82)]
                  : _isHovered
                      ? [const Color(0xFF173A5E), const Color(0xFF1E4976)]
                      : [const Color(0xFF102E4D), const Color(0xFF0D2844)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isSelected
                  ? Colors.white
                  : (_isHovered ? widget.accentColor : Colors.white12),
              width: widget.isSelected ? 1.8 : 1.2,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: widget.accentColor.withOpacity(widget.isSelected ? 0.45 : 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            children: [
              // Left vertical accent indicator bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 4,
                height: active ? 28 : 18,
                decoration: BoxDecoration(
                  color: widget.isSelected ? Colors.white : widget.accentColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.isSelected ? Colors.white.withOpacity(0.9) : Colors.white54,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: active ? 1.0 : 0.3,
                duration: const Duration(milliseconds: 200),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ANIMATED HOVER OVERVIEW PLANT CARD
// ==========================================
class AnimatedHoverPlantCard extends StatefulWidget {
  final String title;
  final Color color;
  final String gen;
  final String power;
  final String subText;
  final VoidCallback onTap;

  const AnimatedHoverPlantCard({
    super.key,
    required this.title,
    required this.color,
    required this.gen,
    required this.power,
    required this.subText,
    required this.onTap,
  });

  @override
  State<AnimatedHoverPlantCard> createState() => _AnimatedHoverPlantCardState();
}

class _AnimatedHoverPlantCardState extends State<AnimatedHoverPlantCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: _isHovered
              ? (Matrix4.identity()..translate(0.0, -6.0)..scale(1.02))
              : Matrix4.identity(),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isHovered
                  ? [widget.color.withOpacity(0.92), widget.color]
                  : [widget.color, widget.color.withOpacity(0.88)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered ? Colors.white : Colors.white.withOpacity(0.15),
              width: _isHovered ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_isHovered ? 0.55 : 0.28),
                blurRadius: _isHovered ? 18 : 8,
                spreadRadius: _isHovered ? 2 : 0,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _isHovered ? 0.125 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.open_in_new,
                      color: _isHovered ? Colors.white : Colors.white70,
                      size: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('9:00 Total Gen', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.gen,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 34, color: Colors.white24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Power', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.power,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.subText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// DATA MODELS
// ==========================================
class Record900 {
  final String plant;
  final String date;
  final String powerKw;
  final String meterReading;
  final String totalGen;
  final String cebPf;
  final String genStop;
  final String powerDropKw;
  final String powerDropTime;
  final String extraInfo;
  final int timestamp;

  Record900({
    required this.plant,
    required this.date,
    required this.powerKw,
    required this.meterReading,
    required this.totalGen,
    required this.cebPf,
    required this.genStop,
    required this.powerDropKw,
    required this.powerDropTime,
    this.extraInfo = '-',
    required this.timestamp,
  });
}

class Record930 {
  final String plant;
  final String date;
  final String controlRoom; // Control Room (Drop 09/10) or T1 (Sluice Maduruoya)
  final String ceb;         // CEB (Drop 09/10) or T2 (Sluice Maduruoya)
  final String reading1060; // 10.6.0 (Drop 10) or NDEP VA (Sluice Maduruoya)
  final String timeVal;     // Time (Drop 10) or CEB MWh (Sluice Maduruoya)
  final int timestamp;

  Record930({
    required this.plant,
    required this.date,
    required this.controlRoom,
    required this.ceb,
    this.reading1060 = '-',
    this.timeVal = '-',
    required this.timestamp,
  });
}

class ShiftLogItem {
  final String id;
  final String plant;
  final String dbPath;
  final String operatorName;
  final String type;
  final String note;
  final String time;
  final int timestamp;

  ShiftLogItem({
    required this.id,
    required this.plant,
    required this.dbPath,
    required this.operatorName,
    required this.type,
    required this.note,
    required this.time,
    required this.timestamp,
  });
}

// ==========================================
// MAIN MASTER DASHBOARD SCREEN
// ==========================================
class MasterDashboardScreen extends StatefulWidget {
  const MasterDashboardScreen({super.key});

  @override
  State<MasterDashboardScreen> createState() => _MasterDashboardScreenState();
}

class _MasterDashboardScreenState extends State<MasterDashboardScreen> {
  int _selectedTab = 0; // 0: Overview, 1: Sluice Maduruoya, 2: Drop 09, 3: Drop 10
  bool _isConnected = false;
  bool _isLoading = true;
  String _lastSyncTime = '--:--:--';
  String _dateFilter = '';
  Timer? _autoRefreshTimer;

  final ScrollController _tableHorizontalController = ScrollController();
  final ScrollController _tableVerticalController = ScrollController();
  final ScrollController _table930HorizontalController = ScrollController();
  final ScrollController _table930VerticalController = ScrollController();

  List<Record900> _maduru900 = [];
  List<Record900> _drop09_900 = [];
  List<Record900> _drop10_900 = [];

  List<Record930> _maduru930 = [];
  List<Record930> _drop09_930 = [];
  List<Record930> _drop10_930 = [];

  List<ShiftLogItem> _allLogs = [];

  @override
  void initState() {
    super.initState();
    _fetchAllData();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _fetchAllData(silent: true);
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _tableHorizontalController.dispose();
    _tableVerticalController.dispose();
    _table930HorizontalController.dispose();
    _table930VerticalController.dispose();
    super.dispose();
  }

  String _pickVal(Map<String, dynamic> m, List<String> keys, {String fallback = '-'}) {
    for (final k in keys) {
      if (m[k] != null && m[k].toString().trim().isNotEmpty) {
        return m[k].toString().trim();
      }
    }
    return fallback;
  }

  int _pickTimestamp(Map<String, dynamic> m) {
    final ts = m['timestamp'];
    if (ts is int) return ts;
    if (ts is double) return ts.toInt();
    return 0;
  }

  Record900 _parseMaduruRecord(String key, Map<String, dynamic> v) {
    final g1 = _pickVal(v, ['prev_cum_g1', 'meter_reading'], fallback: '');
    final g2 = _pickVal(v, ['prev_cum_g2'], fallback: '');
    String meterText = '-';
    if (g1.isNotEmpty && g2.isNotEmpty) {
      meterText = 'G1: $g1 | G2: $g2';
    } else if (g1.isNotEmpty) {
      meterText = g1;
    }

    final resLvl = _pickVal(v, ['res_level'], fallback: '');
    final wDis = _pickVal(v, ['water_dis'], fallback: '');
    final mDis = _pickVal(v, ['mahaweli_dis'], fallback: '');
    final extraParts = <String>[];
    if (resLvl.isNotEmpty) extraParts.add('Lvl: $resLvl');
    if (wDis.isNotEmpty) extraParts.add('W.Dis: $wDis');
    if (mDis.isNotEmpty) extraParts.add('Mah: $mDis');

    return Record900(
      plant: 'Sluice Maduruoya',
      date: _pickVal(v, ['date', 'Date'], fallback: key),
      powerKw: _pickVal(v, ['power', 'power_kw', 'Power']),
      meterReading: meterText,
      totalGen: _pickVal(v, ['total_daily_gen', 'total_generation', 'generation']),
      cebPf: _pickVal(v, ['ceb_pf', 'pf']),
      genStop: _pickVal(v, ['gen_stop_min', 'generator_stop', 'gen_stop']),
      powerDropKw: _pickVal(v, ['power_drop_kw', 'power_drop']),
      powerDropTime: _pickVal(v, ['power_drop_min', 'power_drop_time']),
      extraInfo: extraParts.isEmpty ? '-' : extraParts.join(' | '),
      timestamp: _pickTimestamp(v),
    );
  }

  void _extractMaduru930Node(dynamic r930Node, List<Record930> targetList) {
    if (r930Node is! Map) return;
    final nodeMap = Map<String, dynamic>.from(r930Node);

    if (nodeMap['history'] is Map) {
      final hist930 = Map<String, dynamic>.from(nodeMap['history']);
      hist930.forEach((key, val) {
        if (val is Map) {
          final v = Map<String, dynamic>.from(val);
          final dt = _pickVal(v, ['updated_date', 'date'], fallback: key);
          if (!targetList.any((e) => e.date == dt)) {
            targetList.add(Record930(
              plant: 'Sluice Maduruoya',
              date: dt,
              controlRoom: _pickVal(v, ['t1']),
              ceb: _pickVal(v, ['t2']),
              reading1060: _pickVal(v, ['ndep_va']),
              timeVal: _pickVal(v, ['ceb_mwh']),
              timestamp: _pickTimestamp(v),
            ));
          }
        }
      });
    }

    if (targetList.isEmpty && nodeMap['latest'] is Map) {
      final latest930 = Map<String, dynamic>.from(nodeMap['latest']);
      final dt = _pickVal(latest930, ['updated_date', 'date'], fallback: 'Latest');
      targetList.add(Record930(
        plant: 'Sluice Maduruoya',
        date: dt,
        controlRoom: _pickVal(latest930, ['t1']),
        ceb: _pickVal(latest930, ['t2']),
        reading1060: _pickVal(latest930, ['ndep_va']),
        timeVal: _pickVal(latest930, ['ceb_mwh']),
        timestamp: _pickTimestamp(latest930),
      ));
    }
  }

  Future<void> _fetchAllData({bool silent = false}) async {
    if (!silent) {
      setState(() => _isLoading = true);
    }

    try {
      final res = await http
          .get(Uri.parse('$kFirebaseBaseUrl/.json'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final root = decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};

        final m900 = <Record900>[];
        final m930 = <Record930>[];
        final mLogs = <ShiftLogItem>[];

        if (root['maduruoya'] is Map) {
          final mo = Map<String, dynamic>.from(root['maduruoya']);
          if (mo['history'] is Map) {
            final hist = Map<String, dynamic>.from(mo['history']);
            hist.forEach((key, val) {
              if (val is Map) {
                final v = Map<String, dynamic>.from(val);
                m900.add(_parseMaduruRecord(key, v));
              }
            });
          }
          if (m900.isEmpty && mo['latest'] is Map) {
            final latestMap = Map<String, dynamic>.from(mo['latest']);
            final dt = _pickVal(latestMap, ['updated_date', 'date'], fallback: 'Latest');
            m900.add(_parseMaduruRecord(dt, latestMap));
          }

          _extractMaduru930Node(mo['reading_930'], m930);
          _extractMaduru930Node(mo['readings_930'], m930);

          if (mo['shift_logs'] is Map) {
            final logs = Map<String, dynamic>.from(mo['shift_logs']);
            logs.forEach((key, val) {
              if (val is Map) {
                final v = Map<String, dynamic>.from(val);
                mLogs.add(ShiftLogItem(
                  id: key,
                  plant: 'Sluice Maduruoya',
                  dbPath: 'maduruoya/shift_logs/$key',
                  operatorName: _pickVal(v, ['operator'], fallback: 'Operator'),
                  type: _pickVal(v, ['type'], fallback: 'Normal Shift Note'),
                  note: _pickVal(v, ['note'], fallback: ''),
                  time: _pickVal(v, ['time'], fallback: ''),
                  timestamp: _pickTimestamp(v),
                ));
              }
            });
          }
        }

        if (m930.isEmpty) {
          _extractMaduru930Node(root['reading_930'], m930);
          _extractMaduru930Node(root['readings_930'], m930);
        }

        final d09_900 = _parsePlant900(root['drop_09'], 'Drop 09');
        final d09_930 = _parsePlant930(root['drop_09'], 'Drop 09');
        final d09Logs = _parsePlantLogs(root['drop_09'], 'Drop 09', 'drop_09/shift_logs');

        final d10_900 = _parsePlant900(root['drop_10'], 'Drop 10');
        final d10_930 = _parsePlant930(root['drop_10'], 'Drop 10');
        final d10Logs = _parsePlantLogs(root['drop_10'], 'Drop 10', 'drop_10/shift_logs');

        m900.sort((a, b) => b.date.compareTo(a.date));
        d09_900.sort((a, b) => b.date.compareTo(a.date));
        d10_900.sort((a, b) => b.date.compareTo(a.date));

        m930.sort((a, b) => b.date.compareTo(a.date));
        d09_930.sort((a, b) => b.date.compareTo(a.date));
        d10_930.sort((a, b) => b.date.compareTo(a.date));

        final combinedLogs = [...mLogs, ...d09Logs, ...d10Logs];
        combinedLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        if (mounted) {
          setState(() {
            _maduru900 = m900;
            _drop09_900 = d09_900;
            _drop10_900 = d10_900;
            _maduru930 = m930;
            _drop09_930 = d09_930;
            _drop10_930 = d10_930;
            _allLogs = combinedLogs;
            _isConnected = true;
            _isLoading = false;
            _lastSyncTime = DateFormat('hh:mm:ss a').format(DateTime.now());
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isConnected = false;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isLoading = false;
        });
      }
    }
  }

  List<Record900> _parsePlant900(dynamic node, String plantName) {
    final list = <Record900>[];
    if (node is Map && node['readings_900'] is Map) {
      final rMap = Map<String, dynamic>.from(node['readings_900']);
      rMap.forEach((key, val) {
        if (val is Map) {
          final v = Map<String, dynamic>.from(val);
          list.add(Record900(
            plant: plantName,
            date: _pickVal(v, ['date'], fallback: key),
            powerKw: _pickVal(v, ['power_kw']),
            meterReading: _pickVal(v, ['meter_reading']),
            totalGen: _pickVal(v, ['total_generation']),
            cebPf: _pickVal(v, ['ceb_pf']),
            genStop: _pickVal(v, ['generator_stop']),
            powerDropKw: _pickVal(v, ['power_drop_kw']),
            powerDropTime: _pickVal(v, ['power_drop_time']),
            timestamp: _pickTimestamp(v),
          ));
        }
      });
    }
    return list;
  }

  List<Record930> _parsePlant930(dynamic node, String plantName) {
    final list = <Record930>[];
    if (node is Map && node['readings_930'] is Map) {
      final rMap = Map<String, dynamic>.from(node['readings_930']);
      rMap.forEach((key, val) {
        if (val is Map) {
          final v = Map<String, dynamic>.from(val);
          list.add(Record930(
            plant: plantName,
            date: _pickVal(v, ['date'], fallback: key),
            controlRoom: _pickVal(v, ['control_room']),
            ceb: _pickVal(v, ['ceb']),
            reading1060: _pickVal(v, ['reading_10_6_0']),
            timeVal: _pickVal(v, ['time_value']),
            timestamp: _pickTimestamp(v),
          ));
        }
      });
    }
    return list;
  }

  List<ShiftLogItem> _parsePlantLogs(dynamic node, String plantName, String basePath) {
    final list = <ShiftLogItem>[];
    if (node is Map && node['shift_logs'] is Map) {
      final lMap = Map<String, dynamic>.from(node['shift_logs']);
      lMap.forEach((key, val) {
        if (val is Map) {
          final v = Map<String, dynamic>.from(val);
          list.add(ShiftLogItem(
            id: key,
            plant: plantName,
            dbPath: '$basePath/$key',
            operatorName: _pickVal(v, ['operator'], fallback: 'Operator'),
            type: _pickVal(v, ['type'], fallback: 'Normal Shift Note'),
            note: _pickVal(v, ['note'], fallback: ''),
            time: _pickVal(v, ['time'], fallback: ''),
            timestamp: _pickTimestamp(v),
          ));
        }
      });
    }
    return list;
  }

  Future<void> _deleteShiftLog(ShiftLogItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Shift Log?'),
        content: Text('Delete log from ${item.plant} (${item.operatorName})?\n"${item.note}"'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final res = await http.delete(Uri.parse('$kFirebaseBaseUrl/${item.dbPath}.json'));
      if (res.statusCode == 200) {
        _fetchAllData(silent: true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Shift log deleted!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            EpLogoWidget(size: 42),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EAGLE POWER',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0A2540)),
                  ),
                  Text(
                    'Master Operations Dashboard v1.0',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(),
            SizedBox(height: 6),
            Text(
              'Centralized Hydro Power Monitoring System for:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text('• Sluice Maduruoya Hydro Power Plant', style: TextStyle(fontSize: 12)),
            Text('• Drop 09 Hydro Power Plant', style: TextStyle(fontSize: 12)),
            Text('• Drop 10 Hydro Power Plant', style: TextStyle(fontSize: 12)),
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 4),
            Text(
              'Developed by Aruna Ruwandipa',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2540),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCsv() async {
    final records = _getActive900Records();
    final buffer = StringBuffer();
    buffer.writeln('Date,Plant,Power (kW),Meter Reading,Total Gen (MWh),CEB P.F (Min),Gen Stop (Min),Power Drop (kW),Drop Time (Min),Additional Info');

    for (final r in records) {
      buffer.writeln(
          '"${r.date}","${r.plant}","${r.powerKw}","${r.meterReading}","${r.totalGen}","${r.cebPf}","${r.genStop}","${r.powerDropKw}","${r.powerDropTime}","${r.extraInfo}"');
    }

    try {
      final userProfile = Platform.environment['USERPROFILE'] ?? '.';
      final desktopDir = Directory('$userProfile\\Desktop');
      final targetDir = desktopDir.existsSync() ? desktopDir : Directory.current;
      final tabName = ['Overview', 'SluiceMaduruoya', 'Drop09', 'Drop10'][_selectedTab];
      final fileStamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final file = File('${targetDir.path}\\EaglePower_${tabName}_$fileStamp.csv');
      await file.writeAsString(buffer.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported to: ${file.path}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  List<Record900> _getActive900Records() {
    List<Record900> base;
    if (_selectedTab == 0) {
      base = [..._maduru900, ..._drop09_900, ..._drop10_900];
      base.sort((a, b) => b.date.compareTo(a.date));
    } else if (_selectedTab == 1) {
      base = _maduru900;
    } else if (_selectedTab == 2) {
      base = _drop09_900;
    } else {
      base = _drop10_900;
    }

    if (_dateFilter.trim().isEmpty) return base;
    final q = _dateFilter.trim().toLowerCase();
    return base.where((r) => r.date.toLowerCase().contains(q) || r.plant.toLowerCase().contains(q)).toList();
  }

  List<Record930> _getActive930Records() {
    if (_selectedTab == 1) return _maduru930;
    if (_selectedTab == 2) return _drop09_930;
    if (_selectedTab == 3) return _drop10_930;
    return [];
  }

  List<ShiftLogItem> _getActiveLogs() {
    if (_selectedTab == 0) return _allLogs;
    final target = ['', 'Sluice Maduruoya', 'Drop 09', 'Drop 10'][_selectedTab];
    return _allLogs.where((l) => l.plant == target).toList();
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'EAGLE POWER - MASTER OPERATIONS DASHBOARD',
      'EAGLE POWER - SLUICE MADURUOYA OPERATIONS',
      'EAGLE POWER - DROP 09 OPERATIONS',
      'EAGLE POWER - DROP 10 OPERATIONS',
    ];

    return Scaffold(
      body: Row(
        children: [
          // ==========================================
          // LEFT SIDEBAR NAVIGATION (4 ANIMATED CARDS + ABOUT)
          // ==========================================
          Container(
            width: 235,
            color: const Color(0xFF0A2540),
            child: Column(
              children: [
                const SizedBox(height: 22),
                const EpLogoWidget(size: 72),
                const SizedBox(height: 10),
                const Text(
                  'EAGLE POWER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                  ),
                ),
                const Text(
                  'Master Control',
                  style: TextStyle(color: Colors.white60, fontSize: 11.5),
                ),
                const SizedBox(height: 20),

                // 4 Animated Professional Navigation Cards (No Lightning Icons)
                SidebarNavCard(
                  title: 'OVERVIEW',
                  subtitle: 'All Plants Summary',
                  accentColor: const Color(0xFF1976D2),
                  isSelected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                SidebarNavCard(
                  title: 'SLUICE MADURUOYA',
                  subtitle: 'Main Hydro Station',
                  accentColor: const Color(0xFF0288D1),
                  isSelected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
                SidebarNavCard(
                  title: 'DROP 09',
                  subtitle: 'Canal Hydro Unit 09',
                  accentColor: const Color(0xFF0D47A1),
                  isSelected: _selectedTab == 2,
                  onTap: () => setState(() => _selectedTab = 2),
                ),
                SidebarNavCard(
                  title: 'DROP 10',
                  subtitle: 'Canal Hydro Unit 10',
                  accentColor: const Color(0xFF00796B),
                  isSelected: _selectedTab == 3,
                  onTap: () => setState(() => _selectedTab = 3),
                ),

                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'Last Sync: $_lastSyncTime',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 10.5),
                  ),
                ),
                const SizedBox(height: 8),
                // Compact About Button at bottom of Sidebar
                Padding(
                  padding: const EdgeInsets.only(bottom: 14, left: 16, right: 16),
                  child: InkWell(
                    onTap: _showAboutDialog,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline, color: Colors.white70, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'About',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ==========================================
          // RIGHT CONTENT AREA
          // ==========================================
          Expanded(
            child: Column(
              children: [
                // TOP HEADER BAR
                Container(
                  height: 66,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          titles[_selectedTab],
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0A2540),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _isConnected ? Colors.green : Colors.red,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: _isConnected ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isConnected ? 'LIVE CONNECTED' : 'OFFLINE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _isConnected ? Colors.green.shade800 : Colors.red.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.table_view, size: 17, color: Colors.green),
                        label: const Text('Export CSV'),
                        onPressed: _exportCsv,
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D47A1),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.refresh, size: 17),
                        label: const Text('Refresh'),
                        onPressed: () => _fetchAllData(),
                      ),
                    ],
                  ),
                ),

                // MAIN BODY WORKSPACE
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // LEFT / CENTER: SUMMARY CARDS + TABLES
                              Expanded(
                                flex: 7,
                                child: Column(
                                  children: [
                                    _selectedTab == 0
                                        ? _buildOverviewCards()
                                        : _buildPlantSummaryCards(),
                                    const SizedBox(height: 16),
                                    Expanded(
                                      child: _selectedTab == 0
                                          ? _build900TableCard(showPlantCol: true)
                                          : Column(
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child: _build900TableCard(showPlantCol: false),
                                                ),
                                                const SizedBox(height: 12),
                                                Expanded(
                                                  flex: 2,
                                                  child: _build930TableCard(),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),

                              // RIGHT PANEL: SHIFT LOGS & FAULT ALERTS
                              Expanded(
                                flex: 3,
                                child: _buildShiftLogsPanel(),
                              ),
                            ],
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

  // OVERVIEW TOP 3 ANIMATED HOVER CARDS (9:00 AM ONLY)
  Widget _buildOverviewCards() {
    final moLatest = _maduru900.isNotEmpty ? _maduru900.first : null;
    final d09Latest = _drop09_900.isNotEmpty ? _drop09_900.first : null;
    final d10Latest = _drop10_900.isNotEmpty ? _drop10_900.first : null;

    return Row(
      children: [
        Expanded(
          child: AnimatedHoverPlantCard(
            title: 'SLUICE MADURUOYA',
            color: const Color(0xFF0288D1),
            gen: moLatest != null ? '${moLatest.totalGen} MWh' : '-- MWh',
            power: moLatest != null ? '${moLatest.powerKw} kW' : '-- kW',
            subText: moLatest != null ? 'Date: ${moLatest.date} (${moLatest.extraInfo})' : 'No records yet',
            onTap: () => setState(() => _selectedTab = 1),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: AnimatedHoverPlantCard(
            title: 'DROP 09',
            color: const Color(0xFF0D47A1),
            gen: d09Latest != null ? '${d09Latest.totalGen} MWh' : '-- MWh',
            power: d09Latest != null ? '${d09Latest.powerKw} kW' : '-- kW',
            subText: d09Latest != null ? 'Date: ${d09Latest.date}' : 'No records yet',
            onTap: () => setState(() => _selectedTab = 2),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: AnimatedHoverPlantCard(
            title: 'DROP 10',
            color: const Color(0xFF00695C),
            gen: d10Latest != null ? '${d10Latest.totalGen} MWh' : '-- MWh',
            power: d10Latest != null ? '${d10Latest.powerKw} kW' : '-- kW',
            subText: d10Latest != null ? 'Date: ${d10Latest.date}' : 'No records yet',
            onTap: () => setState(() => _selectedTab = 3),
          ),
        ),
      ],
    );
  }

  // PLANT SPECIFIC 3 COLORED CARDS
  Widget _buildPlantSummaryCards() {
    final records = _getActive900Records();
    final latest = records.isNotEmpty ? records.first : null;
    final isMaduru = _selectedTab == 1;

    final primaryColor = _selectedTab == 1
        ? const Color(0xFF0288D1)
        : (_selectedTab == 2 ? const Color(0xFF0D47A1) : const Color(0xFF00695C));

    return Row(
      children: [
        Expanded(
          child: _plantDetailCard(
            title: 'GENERATION & POWER',
            icon: Icons.bolt,
            color: primaryColor,
            mainValue: latest != null ? '${latest.totalGen} MWh' : '-- MWh',
            subLabel: 'Active Power: ${latest != null ? "${latest.powerKw} kW" : "-- kW"}',
            footerText: latest != null ? 'Date: ${latest.date}' : 'No records yet',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _plantDetailCard(
            title: 'METER READING',
            icon: Icons.speed,
            color: const Color(0xFF1565C0),
            mainValue: latest != null ? latest.meterReading : '--',
            subLabel: isMaduru ? 'Cumulative G1 & G2' : '9:00 AM Meter Value',
            footerText: latest != null ? 'Power Drop: ${latest.powerDropKw} kW (${latest.powerDropTime}m)' : '-',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _plantDetailCard(
            title: isMaduru ? 'RESERVOIR & STOP' : 'CEB P.F & GEN STOP',
            icon: isMaduru ? Icons.water_drop : Icons.timer,
            color: const Color(0xFF283593),
            mainValue: latest != null ? '${latest.genStop} Min' : '-- Min',
            subLabel: isMaduru
                ? (latest != null ? latest.extraInfo : '-')
                : 'CEB P.F: ${latest != null ? latest.cebPf : "-"} Min',
            footerText: isMaduru
                ? 'CEB P.F: ${latest != null ? latest.cebPf : "-"} Min'
                : 'Generator Stop Duration',
          ),
        ),
      ],
    );
  }

  Widget _plantDetailCard({
    required String title,
    required IconData icon,
    required Color color,
    required String mainValue,
    required String subLabel,
    required String footerText,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.28),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              mainValue,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Text(
            footerText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // 9:00 AM GENERATION TABLE WITH COMPACT DATE FILTER
  Widget _build900TableCard({required bool showPlantCol}) {
    final records = _getActive900Records();
    final plantLabel = ['All Plants', 'Sluice Maduruoya', 'Drop 09', 'Drop 10'][_selectedTab];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '9:00 AM Generation Records ($plantLabel)',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A2540)),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 145,
                height: 30,
                child: TextField(
                  onChanged: (v) => setState(() => _dateFilter = v),
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Date filter...',
                    hintStyle: const TextStyle(fontSize: 11),
                    prefixIcon: const Icon(Icons.search, size: 15),
                    prefixIconConstraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: records.isEmpty
                ? const Center(child: Text('No 9:00 AM records found.'))
                : Scrollbar(
                    controller: _tableVerticalController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    child: SingleChildScrollView(
                      controller: _tableVerticalController,
                      scrollDirection: Axis.vertical,
                      child: Scrollbar(
                        controller: _tableHorizontalController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        notificationPredicate: (notif) => notif.depth == 0,
                        child: SingleChildScrollView(
                          controller: _tableHorizontalController,
                          scrollDirection: Axis.horizontal,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                              columnSpacing: 22,
                              columns: [
                                const DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                if (showPlantCol)
                                  const DataColumn(label: Text('Plant', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Power (kW)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Meter Reading', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Total Gen (MWh)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('CEB P.F (Min)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Gen Stop (Min)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Power Drop (kW)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Drop Time (Min)', style: TextStyle(fontWeight: FontWeight.bold))),
                                const DataColumn(label: Text('Reservoir / Dis', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: records.map((r) {
                                return DataRow(cells: [
                                  DataCell(Text(r.date, style: const TextStyle(fontWeight: FontWeight.w600))),
                                  if (showPlantCol) DataCell(Text(r.plant)),
                                  DataCell(Text(r.powerKw)),
                                  DataCell(Text(r.meterReading)),
                                  DataCell(Text(r.totalGen, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)))),
                                  DataCell(Text(r.cebPf)),
                                  DataCell(Text(r.genStop)),
                                  DataCell(Text(r.powerDropKw)),
                                  DataCell(Text(r.powerDropTime)),
                                  DataCell(Text(r.extraInfo)),
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // 9:30 AM READINGS TABLE
  Widget _build930TableCard() {
    final records = _getActive930Records();
    final isMaduru = _selectedTab == 1;
    final isDrop10 = _selectedTab == 3;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '9:30 AM Readings',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A2540)),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: records.isEmpty
                ? const Center(child: Text('No 9:30 AM readings recorded yet.'))
                : Scrollbar(
                    controller: _table930VerticalController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _table930VerticalController,
                      scrollDirection: Axis.vertical,
                      child: Scrollbar(
                        controller: _table930HorizontalController,
                        thumbVisibility: true,
                        notificationPredicate: (notif) => notif.depth == 0,
                        child: SingleChildScrollView(
                          controller: _table930HorizontalController,
                          scrollDirection: Axis.horizontal,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                              columnSpacing: 32,
                              columns: isMaduru
                                  ? const [
                                      DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('T1', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('T2', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('NDEP VA', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('CEB (MWh)', style: TextStyle(fontWeight: FontWeight.bold))),
                                    ]
                                  : [
                                      const DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                      const DataColumn(label: Text('Control Room', style: TextStyle(fontWeight: FontWeight.bold))),
                                      const DataColumn(label: Text('CEB', style: TextStyle(fontWeight: FontWeight.bold))),
                                      if (isDrop10) ...[
                                        const DataColumn(label: Text('10.6.0', style: TextStyle(fontWeight: FontWeight.bold))),
                                        const DataColumn(label: Text('Time', style: TextStyle(fontWeight: FontWeight.bold))),
                                      ],
                                    ],
                              rows: records.map((r) {
                                if (isMaduru) {
                                  return DataRow(cells: [
                                    DataCell(Text(r.date, style: const TextStyle(fontWeight: FontWeight.w600))),
                                    DataCell(Text(r.controlRoom)),
                                    DataCell(Text(r.ceb)),
                                    DataCell(Text(r.reading1060)),
                                    DataCell(Text(r.timeVal, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)))),
                                  ]);
                                }
                                return DataRow(cells: [
                                  DataCell(Text(r.date, style: const TextStyle(fontWeight: FontWeight.w600))),
                                  DataCell(Text(r.controlRoom)),
                                  DataCell(Text(r.ceb)),
                                  if (isDrop10) ...[
                                    DataCell(Text(r.reading1060)),
                                    DataCell(Text(r.timeVal)),
                                  ],
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // RIGHT PANEL: SHIFT LOGS & FAULT ALERTS
  Widget _buildShiftLogsPanel() {
    final logs = _getActiveLogs();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assignment_late, color: Color(0xFF0A2540), size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'SHIFT LOGS & FAULT ALERTS',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0A2540)),
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          Expanded(
            child: logs.isEmpty
                ? const Center(child: Text('No Shift Logs or Fault Alerts.'))
                : ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, idx) {
                      final log = logs[idx];
                      final isFault = log.type == 'Fault Alert';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isFault ? Colors.red.shade50 : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isFault ? Colors.red.shade300 : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isFault ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                              color: isFault ? Colors.red : const Color(0xFF0D47A1),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${isFault ? "FAULT ALERT" : "Shift Note"} (${log.plant})',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isFault ? Colors.red.shade900 : const Color(0xFF0A2540),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${log.note} - ${log.operatorName}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '(${log.time})',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 19, color: Colors.grey),
                              tooltip: 'Delete Log',
                              onPressed: () => _deleteShiftLog(log),
                            ),
                          ],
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
