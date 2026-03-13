class Channel {
  final int streamId;
  final String name;
  final String streamIcon;
  final String epgChannelId;
  final int categoryId;
  final String categoryName;
  final int containerExtension;
  final String streamType;
  final int? tvArchive;
  final int? tvArchiveDuration;
  final int added;
  final int isAdult;
  final int num;
  final String? customSid;
  final String? directSource;

  Channel({
    required this.streamId,
    required this.name,
    this.streamIcon = '',
    this.epgChannelId = '',
    required this.categoryId,
    this.categoryName = '',
    this.containerExtension = 0,
    this.streamType = 'live',
    this.tvArchive,
    this.tvArchiveDuration,
    this.added = 0,
    this.isAdult = 0,
    this.num = 0,
    this.customSid,
    this.directSource,
  });

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      streamId: _parseInt(json['stream_id']),
      name: (json['name'] as String?) ?? '',
      streamIcon: (json['stream_icon'] as String?) ?? '',
      epgChannelId: (json['epg_channel_id'] as String?) ?? '',
      categoryId: _parseInt(json['category_id']),
      categoryName: (json['category_name'] as String?) ?? '',
      containerExtension: _parseInt(json['container_extension']),
      streamType: (json['stream_type'] as String?) ?? 'live',
      tvArchive: json['tv_archive'] != null ? _parseInt(json['tv_archive']) : null,
      tvArchiveDuration: json['tv_archive_duration'] != null
          ? _parseInt(json['tv_archive_duration'])
          : null,
      added: _parseInt(json['added']),
      isAdult: _parseInt(json['is_adult']),
      num: _parseInt(json['num']),
      customSid: json['custom_sid'] as String?,
      directSource: json['direct_source'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stream_id': streamId,
      'name': name,
      'stream_icon': streamIcon,
      'epg_channel_id': epgChannelId,
      'category_id': categoryId,
      'category_name': categoryName,
      'container_extension': containerExtension,
      'stream_type': streamType,
      'tv_archive': tvArchive,
      'tv_archive_duration': tvArchiveDuration,
      'added': added,
      'is_adult': isAdult,
      'num': num,
      'custom_sid': customSid,
      'direct_source': directSource,
    };
  }

  String getStreamUrl(String serverUrl, String username, String password) {
    return '$serverUrl/live/$username/$password/$streamId.ts';
  }

  String getHlsStreamUrl(String serverUrl, String username, String password) {
    return '$serverUrl/live/$username/$password/$streamId.m3u8';
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }
}
