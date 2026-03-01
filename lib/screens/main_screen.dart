import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'schedule_screen.dart';
import '../models/schedule_item.dart';
import '../services/schedule_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('НХТК Расписание'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Сегодня'),
              Tab(text: 'Расписание'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TodayScheduleScreen(),
            ScheduleScreen(groupCode: '09.07.13п1'), // Временный код группы, можно будет передавать как параметр
          ],
        ),
      ),
    );
  }
}

class TodayScheduleScreen extends StatefulWidget {
  const TodayScheduleScreen({super.key});

  @override
  State<TodayScheduleScreen> createState() => _TodayScheduleScreenState();
}

class _TodayScheduleScreenState extends State<TodayScheduleScreen> {
  final ScheduleService _scheduleService = ScheduleService();
  List<ScheduleItem> _todayLessons = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTodaySchedule();
  }

  Future<void> _loadTodaySchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await _scheduleService.getSchedule(groupCode: '09.07.13п1');
      
      // Фильтруем пары только на сегодня
      final today = DateTime.now();
      final formatter = DateFormat('dd.MM.yyyy');
      final todayStr = formatter.format(today);
      
      final todayItems = items.where((item) => 
        item.date == todayStr || 
        _isDateInRange(item.date, today)
      ).toList();

      setState(() {
        _todayLessons = todayItems;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки: $e';
        _isLoading = false;
      });
    }
  }

  bool _isDateInRange(String dateString, DateTime currentDate) {
    try {
      final parts = dateString.split('.');
      if (parts.length >= 3) {
        final date = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        return date.difference(currentDate).inDays == 0;
      }
    } catch (e) {
      // Если формат даты некорректен, возвращаем false
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Пары на ${DateFormat('EEEE, dd MMMM yyyy', 'ru_RU').format(DateTime.now())}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadTodaySchedule,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : _todayLessons.isEmpty
                  ? const Center(
                      child: Text(
                        'На сегодня пар нет',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _todayLessons.length,
                      itemBuilder: (context, index) {
                        final item = _todayLessons[index];
                        return _buildLessonCard(item, index);
                      },
                    ),
    );
  }

  Widget _buildLessonCard(ScheduleItem item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Номер пары и время
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.lessonDisplay.isNotEmpty 
                        ? item.lessonDisplay 
                        : item.time.split('–').first.trim(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  item.time,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Предмет
            Text(
              item.subject,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Преподаватель и аудитория
            Row(
              children: [
                if (item.teacher != null && item.teacher!.isNotEmpty)
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.teacher!,
                            style: const TextStyle(color: Colors.grey),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (item.room != null && item.room!.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.meeting_room, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Ауд. ${item.room}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            
            // Подгруппа (если есть)
            if (item.subgroup.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Chip(
                  label: Text(item.subgroup),
                  backgroundColor: Colors.amber[100],
                  padding: EdgeInsets.zero,
                ),
              ),
          ],
        ),
      ),
    );
  }
}