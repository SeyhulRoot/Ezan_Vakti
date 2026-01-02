import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cupertino_icons/cupertino_icons.dart';
import '../providers.dart';
import '../models/types.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Map<String, dynamic>? _calculateNextPrayer(PrayerData? data) {
    if (data == null) return null;

    final times = data.timings;
    final now = _currentTime;
    
    final displayNames = {
      'Fajr': "İmsak",
      'Sunrise': "Güneş",
      'Dhuhr': "Öğle",
      'Asr': "İkindi",
      'Maghrib': "Akşam",
      'Isha': "Yatsı"
    };

    final order = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    String? nextPrayerKey;
    DateTime? nextPrayerTime;

    for (var key in order) {
      final timeStr = times[key]!.split(' ')[0];
      final parts = timeStr.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      
      final prayerDate = DateTime(now.year, now.month, now.day, h, m);
      
      if (prayerDate.isAfter(now)) {
        nextPrayerKey = key;
        nextPrayerTime = prayerDate;
        break;
      }
    }

    if (nextPrayerKey == null) {
      nextPrayerKey = 'Fajr';
      final timeStr = times['Fajr']!.split(' ')[0];
      final parts = timeStr.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      
      nextPrayerTime = DateTime(now.year, now.month, now.day, h, m).add(const Duration(days: 1));
    }

    final diff = nextPrayerTime!.difference(now);
    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');

    return {
      'name': displayNames[nextPrayerKey] ?? nextPrayerKey,
      'time': DateFormat('HH:mm').format(nextPrayerTime),
      'timeLeft': "$hours:$minutes:$seconds",
    };
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(prayerTimesProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    // Dynamic background gradient based on time could be cool, 
    // for now sticking to a clean subtle background.

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, d MMMM', 'tr_TR').format(_currentTime),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text(
                            settings.city,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0),
                   Icon(Icons.mosque, color: theme.colorScheme.primary.withOpacity(0.2), size: 40)
                    .animate().fadeIn(delay: 200.ms).scale(),
                ],
              ),
            ),

            // Main Content
            asyncData.when(
                data: (data) {
                  if (data == null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_off, size: 60, color: theme.colorScheme.tertiary),
                          const SizedBox(height: 16),
                          const Text("Vakitlere ulaşılamadı."),
                          TextButton(
                            onPressed: () => ref.refresh(prayerTimesProvider),
                            child: const Text("Yenile"),
                          )
                        ],
                      ),
                    );
                  }

                  final nextInfo = _calculateNextPrayer(data);

                  return Column(
                     children: [
                      const SizedBox(height: 10),
                      // Countdown Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          // Premium Gradient
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF059669), // Emerald 600
                              const Color(0xFF10B981), // Emerald 500
                              const Color(0xFF34D399), // Emerald 400
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF059669).withOpacity(0.4),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -20,
                              top: -20,
                              child: Icon(Icons.access_time_filled, 
                                size: 180, 
                                color: Colors.white.withOpacity(0.1)
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "${nextInfo?['name']} Vaktine",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    nextInfo?['timeLeft'] ?? "--:--:--",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 48,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1,
                                      fontFeatures: [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.schedule, color: Colors.white.withOpacity(0.8), size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        "Vakit: ${nextInfo?['time']}",
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
                      
                      const SizedBox(height: 30),
                      
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                         child: Row(
                          children: [
                            Text(
                              "Günün Vakitleri",
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const Spacer(),
                          ],
                         ),
                      ),

                      const SizedBox(height: 16),

                      // Times List
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _buildTimeRow(context, "İmsak", data.timings['Fajr']!, nextInfo?['name'] == 'İmsak', Icons.nightlight_round),
                          _buildTimeRow(context, "Güneş", data.timings['Sunrise']!, nextInfo?['name'] == 'Güneş', Icons.wb_sunny_outlined),
                          _buildTimeRow(context, "Öğle", data.timings['Dhuhr']!, nextInfo?['name'] == 'Öğle', Icons.wb_sunny),
                          _buildTimeRow(context, "İkindi", data.timings['Asr']!, nextInfo?['name'] == 'İkindi', Icons.wb_twilight),
                          _buildTimeRow(context, "Akşam", data.timings['Maghrib']!, nextInfo?['name'] == 'Akşam', Icons.wb_twilight),
                          _buildTimeRow(context, "Yatsı", data.timings['Isha']!, nextInfo?['name'] == 'Yatsı', Icons.bedtime),
                        ].animate(interval: 50.ms).fadeIn().slideX(begin: 0.1, end: 0),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Daily Content (Ayet & Hadis) - NOW AT THE BOTTOM
                      Consumer(
                        builder: (context, ref, child) {
                          final contentAsync = ref.watch(dailyContentProvider);
                          
                          return contentAsync.when(
                            data: (content) {
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                                    child: Row(
                                      children: [
                                        Text("Günün Sözleri", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  // Show BOTH cards vertically (no PageView)
                                  SizedBox(
                                    height: 180, // Fixed height for UI consistency
                                    child: _buildContentCard(context, "Günün Ayeti", content.ayet.text, content.ayet.source, Icons.menu_book_rounded, Colors.teal),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 180,
                                    child: _buildContentCard(context, "Günün Hadisi", content.hadis.text, content.hadis.source, Icons.format_quote_rounded, Colors.indigo),
                                  ),
                                  const SizedBox(height: 30),
                                ],
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const SizedBox.shrink(),
                          );
                        },
                      ),
                    ],
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(color: theme.colorScheme.primary),
                ),
                error: (err, stack) => Center(child: Text("Bir hata oluştu: $err")),
              ),

          ],
        ),
      ),
    );
  }

  Widget _buildTimeRow(BuildContext context, String name, String time, bool isNext, IconData icon) {
    final cleanTime = time.split(' ')[0];
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isNext ? colorScheme.primaryContainer : theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isNext 
          ? Border.all(color: colorScheme.primary.withOpacity(0.3), width: 1.5)
          : Border.all(color: Colors.transparent),
        boxShadow: [
          if (!isNext)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isNext ? colorScheme.primary.withOpacity(0.1) : colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isNext ? colorScheme.primary : colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                  color: isNext ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                ),
              ),
            ],
          ),
          Text(
            cleanTime,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
              color: isNext ? colorScheme.primary : colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentCard(BuildContext context, String title, String text, String source, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                "\"$text\"",
                style: const TextStyle(fontSize: 15, height: 1.5, fontStyle: FontStyle.italic),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              "- $source",
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
