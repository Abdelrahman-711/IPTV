# IPTV Stream

A production-ready IPTV streaming application built with Flutter, supporting Android (phones, tablets, Android TV), iOS (iPhone, iPad), and Fire TV. The app uses the Xtream Codes API format for authentication and content delivery, featuring a Netflix-style dark-themed UI.

## Features

### Core Streaming
- **Live TV** - Categories, channel logos, fast switching, favorites, filtering, EPG integration
- **Video on Demand (Movies)** - Categories, posters, descriptions, runtime/rating/year, resume playback
- **Series** - Categories, posters, seasons, episodes, episode progress tracking
- **EPG (Electronic Program Guide)** - Grid-style TV guide, current/upcoming programs, descriptions, timeline

### Discovery & Organization
- **Global Search** - Search across channels, movies, and series with instant results
- **Favorites** - Save favorite channels, movies, and series
- **Continue Watching** - Resume playback where you stopped
- **Watch History** - Track recently watched content

### Video Player
- HLS streaming (m3u8) and MPEG-TS support
- Adaptive bitrate streaming with hardware decoding
- Fullscreen playback with playback speed control
- Auto-retry on stream failure (up to 3 attempts)
- Wakelock to prevent screen sleep
- Progress tracking for VOD content

### Smart TV Support
- Android TV Leanback launcher integration
- Fire TV compatibility
- D-pad / remote navigation with focus indicators
- Focus-aware widgets with scale animations
- Large UI elements optimized for 10-foot experience

### Security & Settings
- Encrypted credential storage (flutter_secure_storage)
- Parental controls with PIN lock
- Remember me / auto-login
- HTTPS support with cleartext fallback for IPTV servers

### UI/UX
- Netflix-style dark theme
- Hero banner with auto-scroll
- Horizontal content rows
- Content cards with poster, title overlay, shimmer loading
- Pull-to-refresh on home screen
- Responsive grid layouts (3-6 columns based on screen width)

## Architecture

```
lib/
├── main.dart                    # App entry point, splash screen, providers
├── models/                      # Data models
│   ├── channel.dart             # Live TV channel model
│   ├── category.dart            # Content category model
│   ├── vod.dart                 # VOD/Movie models (VodStream, VodInfo)
│   ├── series.dart              # Series models (SeriesStream, Season, Episode)
│   ├── epg.dart                 # EPG program model
│   ├── user_data.dart           # User/auth response models
│   └── watch_history.dart       # Watch history & favorites models
├── services/                    # Business logic & API
│   ├── xtream_service.dart      # Xtream Codes API client
│   ├── auth_service.dart        # Authentication & secure storage
│   ├── database_service.dart    # SQLite local database
│   └── epg_service.dart         # EPG XML parser & cache
├── providers/                   # State management (Provider pattern)
│   ├── auth_provider.dart       # Authentication state
│   └── iptv_provider.dart       # Content state (channels, VOD, series, etc.)
├── screens/                     # UI screens
│   ├── login/                   # Login screen
│   ├── home/                    # Home & main navigation
│   ├── live_tv/                 # Live TV channel list
│   ├── vod/                     # Movies list & detail
│   ├── series/                  # Series list & detail
│   ├── player/                  # Video player
│   ├── search/                  # Global search
│   ├── favorites/               # Favorites & watch history
│   ├── epg/                     # TV Guide grid
│   └── settings/                # Settings & parental controls
├── widgets/                     # Reusable widgets
│   ├── content_card.dart        # Movie/series poster card
│   ├── content_row.dart         # Horizontal scrolling row
│   ├── hero_banner.dart         # Auto-scrolling hero banner
│   ├── category_chips.dart      # Category filter chips
│   ├── channel_tile.dart        # Channel list tile
│   ├── loading_indicator.dart   # Loading, empty, error states
│   ├── pin_dialog.dart          # PIN entry dialog
│   └── tv_focus_wrapper.dart    # TV remote focus management
└── utils/                       # Utilities
    ├── constants.dart           # Theme, colors, app constants
    └── helpers.dart             # Formatting & validation helpers
```

## Prerequisites

- Flutter SDK 3.22+ (with Dart 3.4+)
- Android Studio or Xcode for platform builds
- An IPTV subscription with Xtream Codes API support

## Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Abdelrahman-711/IPTV.git
   cd IPTV
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run on a device/emulator**
   ```bash
   # Android phone/tablet
   flutter run

   # iOS
   flutter run -d ios

   # Android TV / Fire TV (connect via adb)
   flutter run -d <device-id>
   ```

## Building

### Android (APK)
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
flutter build ios --release
# Then archive in Xcode for App Store submission
```

### Android TV / Fire TV
The same Android APK works on Android TV and Fire TV. The AndroidManifest.xml includes:
- `android.software.leanback` feature (not required, so it works on both)
- `android.intent.category.LEANBACK_LAUNCHER` intent filter
- Touchscreen not required

To sideload on Fire TV:
```bash
adb connect <fire-tv-ip>:5555
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Configuration

### Login Credentials
The app requires three fields to connect to an IPTV service:

| Field | Example |
|-------|---------|
| Server URL | `http://iptvprovider.com:8080` |
| Username | `demo_user` |
| Password | `demo_pass` |

The app automatically constructs Xtream Codes API calls:
- Auth: `{URL}/player_api.php?username={USER}&password={PASS}`
- Live: `{URL}/player_api.php?username={USER}&password={PASS}&action=get_live_streams`
- VOD: `{URL}/player_api.php?username={USER}&password={PASS}&action=get_vod_streams`
- Series: `{URL}/player_api.php?username={USER}&password={PASS}&action=get_series`
- EPG: `{URL}/xmltv.php?username={USER}&password={PASS}`

## Dependencies

| Package | Purpose |
|---------|---------|
| provider | State management |
| http | HTTP client for API calls |
| sqflite | SQLite local database |
| flutter_secure_storage | Encrypted credential storage |
| video_player | Cross-platform video playback |
| chewie | Video player UI controls |
| cached_network_image | Image caching with placeholders |
| shimmer | Loading skeleton animations |
| xml | EPG XML parsing |
| wakelock_plus | Prevent screen sleep during playback |
| path | File path utilities |
| crypto | Hashing utilities |
| intl | Date/time formatting |
| share_plus | Content sharing |
| connectivity_plus | Network state detection |
| url_launcher | External URL handling |
| package_info_plus | App version info |
| uuid | Unique ID generation |

## Error Handling

The app handles all common error scenarios:
- Invalid login credentials with clear error messages
- Expired subscriptions (detected from API response)
- Offline server / network failures with retry options
- Stream timeout with auto-retry (up to 3 attempts)
- Empty content categories with helpful empty states
- Missing logos/posters with fallback icons
- Broken image URLs with error placeholders

## Maintenance

### Updating Dependencies
```bash
flutter pub upgrade
flutter pub outdated  # Check for major version updates
```

### Code Analysis
```bash
flutter analyze
```

### Running Tests
```bash
flutter test
```

## License

This project is private and proprietary.
