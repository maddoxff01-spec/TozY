#!/usr/bin/env bash
set -euo pipefail

# deploy_tozy_user_app.sh
# Usage:
#   ./deploy_tozy_user_app.sh [remote_url] [branch]
# Examples:
#   ./deploy_tozy_user_app.sh
#   ./deploy_tozy_user_app.sh git@github.com:maddoxff01-spec/TozY.git feature/tozy-tv-user-app
#
# If you don't provide remote_url, script will use: git@github.com:maddoxff01-spec/tozy-tv.git
# If that repo doesn't exist and gh CLI is available+logged in, script will offer to create it.

DEFAULT_OWNER="maddoxff01-spec"
DEFAULT_REPO="tozy-tv"
DEFAULT_REMOTE="git@github.com:${DEFAULT_OWNER}/${DEFAULT_REPO}.git"
DEFAULT_BRANCH="feature/tozy-tv-user-app"

REMOTE_URL="${1:-$DEFAULT_REMOTE}"
BRANCH="${2:-$DEFAULT_BRANCH}"

echo
echo "TozY TV: Creating project scaffold and pushing to Git remote."
echo "Remote: $REMOTE_URL"
echo "Branch: $BRANCH"
echo

# Check required commands
for cmd in git sed awk; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: Required command '$cmd' not found. Install it and re-run."
    exit 1
  fi
done

# Create directories
mkdir -p android ios lib/src/firebase lib/src/routes lib/src/ui/screens lib/src/ui/widgets lib/src/ui/theme lib/src/services lib/src/data lib/src/features/auth/view lib/src/features/auth lib/src/features/player/view lib/src/features/channels lib/src/models lib/src/di test assets/images assets/icons assets/fonts

# pubspec.yaml
cat > pubspec.yaml <<'YAML'
name: tozy_tv
description: TozY TV - Premium Professional IPTV Application (Starter)
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=2.18.0 <4.0.0"
  flutter: ">=3.0.0"

dependencies:
  flutter:
    sdk: flutter

  flutter_riverpod: any
  dio: any
  better_player: any
  firebase_core: any
  firebase_auth: any
  cloud_firestore: any
  firebase_storage: any
  firebase_analytics: any
  firebase_crashlytics: any
  firebase_remote_config: any
  firebase_messaging: any
  cached_network_image: any
  flutter_svg: any
  shimmer: any
  shared_preferences: any
  flutter_secure_storage: any
  google_mobile_ads: any
  google_sign_in: any
  xml: any
  in_app_purchase: any
  connectivity_plus: any
  intl: any
  url_launcher: any
  device_info_plus: any
  permission_handler: any
  collection: any
  flutter_local_notifications: any

dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito: any
  build_runner: any
  json_serializable: any
  flutter_lints: any
  integration_test:
    sdk: flutter

flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/
    - assets/animations/

  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
YAML

# README.md
cat > README.md <<'MD'
# TozY TV - Starter (User App)

This is the local scaffold for TozY TV — a premium IPTV application built with Flutter.

Files generated:
- pubspec.yaml
- lib/main.dart
- lib/src/...
- test/...

Important:
- Do NOT commit google-services.json or GoogleService-Info.plist to the repository.
- Replace placeholder assets with your own designs.
- Pin dependency versions and run `flutter pub get`.

Run:
1. Install Flutter SDK.
2. flutter pub get
3. flutter run

MD

# lib/main.dart
cat > lib/main.dart <<'DART'
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'src/firebase/firebase_options.dart';
import 'src/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: tozyFirebaseOptions);
  runApp(const ProviderScope(child: TozyApp()));
}
DART

# firebase options
cat > lib/src/firebase/firebase_options.dart <<'DART'
// lib/src/firebase/firebase_options.dart
import 'package:firebase_core/firebase_core.dart';

const FirebaseOptions tozyFirebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyCVOW-RDgWR7XUWQ7EmEiOi2TfvKyR-zGw',
  appId: '1:237905330930:web:5e303e6307d443f95f466b',
  messagingSenderId: '237905330930',
  projectId: 'tozy-tv',
  authDomain: 'tozy-tv.firebaseapp.com',
  databaseURL: 'https://tozy-tv-default-rtdb.firebaseio.com',
  storageBucket: 'tozy-tv.firebasestorage.app',
);
DART

# lib/src/app.dart
cat > lib/src/app.dart <<'DART'
// lib/src/app.dart
import 'package:flutter/material.dart';
import 'routes/app_routes.dart';
import 'ui/theme/app_theme.dart';
import 'ui/screens/splash_screen.dart';

class TozyApp extends StatefulWidget {
  const TozyApp({Key? key}) : super(key: key);

  @override
  State<TozyApp> createState() => _TozyAppState();
}

class _TozyAppState extends State<TozyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TozY TV',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
DART

# routes
cat > lib/src/routes/app_routes.dart <<'DART'
// lib/src/routes/app_routes.dart
import 'package:flutter/material.dart';
import '../ui/screens/splash_screen.dart';
import '../ui/screens/home_screen.dart';
import '../features/player/view/player_screen.dart';
import '../ui/screens/search_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String player = '/player';
  static const String search = '/search';

  static final Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    home: (context) => const HomeScreen(),
    player: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return PlayerScreen(streamUrl: args['url'] as String, title: args['title'] as String);
    },
    search: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      final channels = args != null && args['channels'] is List ? (args['channels'] as List).cast() : <dynamic>[];
      return SearchScreen(sourceChannels: channels as List);
    },
  };
}
DART

# theme
cat > lib/src/ui/theme/app_theme.dart <<'DART'
// lib/src/ui/theme/app_theme.dart
import 'dart:ui';
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF0EA5A4);
  static const Color background = Color(0xFF060708);
  static const Color glassTint = Colors.white12;

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.light),
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.dark),
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  static Widget glassContainer({
    required Widget child,
    double blur = 10,
    Color? tint,
    EdgeInsetsGeometry padding = const EdgeInsets.all(12),
    double borderRadius = 16,
  }) {
    final Color effectiveTint = tint ?? glassTint;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveTint,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: child,
        ),
      ),
    );
  }
}
DART

# splash screen
cat > lib/src/ui/screens/splash_screen.dart <<'DART'
// lib/src/ui/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _logoScale = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _animController.forward();

    Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF0F1724), Color(0xFF08101A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: Center(
          child: ScaleTransition(
            scale: _logoScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF7C3AED)]),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 12, offset: Offset(0, 6))],
                  ),
                  child: const Center(
                    child: Text('TozY', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Premium IPTV', style: TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
DART

# home screen
cat > lib/src/ui/screens/home_screen.dart <<'DART'
// lib/src/ui/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> bannerImages = [
    'https://via.placeholder.com/800x400.png?text=Banner+1',
    'https://via.placeholder.com/800x400.png?text=Banner+2',
    'https://via.placeholder.com/800x400.png?text=Banner+3',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('TozY TV'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle)),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            SizedBox(
              height: 180,
              child: PageView.builder(
                itemCount: bannerImages.length,
                controller: PageController(viewportFraction: 0.92),
                itemBuilder: (context, index) {
                  final url = bannerImages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: AppTheme.glassContainer(
                      borderRadius: 12,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          placeholder: (c, s) => Container(color: Colors.grey.shade800),
                          errorWidget: (c, s, e) => Container(color: Colors.grey.shade900, child: const Icon(Icons.error)),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            sectionTitle('Recently Added'),
            horizontalChannelList(),
            sectionTitle('Popular Channels'),
            horizontalChannelList(),
            sectionTitle('Sports'),
            horizontalChannelList(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600));
    );
  }

  Widget horizontalChannelList() {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 140,
            child: Column(
              children: [
                AppTheme.glassContainer(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 12,
                  child: CachedNetworkImage(
                    imageUrl: 'https://via.placeholder.com/300x180.png?text=Channel+${index + 1}',
                    height: 70,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Channel ${index + 1}', overflow: TextOverflow.ellipsis),
              ],
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemCount: 8,
      ),
    );
  }
}
DART

# search screen
cat > lib/src/ui/screens/search_screen.dart <<'DART'
// lib/src/ui/screens/search_screen.dart
import 'package:flutter/material.dart';
import '../../models/channel.dart';
import '../widgets/channel_card.dart';

class SearchScreen extends StatefulWidget {
  final List<Channel> sourceChannels;
  const SearchScreen({Key? key, required this.sourceChannels}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late List<Channel> _results;
  final TextEditingController _controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    _results = widget.sourceChannels;
    _controller.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _results = widget.sourceChannels);
      return;
    }
    setState(() {
      _results = widget.sourceChannels.where((c) {
        return c.title.toLowerCase().contains(q) || (c.category?.toLowerCase().contains(q) ?? false) || (c.country?.toLowerCase().contains(q) ?? false);
      }).toList();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: 'Search channels, categories...'),
          autofocus: true,
        ),
        actions: [
          IconButton(onPressed: () => _controller.clear(), icon: const Icon(Icons.close)),
        ],
      ),
      body: _results.isEmpty
          ? const Center(child: Text('No results'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.9, mainAxisSpacing: 12, crossAxisSpacing: 12),
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final channel = _results[index];
                return ChannelCard(
                  channel: channel,
                  onTap: () {
                    // open player - actual navigation should route to PlayerScreen
                  },
                );
              },
            ),
    );
  }
}
DART

# widget: channel_card
cat > lib/src/ui/widgets/channel_card.dart <<'DART'
// lib/src/ui/widgets/channel_card.dart
import 'package:flutter/material.dart';
import '../../models/channel.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChannelCard extends StatelessWidget {
  final Channel channel;
  final VoidCallback? onTap;
  const ChannelCard({Key? key, required this.channel, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 120,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade900,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: channel.logo != null && channel.logo!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: channel.logo!,
                      fit: BoxFit.cover,
                      placeholder: (c, s) => Container(color: Colors.grey.shade800),
                      errorWidget: (c, s, e) => Center(child: Text(channel.title[0])),
                    )
                  : Center(child: Text(channel.title, textAlign: TextAlign.center)),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 120,
            child: Text(channel.title, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
DART

# better player service
cat > lib/src/services/better_player_service.dart <<'DART'
// lib/src/services/better_player_service.dart
import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';

class BetterPlayerService {
  BetterPlayerController createController({
    required String url,
    BetterPlayerDataSourceType type = BetterPlayerDataSourceType.network,
    Map<String, String>? headers,
    bool enablePip = true,
    bool autoPlay = true,
    List<BetterPlayerSubtitlesSource>? subtitles,
    Map<String, String>? drmHeaders,
  }) {
    final configuration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
      autoPlay: autoPlay,
      allowedScreenSleep: false,
      handleLifecycle: true,
      fullScreenByDefault: false,
      controlsConfiguration: const BetterPlayerControlsConfiguration(
        showControls: true,
        enableSkips: true,
        enableFullscreen: true,
      ),
      placeholder: Container(color: Colors.black),
      bufferingConfiguration: const BetterPlayerBufferingConfiguration(),
      eventListener: _onPlayerEvent,
      autoDetectFullscreenDeviceOrientation: true,
      deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp],
      pipEnabled: enablePip,
    );

    final dataSource = BetterPlayerDataSource(
      type,
      url,
      headers: headers,
      subtitles: subtitles,
      drmHeaders: drmHeaders,
    );

    return BetterPlayerController(configuration, betterPlayerDataSource: dataSource);
  }

  void _onPlayerEvent(BetterPlayerEvent event) {
    # hook analytics or buffering metrics
  }
}
DART

# m3u parser
cat > lib/src/data/m3u_parser.dart <<'DART'
// lib/src/data/m3u_parser.dart
import 'dart:convert';

class M3uEntry {
  final String title;
  final String url;
  final Map<String, String> attrs;

  M3uEntry({required this.title, required this.url, required this.attrs});
}

class M3uParser {
  List<M3uEntry> parse(String content) {
    final lines = const LineSplitter().convert(content);
    final entries = <M3uEntry>[];
    String? lastInfoLine;

    for (var raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF')) {
        lastInfoLine = line;
      } else if (!line.startsWith('#')) {
        if (lastInfoLine != null) {
          final attrs = _parseExtInf(lastInfoLine);
          final title = attrs['tvg-name'] ?? attrs['title'] ?? _extractTitleFromExtInf(lastInfoLine);
          entries.add(M3uEntry(title: title ?? 'Unknown', url: line, attrs: attrs));
          lastInfoLine = null;
        } else {
          entries.add(M3uEntry(title: line, url: line, attrs: {}));
        }
      }
    }
    return entries;
  }

  Map<String, String> _parseExtInf(String extInf) {
    final attrs = <String, String>{};
    final regex = RegExp(r'([a-zA-Z0-9\-\_]+)="([^"]*)"');
    for (final m in regex.allMatches(extInf)) {
      attrs[m.group(1)!] = m.group(2)!;
    }

    final commaIndex = extInf.indexOf(',');
    if (commaIndex >= 0 && commaIndex < extInf.length - 1) {
      attrs['title'] = extInf.substring(commaIndex + 1).trim();
    }
    return attrs;
  }

  String? _extractTitleFromExtInf(String extInf) {
    final commaIndex = extInf.indexOf(',');
    if (commaIndex >= 0 && commaIndex < extInf.length - 1) {
      return extInf.substring(commaIndex + 1).trim();
    }
    return null;
  }
}
DART

# models/channel.dart
cat > lib/src/models/channel.dart <<'DART'
// lib/src/models/channel.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Channel {
  final String id;
  final String title;
  final String streamUrl;
  final String? logo;
  final String? category;
  final String? country;
  final bool isHd;
  final int? number;
  final Map<String, dynamic>? metadata;

  Channel({
    required this.id,
    required this.title,
    required this.streamUrl,
    this.logo,
    this.category,
    this.country,
    this.isHd = false,
    this.number,
    this.metadata,
  });

  factory Channel.fromMap(Map<String, dynamic> map, String id) {
    return Channel(
      id: id,
      title: map['title'] as String? ?? 'Unknown',
      streamUrl: map['streamUrl'] as String? ?? '',
      logo: map['logo'] as String?,
      category: map['category'] as String?,
      country: map['country'] as String?,
      isHd: map['isHd'] as bool? ?? false,
      number: (map['number'] is int) ? map['number'] as int : (map['number'] != null ? int.tryParse('${map['number']}') : null),
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'streamUrl': streamUrl,
      'logo': logo,
      'category': category,
      'country': country,
      'isHd': isHd,
      'number': number,
      'metadata': metadata,
    };
  }

  factory Channel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Channel.fromMap(data, doc.id);
  }

  Channel copyWith({
    String? id,
    String? title,
    String? streamUrl,
    String? logo,
    String? category,
    String? country,
    bool? isHd,
    int? number,
    Map<String, dynamic>? metadata,
  }) {
    return Channel(
      id: id ?? this.id,
      title: title ?? this.title,
      streamUrl: streamUrl ?? this.streamUrl,
      logo: logo ?? this.logo,
      category: category ?? this.category,
      country: country ?? this.country,
      isHd: isHd ?? this.isHd,
      number: number ?? this.number,
      metadata: metadata ?? this.metadata,
    );
  }
}
DART

# di/providers.dart
cat > lib/src/di/providers.dart <<'DART'
// lib/src/di/providers.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_repository.dart';
import '../services/better_player_service.dart';
import '../data/json_api.dart';
import '../data/xtream_api.dart';
import '../features/channels/channels_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Dio provider
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    responseType: ResponseType.json,
  ));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    return handler.next(options);
  }, onError: (e, handler) {
    return handler.next(e);
  }));
  return dio;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

final betterPlayerServiceProvider = Provider<BetterPlayerService>((ref) {
  return BetterPlayerService();
});

final jsonApiProvider = Provider<JsonApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return JsonApiClient(dio);
});

final xtreamApiProvider = Provider<XtremeApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return XtremeApiClient(dio);
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final channelsRepositoryProvider = Provider<ChannelsRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return ChannelsRepository(firestore);
});
DART

# features/auth (repo/state/viewmodel/view)
cat > lib/src/features/auth/auth_repository.dart <<'DART'
// lib/src/features/auth/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  AuthRepository(this._auth);

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return cred;
  }

  Future<UserCredential> registerWithEmail(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return cred;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserCredential> signInAnonymously() async {
    return await _auth.signInAnonymously();
  }

  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) throw Exception('Google sign in aborted');
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(idToken: googleAuth.idToken, accessToken: googleAuth.accessToken);
    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut().catchError((_) {});
    await _auth.signOut();
  }
}
DART

cat > lib/src/features/auth/auth_state.dart <<'DART'
// lib/src/features/auth/auth_state.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_repository.dart';

final firebaseAuthStateProvider = StreamProvider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges();
});

final currentUserProvider = Provider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.currentUser;
});
DART

cat > lib/src/features/auth/auth_viewmodel.dart <<'DART'
// lib/src/features/auth/auth_viewmodel.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_repository.dart';

final authViewModelProvider = Provider<AuthViewModel>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthViewModel(repo);
});

class AuthViewModel {
  final AuthRepository _repo;
  AuthViewModel(this._repo);

  Future<void> signInWithEmail(String email, String password) async {
    await _repo.signInWithEmail(email, password);
  }

  Future<void> registerWithEmail(String email, String password) async {
    await _repo.registerWithEmail(email, password);
  }

  Future<void> sendPasswordReset(String email) async {
    await _repo.sendPasswordReset(email);
  }

  Future<void> signInAnonymously() async {
    await _repo.signInAnonymously();
  }

  Future<void> signInWithGoogle() async {
    await _repo.signInWithGoogle();
  }

  Future<void> signOut() async {
    await _repo.signOut();
  }
}
DART

cat > lib/src/features/auth/view/login_screen.dart <<'DART'
// lib/src/features/auth/view/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth_viewmodel.dart';
import '../../auth/auth_state.dart';
import '../../../routes/app_routes.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref.read(authViewModelProvider).signInWithEmail(_email.text.trim(), _password.text.trim());
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _loading = true);
    try {
      await ref.read(authViewModelProvider).signInWithGoogle();
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _guest() async {
    setState(() => _loading = true);
    try {
      await ref.read(authViewModelProvider).signInAnonymously();
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(firebaseAuthStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: authState.when(
        data: (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: _password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 16),
              if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
              ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const CircularProgressIndicator() : const Text('Login')),
              TextButton(onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login, arguments: {'mode': 'register'}), child: const Text('Register')),
              TextButton(onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login, arguments: {'mode': 'forgot'}), child: const Text('Forgot Password')),
              const Divider(),
              ElevatedButton.icon(onPressed: _googleSignIn, icon: const Icon(Icons.login), label: const Text('Sign in with Google')),
              TextButton(onPressed: _guest, child: const Text('Continue as Guest')),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Auth error: $e')),
      ),
    );
  }
}
DART

# player screen
cat > lib/src/features/player/view/player_screen.dart <<'DART'
// lib/src/features/player/view/player_screen.dart
import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import '../../../services/better_player_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _playerControllerProvider = Provider.family<BetterPlayerController, String>((ref, url) {
  final service = ref.watch(betterPlayerServiceProvider);
  return service.createController(url: url);
});

class PlayerScreen extends ConsumerStatefulWidget {
  final String streamUrl;
  final String title;
  const PlayerScreen({Key? key, required this.streamUrl, required this.title}) : super(key: key);

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late BetterPlayerController _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = ref.read(_playerControllerProvider(widget.streamUrl));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showQualitySelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: const Text('Auto'), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('Low (360p)'), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('Medium (720p)'), onTap: () => Navigator.pop(context)),
            ListTile(title: const Text('High (1080p)'), onTap: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(onPressed: _showQualitySelector, icon: const Icon(Icons.high_quality)),
        ],
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: BetterPlayer(controller: _controller),
          ),
          Expanded(
            child: Center(
              child: Text('Channel: ${widget.title}', style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
DART

# channels repo
cat > lib/src/features/channels/channels_repository.dart <<'DART'
// lib/src/features/channels/channels_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/channel.dart';

class ChannelsRepository {
  final FirebaseFirestore _firestore;
  ChannelsRepository(this._firestore);

  CollectionReference get _channelsRef => _firestore.collection('channels');

  Stream<List<Channel>> watchAllChannels() {
    return _channelsRef.orderBy('number', descending: false).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Channel.fromDocument(doc)).toList();
    });
  }

  Future<void> addChannel(Channel channel) async {
    await _channelsRef.add(channel.toMap());
  }

  Future<void> updateChannel(Channel channel) async {
    await _channelsRef.doc(channel.id).update(channel.toMap());
  }

  Future<void> deleteChannel(String id) async {
    await _channelsRef.doc(id).delete();
  }

  Future<Channel?> getChannelById(String id) async {
    final doc = await _channelsRef.doc(id).get();
    if (!doc.exists) return null;
    return Channel.fromDocument(doc);
  }
}
DART

# tests
cat > test/m3u_parser_test.dart <<'DART'
// test/m3u_parser_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tozy_tv/src/data/m3u_parser.dart';

void main() {
  test('M3U parser extracts entries', () {
    const m3u = '''
#EXTM3U
#EXTINF:-1 tvg-id="1" tvg-name="Channel One" tvg-logo="http://logo/1.png",Channel One
http://stream/one.m3u8
#EXTINF:-1 tvg-id="2" tvg-name="Channel Two",Channel Two
http://stream/two.m3u8
''';

    final parser = M3uParser();
    final entries = parser.parse(m3u);
    expect(entries.length, 2);
    expect(entries[0].title, 'Channel One');
    expect(entries[0].url, 'http://stream/one.m3u8');
    expect(entries[1].title, 'Channel Two');
  });
}
DART

cat > test/channel_model_test.dart <<'DART'
// test/channel_model_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tozy_tv/src/models/channel.dart';

void main() {
  test('Channel model toMap/fromMap roundtrip', () {
    final c = Channel(
      id: 'abc',
      title: 'My Channel',
      streamUrl: 'http://stream.m3u8',
      logo: 'http://logo.png',
      category: 'News',
      country: 'BD',
      isHd: true,
      number: 10,
      metadata: {'tvg-id': 'ch-10'},
    );

    final map = c.toMap();
    final c2 = Channel.fromMap(map, 'abc2');
    expect(c2.title, 'My Channel');
    expect(c2.streamUrl, 'http://stream.m3u8');
    expect(c2.metadata?['tvg-id'], 'ch-10');
  });
}
DART

# native placeholders
cat > android/README.md <<'TXT'
Android platform folder placeholder.
Add Android native config (keystore, google-services.json) manually.
TXT

cat > ios/README.md <<'TXT'
iOS platform folder placeholder.
Add iOS native config (GoogleService-Info.plist) manually.
TXT

# POST_SETUP
cat > POST_SETUP.txt <<'TXT'
POST-SETUP INSTRUCTIONS
1) Install Flutter SDK if not already
2) Run:
   flutter pub get

3) Add Firebase native config files (do NOT commit them to VCS):
   - android: android/app/google-services.json
   - ios: ios/Runner/GoogleService-Info.plist

4) To run locally:
   flutter run

5) To initialize git and push (script will try to do it automatically):
   git init
   git add .
   git commit -m "chore: initial TozY TV user-app scaffold (Parts 1-3)"
   git branch -M $BRANCH
   git remote add origin $REMOTE_URL
   git push -u origin $BRANCH

6) CI and secrets:
   - Do not store google-services.json or GoogleService-Info.plist in the repo.
   - Use CI secrets for keystore passwords and service account keys.
TXT

echo "Project files created."

# Git initialization and push
if [ -d ".git" ]; then
  echo ".git exists — skipping git init."
else
  echo "Initializing git..."
  git init
fi

echo "Creating branch $BRANCH..."
git checkout -b "$BRANCH" || git checkout "$BRANCH"

echo "Staging files..."
git add .

echo "Committing..."
git commit -m "chore: initial TozY TV user-app scaffold (Parts 1-3)" || echo "Nothing to commit or commit failed."

# Add remote if not exists
if git remote | grep -q origin; then
  echo "Remote 'origin' already exists. Skipping remote add."
else
  echo "Adding remote origin $REMOTE_URL"
  git remote add origin "$REMOTE_URL"
fi

echo "Attempting to push to remote..."
set +e
git push -u origin "$BRANCH"
PUSH_EXIT=$?
set -e

if [ $PUSH_EXIT -eq 0 ]; then
  echo "Push successful."
  echo "Done. Your scaffold is on branch $BRANCH at $REMOTE_URL"
  exit 0
else
  echo
  echo "Push failed (exit code $PUSH_EXIT). Common causes:"
  echo " - Remote repo doesn't exist"
  echo " - Authentication failure (SSH key / HTTPS PAT missing)"
  echo
  # If gh CLI exists, offer to create repo
  if command -v gh >/dev/null 2>&1; then
    echo "gh CLI detected. Trying to create repository $DEFAULT_OWNER/$DEFAULT_REPO (if it doesn't exist)."
    read -p "Create repo using gh? (y/N) " CREATE_REPO
    if [ "${CREATE_REPO:-N}" = "y" ] || [ "${CREATE_REPO:-N}" = "Y" ]; then
      gh repo create "${DEFAULT_OWNER}/${DEFAULT_REPO}" --public --confirm || echo "gh repo create failed or repo exists."
      echo "Retrying git push..."
      git push -u origin "$BRANCH" || {
        echo "Push still failed. Please configure authentication (SSH keys or HTTPS PAT) and run:";
        echo "  git remote set-url origin $REMOTE_URL";
        echo "  git push -u origin $BRANCH";
        exit 2;
      }
      echo "Push successful after creating repo."
      exit 0
    fi
  fi

  echo "To fix manually:"
  echo "1) Ensure remote repo exists on GitHub: $REMOTE_URL"
  echo "   - Create it via GitHub web UI or: gh repo create ${DEFAULT_OWNER}/${DEFAULT_REPO}"
  echo "2) Ensure authentication is configured on this device (SSH key or HTTPS with PAT)."
  echo "3) Then run these commands in this folder:"
  echo "   git remote set-url origin $REMOTE_URL"
  echo "   git push -u origin $BRANCH"
  exit 2
fi
