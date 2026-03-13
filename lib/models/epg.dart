class EpgProgram {
  final String channelId;
  final String title;
  final String description;
  final DateTime start;
  final DateTime end;
  final String language;

  EpgProgram({
    required this.channelId,
    required this.title,
    this.description = '',
    required this.start,
    required this.end,
    this.language = '',
  });

  bool get isCurrentlyAiring {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(end);
  }

  bool get isUpcoming {
    return DateTime.now().isBefore(start);
  }

  bool get isPast {
    return DateTime.now().isAfter(end);
  }

  double get progress {
    final now = DateTime.now();
    if (now.isBefore(start)) return 0.0;
    if (now.isAfter(end)) return 1.0;
    final total = end.difference(start).inSeconds;
    final elapsed = now.difference(start).inSeconds;
    if (total <= 0) return 0.0;
    return elapsed / total;
  }

  Duration get duration => end.difference(start);

  String get formattedTime {
    return '${_formatTime(start)} - ${_formatTime(end)}';
  }

  static String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class EpgChannel {
  final String id;
  final String displayName;
  final String icon;
  final List<EpgProgram> programs;

  EpgChannel({
    required this.id,
    this.displayName = '',
    this.icon = '',
    this.programs = const [],
  });

  EpgProgram? get currentProgram {
    try {
      return programs.firstWhere((p) => p.isCurrentlyAiring);
    } catch (_) {
      return null;
    }
  }

  List<EpgProgram> get upcomingPrograms {
    return programs.where((p) => p.isUpcoming).toList();
  }
}
