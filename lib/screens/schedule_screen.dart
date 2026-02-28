import 'package:flutter/material.dart';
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

      setState(() {
        _scheduleItems = items;
        _period = period;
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
                          
                          // Таблица расписания
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _scheduleItems.length,
                              itemBuilder: (context, index) {
                                final item = _scheduleItems[index];
                                return _buildLessonCard(item, index);
                              },
                            ),
                          ),
                        ],
                      ),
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