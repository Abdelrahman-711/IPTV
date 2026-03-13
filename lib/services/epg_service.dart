import 'package:xml/xml.dart' as xml;
import '../models/epg.dart';
import 'xtream_service.dart';

class EpgService {
  final XtreamService _xtreamService;
  Map<String, EpgChannel> _channels = {};
  DateTime? _lastFetch;
  static const Duration _refreshInterval = Duration(hours: 2);

  EpgService(this._xtreamService);

  bool get needsRefresh {
    if (_lastFetch == null) return true;
    return DateTime.now().difference(_lastFetch!) > _refreshInterval;
  }

  Future<void> loadEpg({bool force = false}) async {
    if (!force && !needsRefresh && _channels.isNotEmpty) return;

    try {
      final xmlData = await _xtreamService.getEpgXml();
      _parseEpgXml(xmlData);
      _lastFetch = DateTime.now();
    } catch (e) {
      if (_channels.isEmpty) {
        rethrow;
      }
      // Keep existing data if refresh fails
    }
  }

  void _parseEpgXml(String xmlData) {
    final document = xml.XmlDocument.parse(xmlData);
    final tv = document.findAllElements('tv').firstOrNull;
    if (tv == null) return;

    final channelsMap = <String, EpgChannel>{};

    // Parse channels
    for (final element in tv.findElements('channel')) {
      final id = element.getAttribute('id') ?? '';
      if (id.isEmpty) continue;

      final displayName = element.findElements('display-name').firstOrNull?.innerText ?? '';
      final icon = element.findElements('icon').firstOrNull?.getAttribute('src') ?? '';

      channelsMap[id] = EpgChannel(
        id: id,
        displayName: displayName,
        icon: icon,
        programs: [],
      );
    }

    // Parse programs
    final programsByChannel = <String, List<EpgProgram>>{};
    for (final element in tv.findElements('programme')) {
      final channelId = element.getAttribute('channel') ?? '';
      if (channelId.isEmpty) continue;

      final startStr = element.getAttribute('start') ?? '';
      final stopStr = element.getAttribute('stop') ?? '';
      final title = element.findElements('title').firstOrNull?.innerText ?? '';
      final desc = element.findElements('desc').firstOrNull?.innerText ?? '';
      final lang = element.findElements('title').firstOrNull?.getAttribute('lang') ?? '';

      final start = _parseEpgDate(startStr);
      final end = _parseEpgDate(stopStr);

      if (start != null && end != null) {
        final program = EpgProgram(
          channelId: channelId,
          title: title,
          description: desc,
          start: start,
          end: end,
          language: lang,
        );

        programsByChannel.putIfAbsent(channelId, () => []);
        programsByChannel[channelId]!.add(program);
      }
    }

    // Merge programs into channels
    for (final entry in programsByChannel.entries) {
      final channel = channelsMap[entry.key];
      if (channel != null) {
        entry.value.sort((a, b) => a.start.compareTo(b.start));
        channelsMap[entry.key] = EpgChannel(
          id: channel.id,
          displayName: channel.displayName,
          icon: channel.icon,
          programs: entry.value,
        );
      } else {
        channelsMap[entry.key] = EpgChannel(
          id: entry.key,
          programs: entry.value,
        );
      }
    }

    _channels = channelsMap;
  }

  DateTime? _parseEpgDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      // Format: 20210101120000 +0000
      final cleaned = dateStr.replaceAll(' ', '');
      if (cleaned.length < 14) return null;

      final year = int.parse(cleaned.substring(0, 4));
      final month = int.parse(cleaned.substring(4, 6));
      final day = int.parse(cleaned.substring(6, 8));
      final hour = int.parse(cleaned.substring(8, 10));
      final minute = int.parse(cleaned.substring(10, 12));
      final second = int.parse(cleaned.substring(12, 14));

      var dt = DateTime.utc(year, month, day, hour, minute, second);

      // Handle timezone offset
      if (cleaned.length >= 19) {
        final tzStr = cleaned.substring(14);
        final tzSign = tzStr.startsWith('+') ? 1 : -1;
        final tzHours = int.tryParse(tzStr.substring(1, 3)) ?? 0;
        final tzMinutes = int.tryParse(tzStr.substring(3, 5)) ?? 0;
        final offset = Duration(hours: tzHours, minutes: tzMinutes) * tzSign;
        dt = dt.subtract(offset);
      }

      return dt.toLocal();
    } catch (_) {
      return null;
    }
  }

  EpgChannel? getChannel(String channelId) => _channels[channelId];

  EpgProgram? getCurrentProgram(String channelId) {
    return _channels[channelId]?.currentProgram;
  }

  List<EpgProgram> getPrograms(String channelId, {DateTime? date}) {
    final channel = _channels[channelId];
    if (channel == null) return [];

    if (date != null) {
      return channel.programs.where((p) {
        return p.start.year == date.year &&
            p.start.month == date.month &&
            p.start.day == date.day;
      }).toList();
    }

    return channel.programs;
  }

  List<EpgProgram> getProgramsInRange(
    String channelId,
    DateTime start,
    DateTime end,
  ) {
    final channel = _channels[channelId];
    if (channel == null) return [];

    return channel.programs.where((p) {
      return p.end.isAfter(start) && p.start.isBefore(end);
    }).toList();
  }

  Map<String, EpgChannel> get allChannels => _channels;
}
