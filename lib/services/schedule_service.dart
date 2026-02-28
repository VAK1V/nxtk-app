import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/schedule_item.dart';

class ScheduleService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Получить расписание для группы
  Future<List<ScheduleItem>> getSchedule({
    required String groupCode,
    String? dayFilter,
  }) async {
    try {
      var query = _client
          .from('schedule_items')
          .select()
          .eq('group_code', groupCode)
          .order('parsed_at', ascending: false)
          .limit(200);

      final response = await query;

      if (response.isEmpty) {
        return [];
      }

      // Фильтрация по дню недели (если указан)
      List<dynamic> data = response;
      if (dayFilter != null && dayFilter.isNotEmpty) {
        data = response
            .where((item) => item['day'].toString().startsWith(dayFilter))
            .toList();
      }

      final items = data
          .map((item) => ScheduleItem.fromJson(item))
          .toList();

      // Сортировка по номеру пары
      items.sort((a, b) {
        final aNum = a.lessonNumber ?? 99;
        final bNum = b.lessonNumber ?? 99;
        return aNum.compareTo(bNum);
      });

      return items;
    } catch (e) {
      print('❌ Ошибка получения расписания: $e');
      return [];
    }
  }

  /// Получить текущий период
  Future<String?> getCurrentPeriod(String groupCode) async {
    try {
      final response = await _client
          .from('schedule_items')
          .select('period')
          .eq('group_code', groupCode)
          .order('parsed_at', ascending: false)
          .limit(1)
          .maybeSingle();

      return response?['period'];
    } catch (e) {
      print('❌ Ошибка периода: $e');
      return null;
    }
  }
}