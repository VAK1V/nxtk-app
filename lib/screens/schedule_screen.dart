import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule_item.dart';
import '../services/schedule_service.dart';

class ScheduleScreen extends StatefulWidget {
  final String groupCode;
  
  const ScheduleScreen({
    super.key,
    required this.groupCode,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ScheduleService _scheduleService = ScheduleService();
  List<ScheduleItem> _scheduleItems = [];
  bool _isLoading = true;
  String? _error;
  String? _period;
  DateTime? _selectedDate;
  Map<String, List<ScheduleItem>> _groupedSchedule = {};

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await _scheduleService.getSchedule(
        groupCode: widget.groupCode,
      );
      
      final period = await _scheduleService.getCurrentPeriod(widget.groupCode);

      // Группировка элементов по датам
      Map<String, List<ScheduleItem>> grouped = {};
      for (var item in items) {
        if (!grouped.containsKey(item.date)) {
          grouped[item.date] = [];
        }
        grouped[item.date]!.add(item);
      }

      setState(() {
        _scheduleItems = items;
        _period = period;
        _groupedSchedule = grouped;
        _selectedDate = DateTime.now();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Расписание ${widget.groupCode}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSchedule,
          ),
        ],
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
                        onPressed: _loadSchedule,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : _scheduleItems.isEmpty
                  ? const Center(
                      child: Text('Расписание пусто'),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadSchedule,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Период
                          if (_period != null)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                _period!,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          
                          // Выбор дня недели
                          Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: _getWeekDayButtons(),
                            ),
                          ),
                          
                          // Таблица расписания
                          Expanded(
                            child: _selectedDate != null
                                ? _buildScheduleForSelectedDate()
                                : _buildCompleteSchedule(),
                          ),
                        ],
                      ),
                    ),
    );
  }

  List<Widget> _getWeekDayButtons() {
    List<Widget> buttons = [];
    
    // Получаем все уникальные даты и сортируем их
    var sortedDates = _groupedSchedule.keys.toList();
    sortedDates.sort((a, b) {
      var dateA = _parseDateString(a);
      var dateB = _parseDateString(b);
      return dateA.compareTo(dateB);
    });

    for (String dateStr in sortedDates) {
      DateTime date = _parseDateString(dateStr);
      bool isSelected = _selectedDate != null && 
          _isSameDate(date, _selectedDate!);
      
      buttons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(
              '${DateFormat('E', 'ru_RU').format(date)}\n${date.day}',
              style: TextStyle(
                fontSize: 12,
                color: isSelected 
                    ? Colors.white 
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            selected: isSelected,
            selectedColor: Theme.of(context).primaryColor,
            onSelected: (selected) {
              setState(() {
                _selectedDate = selected ? date : null;
              });
            },
          ),
        ),
      );
    }
    
    return buttons;
  }

  DateTime _parseDateString(String dateStr) {
    try {
      List<String> parts = dateStr.split('.');
      if (parts.length >= 3) {
        int day = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      // Возвращаем текущую дату в случае ошибки
      return DateTime.now();
    }
    return DateTime.now();
  }

  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  Widget _buildScheduleForSelectedDate() {
    // Находим дату в нужном формате
    String selectedDateStr = DateFormat('dd.MM.yyyy').format(_selectedDate!);
    List<ScheduleItem>? itemsForDate = _groupedSchedule[selectedDateStr];
    
    if (itemsForDate == null || itemsForDate.isEmpty) {
      itemsForDate = _findItemsByDate(_selectedDate!);
    }
    
    if (itemsForDate == null || itemsForDate.isEmpty) {
      return const Center(
        child: Text('На выбранный день расписание отсутствует'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: itemsForDate.length,
      itemBuilder: (context, index) {
        final item = itemsForDate[index];
        return _buildLessonCard(item, index);
      },
    );
  }

  List<ScheduleItem>? _findItemsByDate(DateTime date) {
    String targetDateStr = DateFormat('dd.MM.yyyy').format(date);
    return _scheduleItems.where((item) => 
      item.date == targetDateStr || _isSameDate(_parseDateString(item.date), date)
    ).toList();
  }

  Widget _buildCompleteSchedule() {
    // Получаем все уникальные даты и сортируем их
    var sortedDates = _groupedSchedule.keys.toList();
    sortedDates.sort((a, b) {
      var dateA = _parseDateString(a);
      var dateB = _parseDateString(b);
      return dateA.compareTo(dateB);
    });

    List<Widget> children = [];
    
    for (String dateStr in sortedDates) {
      DateTime date = _parseDateString(dateStr);
      List<ScheduleItem> itemsForDate = _groupedSchedule[dateStr] ?? [];
      
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            DateFormat('EEEE, dd MMMM yyyy', 'ru_RU').format(date),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      );
      
      for (int i = 0; i < itemsForDate.length; i++) {
        children.add(
          _buildLessonCard(itemsForDate[i], i)
        );
      }
    }
    
    return ListView(
      padding: EdgeInsets.zero,
      children: children,
    );
  }

  Widget _buildLessonCard(ScheduleItem item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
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
            
            // Дата
            Text(
              item.date,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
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