import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'models/calendar_models.dart';
import 'screens/calendar_tab.dart';
import 'screens/notifications_tab.dart';
import 'screens/profile_tab.dart';
import 'screens/stats_tab.dart';
import 'screens/tasks_tab.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/widget_service.dart';
import 'theme/app_theme.dart';
import 'widgets/event_dialog.dart';
import 'widgets/snowfall_overlay.dart';
import 'widgets/wallpaper_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LichAmApp());
}

class LichAmApp extends StatefulWidget {
  const LichAmApp({super.key});

  @override
  State<LichAmApp> createState() => _LichAmAppState();
}

class _LichAmAppState extends State<LichAmApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  StreamSubscription<Uri?>? _widgetClickSub;
  int _tabIndex = 0;
  DateTime _currentMonth =
      DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();

  AppSettings _settings = const AppSettings();
  WidgetStyleSettings _widgetStyle = const WidgetStyleSettings();
  List<CalendarEvent> _events = [];
  List<TodoTask> _tasks = [];
  List<CountdownItem> _countdowns = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  @override
  void dispose() {
    _widgetClickSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Mỗi lần quay lại app (vd. sang ngày mới) → đồng bộ lại widget ngoài màn hình.
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      WidgetService.updateAllWidgets(
          events: _events, tasks: _tasks, style: _widgetStyle);
      if (state == AppLifecycleState.resumed && mounted) setState(() {});
    }
  }

  Future<void> _bootstrap() async {
    final settings = await StorageService.loadSettings();
    final widgetStyle = await StorageService.loadWidgetStyle();
    final events = await StorageService.loadEvents();
    final tasks = await StorageService.loadTasks();
    final countdowns = await StorageService.loadCountdowns();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _widgetStyle = widgetStyle;
      _events = events;
      _tasks = tasks;
      _countdowns = countdowns;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () async {
        try {
          await NotificationService.rescheduleAll(
              events: events, settings: settings);
        } catch (_) {}
        try {
          await WidgetService.updateAllWidgets(
              events: events, tasks: tasks, style: widgetStyle);
        } catch (_) {}
        if (Platform.isAndroid) {
          try {
            final initialUri =
                await HomeWidget.initiallyLaunchedFromHomeWidget();
            if (initialUri != null) _handleWidgetUri(initialUri);
          } catch (_) {}
          _widgetClickSub ??=
              HomeWidget.widgetClicked.listen(_handleWidgetUri);
        }
      });
    });
  }

  Future<void> _handleWidgetUri(Uri? uri) async {
    if (uri == null || uri.scheme != 'licham' || !mounted) return;
    final action = uri.path.replaceAll('/', '');
    DateTime targetDate = DateTime.now();
    final dateParam = uri.queryParameters['date'];
    if (dateParam != null) {
      final parsed = DateTime.tryParse(dateParam);
      if (parsed != null) targetDate = parsed;
    }
    if (action == 'tasks') {
      setState(() => _tabIndex = 1);
      return;
    }
    setState(() {
      _tabIndex = 0;
      _selectedDate = targetDate;
      _currentMonth = DateTime(targetDate.year, targetDate.month);
    });
    if (action == 'add_event') {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ctx = _navKey.currentContext;
        if (ctx == null || !mounted) return;
        final created = await showEventEditorDialog(
          context: ctx,
          dateIso: StorageService.formatIso(targetDate),
          isDark: _settings.isDarkMode,
        );
        if (created != null) {
          await _saveEvent(created);
        }
      });
    }
  }

  Future<void> _updateSettings(AppSettings updated) async {
    setState(() => _settings = updated);
    await StorageService.saveSettings(updated);
    await NotificationService.rescheduleAll(
        events: _events, settings: updated);
  }

  Future<void> _updateWidgetStyle(WidgetStyleSettings updated) async {
    setState(() => _widgetStyle = updated);
    await StorageService.saveWidgetStyle(updated);
    await WidgetService.updateAllWidgets(
        events: _events, tasks: _tasks, style: updated);
  }

  Future<void> _saveEvent(CalendarEvent event) async {
    final idx = _events.indexWhere((e) => e.id == event.id);
    final next = List<CalendarEvent>.from(_events);
    if (idx >= 0) {
      next[idx] = event;
    } else {
      next.add(event);
    }
    setState(() => _events = next);
    await StorageService.saveEvents(next);
    await NotificationService.rescheduleAll(
        events: next, settings: _settings);
    await WidgetService.updateAllWidgets(
        events: next, tasks: _tasks, style: _widgetStyle);
  }

  Future<void> _deleteEvent(String id) async {
    final next = _events.where((e) => e.id != id).toList();
    setState(() => _events = next);
    await StorageService.saveEvents(next);
    await NotificationService.rescheduleAll(
        events: next, settings: _settings);
    await WidgetService.updateAllWidgets(
        events: next, tasks: _tasks, style: _widgetStyle);
  }

  Future<void> _addTask(TodoTask task) async {
    final next = [task, ..._tasks];
    setState(() => _tasks = next);
    await StorageService.saveTasks(next);
    await WidgetService.updateAllWidgets(
        events: _events, tasks: next, style: _widgetStyle);
  }

  Future<void> _toggleTask(TodoTask updated) async {
    final next =
        _tasks.map((t) => t.id == updated.id ? updated : t).toList();
    setState(() => _tasks = next);
    await StorageService.saveTasks(next);
    await WidgetService.updateAllWidgets(
        events: _events, tasks: next, style: _widgetStyle);
  }

  Future<void> _deleteTask(String id) async {
    final next = _tasks.where((t) => t.id != id).toList();
    setState(() => _tasks = next);
    await StorageService.saveTasks(next);
    await WidgetService.updateAllWidgets(
        events: _events, tasks: next, style: _widgetStyle);
  }

  Future<void> _addCountdown(CountdownItem item) async {
    final next = [item, ..._countdowns];
    setState(() => _countdowns = next);
    await StorageService.saveCountdowns(next);
  }

  Future<void> _togglePinCountdown(CountdownItem updated) async {
    final next =
        _countdowns.map((c) => c.id == updated.id ? updated : c).toList();
    setState(() => _countdowns = next);
    await StorageService.saveCountdowns(next);
  }

  Future<void> _deleteCountdown(String id) async {
    final next = _countdowns.where((c) => c.id != id).toList();
    setState(() => _countdowns = next);
    await StorageService.saveCountdowns(next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _settings.isDarkMode;
    final fontFamily = AppThemeHelper.resolveFontFamily(_settings.appFontFamily);

    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: 'Lịch Âm Việt Nam',
      theme: isDark
          ? ThemeData.dark().copyWith(
              textTheme: ThemeData.dark().textTheme.apply(
                    fontFamily: fontFamily,
                  ),
              colorScheme: const ColorScheme.dark(
                primary: AppThemeHelper.accentPurple,
              ),
            )
          : ThemeData.light().copyWith(
              textTheme: ThemeData.light().textTheme.apply(
                    fontFamily: fontFamily,
                  ),
              colorScheme: const ColorScheme.light(
                primary: AppThemeHelper.accentPurple,
              ),
            ),
      home: Builder(
        builder: (innerContext) => Scaffold(
          backgroundColor: isDark ? Colors.black : const Color(0xFFF6F5FA),
          body: Stack(
            children: [
              Positioned.fill(child: AppThemeHelper.buildBackground(_settings)),
              if (_settings.enableSnowfall)
                const Positioned.fill(child: SnowfallOverlay()),
              IndexedStack(
                index: _tabIndex,
                children: [
                  CalendarTab(
                    currentMonth: _currentMonth,
                    selectedDate: _selectedDate,
                    settings: _settings,
                    events: _events,
                    tasks: _tasks,
                    onSelectDate: (d) {
                      setState(() {
                        _selectedDate = d;
                        _currentMonth = DateTime(d.year, d.month);
                      });
                    },
                    onMonthChanged: (m) {
                      setState(() => _currentMonth = m);
                    },
                    onGoToday: () {
                      final now = DateTime.now();
                      setState(() {
                        _selectedDate = now;
                        _currentMonth = DateTime(now.year, now.month);
                      });
                    },
                    onOpenWallpaper: () => showWallpaperPickerSheet(
                      context: innerContext,
                      settings: _settings,
                      onChanged: _updateSettings,
                    ),
                    onOpenNotifications: () => setState(() => _tabIndex = 3),
                    onSaveEvent: _saveEvent,
                    onDeleteEvent: _deleteEvent,
                  ),
                  TasksTab(
                    tasks: _tasks,
                    selectedDate: _selectedDate,
                    isDark: isDark,
                    onAddTask: _addTask,
                    onToggleTask: _toggleTask,
                    onDeleteTask: _deleteTask,
                  ),
                  StatsTab(
                    events: _events,
                    tasks: _tasks,
                    countdowns: _countdowns,
                    settings: _settings,
                    onAddCountdown: _addCountdown,
                    onTogglePinCountdown: _togglePinCountdown,
                    onDeleteCountdown: _deleteCountdown,
                    onTogglePinTet: () => _updateSettings(
                      _settings.copyWith(
                        pinTetCountdown: !_settings.pinTetCountdown,
                      ),
                    ),
                  ),
                  NotificationsTab(
                    settings: _settings,
                    events: _events,
                    onUpdateSettings: _updateSettings,
                  ),
                  ProfileTab(
                    settings: _settings,
                    widgetStyle: _widgetStyle,
                    events: _events,
                    tasks: _tasks,
                    onUpdateSettings: _updateSettings,
                    onUpdateWidgetStyle: _updateWidgetStyle,
                    onOpenWallpaper: () => showWallpaperPickerSheet(
                      context: innerContext,
                      settings: _settings,
                      onChanged: _updateSettings,
                    ),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: _BottomNavBar(
            currentIndex: _tabIndex,
            isDark: isDark,
            onTap: (i) => setState(() => _tabIndex = i),
          ),
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.currentIndex,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.calendar_month_outlined, label: 'Lịch'),
      (icon: Icons.checklist_rounded, label: 'Công việc'),
      (icon: Icons.bar_chart_rounded, label: 'Thống kê'),
      (icon: Icons.notifications_none_rounded, label: 'Thông báo'),
      (icon: Icons.person_outline_rounded, label: 'Cá nhân'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0E1220).withValues(alpha: 0.92)
            : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white12 : Colors.black12,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == currentIndex;
              final color = active
                  ? AppThemeHelper.accentPurple
                  : (isDark ? Colors.white54 : Colors.black54);
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(items[i].icon, size: 22, color: color),
                      const SizedBox(height: 3),
                      Text(
                        items[i].label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: active
                              ? AppThemeHelper.accentPurple
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
