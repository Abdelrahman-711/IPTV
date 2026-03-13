class ServerInfo {
  final String url;
  final String port;
  final String httpsPort;
  final String serverProtocol;
  final String rtmpPort;
  final String timezone;
  final int timestampNow;
  final String timeNow;

  ServerInfo({
    this.url = '',
    this.port = '',
    this.httpsPort = '',
    this.serverProtocol = 'http',
    this.rtmpPort = '',
    this.timezone = '',
    this.timestampNow = 0,
    this.timeNow = '',
  });

  factory ServerInfo.fromJson(Map<String, dynamic> json) {
    return ServerInfo(
      url: (json['url'] as String?) ?? '',
      port: (json['port']?.toString()) ?? '',
      httpsPort: (json['https_port']?.toString()) ?? '',
      serverProtocol: (json['server_protocol'] as String?) ?? 'http',
      rtmpPort: (json['rtmp_port']?.toString()) ?? '',
      timezone: (json['timezone'] as String?) ?? '',
      timestampNow: _parseInt(json['timestamp_now']),
      timeNow: (json['time_now'] as String?) ?? '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class UserInfo {
  final String username;
  final String password;
  final String message;
  final int auth;
  final String status;
  final String expDate;
  final String isTrial;
  final String activeCons;
  final String createdAt;
  final String maxConnections;
  final List<String> allowedOutputFormats;

  UserInfo({
    this.username = '',
    this.password = '',
    this.message = '',
    this.auth = 0,
    this.status = '',
    this.expDate = '',
    this.isTrial = '0',
    this.activeCons = '0',
    this.createdAt = '',
    this.maxConnections = '1',
    this.allowedOutputFormats = const [],
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      username: (json['username'] as String?) ?? '',
      password: (json['password'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      auth: _parseInt(json['auth']),
      status: (json['status'] as String?) ?? '',
      expDate: (json['exp_date']?.toString()) ?? '',
      isTrial: (json['is_trial']?.toString()) ?? '0',
      activeCons: (json['active_cons']?.toString()) ?? '0',
      createdAt: (json['created_at']?.toString()) ?? '',
      maxConnections: (json['max_connections']?.toString()) ?? '1',
      allowedOutputFormats: _parseFormats(json['allowed_output_formats']),
    );
  }

  bool get isActive => status == 'Active';

  bool get isExpired {
    if (expDate.isEmpty) return false;
    try {
      final expTimestamp = int.parse(expDate);
      final expDateTime = DateTime.fromMillisecondsSinceEpoch(expTimestamp * 1000);
      return DateTime.now().isAfter(expDateTime);
    } catch (_) {
      return false;
    }
  }

  String get expirationDate {
    if (expDate.isEmpty) return 'N/A';
    try {
      final expTimestamp = int.parse(expDate);
      final dt = DateTime.fromMillisecondsSinceEpoch(expTimestamp * 1000);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return expDate;
    }
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static List<String> _parseFormats(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }
}

class AuthResponse {
  final UserInfo userInfo;
  final ServerInfo serverInfo;

  AuthResponse({
    required this.userInfo,
    required this.serverInfo,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      userInfo: UserInfo.fromJson(json['user_info'] as Map<String, dynamic>? ?? {}),
      serverInfo: ServerInfo.fromJson(json['server_info'] as Map<String, dynamic>? ?? {}),
    );
  }

  bool get isAuthenticated => userInfo.auth == 1;
}
