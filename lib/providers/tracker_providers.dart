import 'dart:async';
import 'dart:collection';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../models/tracker_models.dart';
import '../models/trip_history_model.dart';
import '../services/background_tracking_service.dart';
import '../src/core/services/location_service.dart';
import '../src/core/services/websocket_service.dart';
import '../src/core/constants.dart';
import '../utils/trail_backtracker.dart';
import '../l10n/app_strings.dart';
import 'history_providers.dart';

export 'history_providers.dart';
export 'convoy_providers.dart';
export '../l10n/app_strings.dart';

// --- Shared Prefs ---
final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

// --- Settings ---
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return AppSettings(
      serverUrl: prefs.getString('serverUrl') ?? 'wss://live-tracker-backend.onrender.com',
      userName: prefs.getString('userName') ?? '',
      isDarkMode: prefs.getBool('isDarkMode') ?? true,
      highAccuracyGps: prefs.getBool('highAccuracyGps') ?? true,
      backgroundService: prefs.getBool('backgroundService') ?? true,
      googleMapsApiKey: prefs.getString('googleMapsApiKey') ?? '',
      cartoApiKey: prefs.getString('cartoApiKey') ?? '',
      soundAlertsEnabled: prefs.getBool('soundAlertsEnabled') ?? true,
      hapticAlertsEnabled: prefs.getBool('hapticAlertsEnabled') ?? true,
      smartAutoPause: prefs.getBool('smartAutoPause') ?? true,
      lowBandwidthMode: prefs.getBool('lowBandwidthMode') ?? false,
      hazardProximityAlert: prefs.getBool('hazardProximityAlert') ?? true,
      enableGlassBlur: prefs.getBool('enableGlassBlur') ?? false,
      language: AppLanguage.values.firstWhere(
        (l) => l.name == prefs.getString('language'),
        orElse: () => AppLanguage.id,
      ),
    );
  }
  void updateSettings(AppSettings s) {
    state = s;
    final prefs = ref.read(sharedPrefsProvider);
    prefs.setString('serverUrl', s.serverUrl);
    prefs.setString('userName', s.userName);
    prefs.setBool('isDarkMode', s.isDarkMode);
    prefs.setBool('highAccuracyGps', s.highAccuracyGps);
    prefs.setBool('backgroundService', s.backgroundService);
    prefs.setString('googleMapsApiKey', s.googleMapsApiKey);
    prefs.setString('cartoApiKey', s.cartoApiKey);
    prefs.setBool('soundAlertsEnabled', s.soundAlertsEnabled);
    prefs.setBool('hapticAlertsEnabled', s.hapticAlertsEnabled);
    prefs.setBool('smartAutoPause', s.smartAutoPause);
    prefs.setBool('lowBandwidthMode', s.lowBandwidthMode);
    prefs.setBool('hazardProximityAlert', s.hazardProximityAlert);
    prefs.setBool('enableGlassBlur', s.enableGlassBlur);
    prefs.setString('language', s.language.name);
  }
}
final appSettingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(appSettingsProvider.select((s) => s.language));
  return AppStrings(lang);
});

// --- Map Styles ---
List<MapStyleOption> getAvailableMapStyles([String googleApiKey = '', String cartoApiKey = '']) {
  final styles = <MapStyleOption>[
    // 1. Default Watermark-Free Esri Dark Canvas
    const MapStyleOption(
      id: 'dark',
      name: 'Midnight Dark (Esri Canvas)',
      urlTemplate: MapTileUrls.esriDarkCanvas,
      subdomains: [],
      attribution: 'Esri, HERE, Garmin, OpenStreetMap',
    ),
    // 2. OpenStreetMap Standard
    const MapStyleOption(
      id: 'osm',
      name: 'OSM Standard (OpenStreetMap)',
      urlTemplate: MapTileUrls.osmStandard,
      subdomains: [],
      attribution: 'OpenStreetMap contributors',
    ),
    // 3. Clean Light Esri Canvas
    const MapStyleOption(
      id: 'light',
      name: 'Clean Light (Esri Canvas)',
      urlTemplate: MapTileUrls.esriLightCanvas,
      subdomains: [],
      attribution: 'Esri, HERE, Garmin, OpenStreetMap',
    ),
    // 4. Free Satellite Aerial Imagery
    const MapStyleOption(
      id: 'satellite',
      name: 'Satellite Aerial (Esri Imagery)',
      urlTemplate: MapTileUrls.esriSatellite,
      subdomains: [],
      attribution: 'Esri, Maxar, Earthstar Geographics',
    ),
  ];

  // Optional: CartoDB Basemaps if API key is provided or explicit request
  if (cartoApiKey.trim().isNotEmpty) {
    final keyParam = '?key=${cartoApiKey.trim()}';
    styles.addAll([
      MapStyleOption(
        id: 'carto_dark',
        name: 'CartoDB Dark Matter (Auth)',
        urlTemplate: MapTileUrls.cartoDark(keyParam),
        subdomains: const ['a', 'b', 'c', 'd'],
        attribution: 'CARTO, OpenStreetMap',
      ),
      MapStyleOption(
        id: 'carto_light',
        name: 'CartoDB Positron (Auth)',
        urlTemplate: MapTileUrls.cartoLight(keyParam),
        subdomains: const ['a', 'b', 'c', 'd'],
        attribution: 'CARTO, OpenStreetMap',
      ),
    ]);
  }

  // Optional: Google Maps if API key is provided
  if (googleApiKey.trim().isNotEmpty) {
    styles.addAll([
      MapStyleOption(
        id: 'google_roadmap',
        name: 'Google Maps (Roadmap)',
        urlTemplate: MapTileUrls.googleRoadmap(googleApiKey),
        subdomains: const ['mt0', 'mt1', 'mt2', 'mt3'],
        attribution: 'Google Maps',
      ),
      MapStyleOption(
        id: 'google_satellite',
        name: 'Google Maps (Satellite Hybrid)',
        urlTemplate: MapTileUrls.googleSatellite(googleApiKey),
        subdomains: const ['mt0', 'mt1', 'mt2', 'mt3'],
        attribution: 'Google Maps',
      ),
      MapStyleOption(
        id: 'google_terrain',
        name: 'Google Maps (Terrain)',
        urlTemplate: MapTileUrls.googleTerrain(googleApiKey),
        subdomains: const ['mt0', 'mt1', 'mt2', 'mt3'],
        attribution: 'Google Maps',
      ),
    ]);
  }

  return styles;
}

final availableMapStyles = getAvailableMapStyles();
final mapStyleListProvider = Provider<List<MapStyleOption>>((ref) {
  final googleKey = ref.watch(appSettingsProvider.select((s) => s.googleMapsApiKey));
  final cartoKey = ref.watch(appSettingsProvider.select((s) => s.cartoApiKey));
  return getAvailableMapStyles(googleKey, cartoKey);
});

final mapStyleProvider = StateProvider<MapStyleOption>((ref) => getAvailableMapStyles().first);

// --- GPS Stream (Throttled via distanceFilter) ---
final locationStreamProvider = StreamProvider.autoDispose<Position>((ref) async* {
  final result = await ensureLocationPermission();
  if (!result.granted) throw Exception(result.message);
  final highAccuracy = ref.watch(appSettingsProvider.select((s) => s.highAccuracyGps));
  yield* positionStream(highAccuracy: highAccuracy);
});

// --- Room Session ---
class RoomState {
  const RoomState({
    this.status = TrackingConnectionStatus.disconnected,
    this.roomCode,
    this.members = const {},
    this.activeSos,
    this.pois = const {},
    this.activePing,
    this.offlineQueueCount = 0,
    this.chatMessages = const [],
    this.unreadChatCount = 0,
    this.lastError,
  });

  final TrackingConnectionStatus status;
  final String? roomCode;
  final Map<String, MemberLocation> members;
  final SosAlert? activeSos;
  final Map<String, SharedPoi> pois;
  final TacticalPing? activePing;
  final int offlineQueueCount;
  final List<ChatMessage> chatMessages;
  final int unreadChatCount;
  final String? lastError;

  RoomState copyWith({
    TrackingConnectionStatus? status,
    String? Function()? roomCode,
    Map<String, MemberLocation>? members,
    SosAlert? Function()? activeSos,
    Map<String, SharedPoi>? pois,
    TacticalPing? Function()? activePing,
    int? offlineQueueCount,
    List<ChatMessage>? chatMessages,
    int? unreadChatCount,
    String? Function()? lastError,
  }) =>
    RoomState(
      status: status ?? this.status,
      roomCode: roomCode != null ? roomCode() : this.roomCode,
      members: members ?? this.members,
      activeSos: activeSos != null ? activeSos() : this.activeSos,
      pois: pois ?? this.pois,
      activePing: activePing != null ? activePing() : this.activePing,
      offlineQueueCount: offlineQueueCount ?? this.offlineQueueCount,
      chatMessages: chatMessages ?? this.chatMessages,
      unreadChatCount: unreadChatCount ?? this.unreadChatCount,
      lastError: lastError != null ? lastError() : this.lastError,
    );
}

class RoomNotifier extends Notifier<RoomState> {
  final _ws = WebSocketService();
  StreamSubscription? _sub;
  int _lastWsSendMs = 0;

  @override
  RoomState build() {
    ref.onDispose(() { _sub?.cancel(); _ws.dispose(); });
    Future.microtask(() => connect());
    return const RoomState();
  }

  void connect() {
    if (_ws.isConnected) return;
    state = state.copyWith(status: TrackingConnectionStatus.reconnecting);
    _ws.connect(ref.read(appSettingsProvider).serverUrl);
    _sub = _ws.messages.listen(_handleMessage);
  }

  void reconnect() {
    if (state.status == TrackingConnectionStatus.connected && state.roomCode != null) leaveRoom();
    _sub?.cancel(); _ws.disconnect();
    state = const RoomState(status: TrackingConnectionStatus.reconnecting);
    _ws.connect(ref.read(appSettingsProvider).serverUrl);
    _sub = _ws.messages.listen(_handleMessage);
  }

  void disconnect() { _ws.disconnect(); state = const RoomState(); }
  void clearError() => state = state.copyWith(lastError: () => null);
  void createRoom() {
    clearError();
    _ws.send({'type': 'create_room'});
  }
  void joinRoom(String code) {
    clearError();
    _ws.send({'type': 'join_room', 'roomCode': code});
  }
  void leaveRoom() {
    // 1. Send leave event to server
    _ws.send({'type': 'leave_room'});
    
    // 2. Clear room-specific session state while keeping socket connection active
    state = state.copyWith(
      status: _ws.isConnected ? TrackingConnectionStatus.connected : TrackingConnectionStatus.disconnected,
      roomCode: () => null,
      members: {},
      activeSos: () => null,
      pois: {},
      activePing: () => null,
      chatMessages: [],
      unreadChatCount: 0,
    );
  }

  /// Sends a tactical text chat message to room members
  void sendChatMessage(String text) {
    if (state.status != TrackingConnectionStatus.connected) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userName = ref.read(appSettingsProvider).userName.trim();
    final msgId = '${DateTime.now().millisecondsSinceEpoch}_chat';
    final chatMsg = ChatMessage(
      id: msgId,
      userId: userName.isNotEmpty ? userName : 'ME',
      senderName: userName.isNotEmpty ? userName : null,
      text: trimmed,
      timestamp: DateTime.now(),
      isSystem: false,
    );

    final updated = List<ChatMessage>.from(state.chatMessages)..add(chatMsg);
    if (updated.length > 100) updated.removeAt(0);

    state = state.copyWith(chatMessages: updated);
    _ws.send({
      'type': 'chat_message',
      'id': msgId,
      'text': trimmed,
      'senderName': userName.isNotEmpty ? userName : null,
    });
  }

  void markChatAsRead() {
    if (state.unreadChatCount > 0) {
      state = state.copyWith(unreadChatCount: 0);
    }
  }

  void clearChat() {
    state = state.copyWith(chatMessages: const [], unreadChatCount: 0);
  }

  /// Broadcast a quick tactical cue to all members in current room
  void sendTacticalPing(TacticalCueType cue, {double? lat, double? lng, String? note}) {
    if (state.status != TrackingConnectionStatus.connected) return;
    final userName = ref.read(appSettingsProvider).userName.trim();
    final pingId = '${DateTime.now().millisecondsSinceEpoch}_${cue.name}';
    final ping = TacticalPing(
      id: pingId,
      userId: userName.isNotEmpty ? userName : 'ME',
      senderName: userName.isNotEmpty ? userName : null,
      cue: cue,
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
      note: note,
    );
    state = state.copyWith(activePing: () => ping);
    _ws.send({
      'type': 'tactical_ping',
      'id': pingId,
      'cue': cue.name,
      'senderName': userName.isNotEmpty ? userName : null,
      'lat': lat,
      'lng': lng,
      'note': note,
    });
  }

  void clearActivePing() {
    state = state.copyWith(activePing: () => null);
  }

  /// Broadcast Emergency SOS to all members in current room
  void sendSosAlert(String note, {double? lat, double? lng}) {
    if (state.status != TrackingConnectionStatus.connected) return;
    final userName = ref.read(appSettingsProvider).userName.trim();
    final displayName = userName.isNotEmpty ? userName : 'ME';

    final alert = SosAlert(
      userId: displayName,
      note: note,
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(activeSos: () => alert);
    _ws.send({
      'type': 'sos_alert',
      'note': note,
      'name': userName.isNotEmpty ? userName : null,
      'lat': lat,
      'lng': lng,
    });
  }

  /// Dismiss active SOS alert
  void dismissSos() {
    state = state.copyWith(activeSos: () => null);
    if (state.status == TrackingConnectionStatus.connected) {
      _ws.send({'type': 'sos_dismiss'});
    }
  }

  /// Create and broadcast a shared tactical POI
  void createPoi(SharedPoi poi) {
    state = state.copyWith(pois: {...state.pois, poi.id: poi});
    if (state.status == TrackingConnectionStatus.connected) {
      _ws.send({
        'type': 'poi_create',
        'poi': poi.toJson(),
      });
    }
  }

  /// Delete and broadcast deletion of a shared tactical POI
  void deletePoi(String poiId) {
    final updated = Map<String, SharedPoi>.from(state.pois)..remove(poiId);
    state = state.copyWith(pois: updated);
    if (state.status == TrackingConnectionStatus.connected) {
      _ws.send({
        'type': 'poi_delete',
        'poiId': poiId,
      });
    }
  }

  /// Throttled WS Broadcast (1s normal, 5s in low-bandwidth mode) to reduce battery/bandwidth
  void sendPosition(Position pos, {int? batteryPercent, double? heading}) {
    if (state.status != TrackingConnectionStatus.connected) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final settings = ref.read(appSettingsProvider);
    final throttleIntervalMs = settings.lowBandwidthMode ? 5000 : 1000;
    if (now - _lastWsSendMs < throttleIntervalMs) return;
    _lastWsSendMs = now;

    final userName = settings.userName.trim();
    final effectiveHeading = heading ?? (pos.heading > 0.0 ? pos.heading : null);

    _ws.send({
      'type': 'position_update',
      'lat': pos.latitude,
      'lng': pos.longitude,
      'speed': pos.speed * 3.6, // send km/h
      'heading': effectiveHeading,
      'battery': batteryPercent,
      'name': userName.isNotEmpty ? userName : null,
      'timestamp': pos.timestamp.millisecondsSinceEpoch,
    });
  }

  void _handleMessage(Map<String, dynamic> msg) {
    switch (msg['type']) {
      case '_connection_status':
        final statusStr = msg['status'] as String?;
        if (statusStr == 'reconnecting') {
          state = state.copyWith(status: TrackingConnectionStatus.reconnecting);
        } else if (statusStr == 'disconnected') {
          state = state.copyWith(status: TrackingConnectionStatus.disconnected);
        }
        break;
      case '_queue_update':
        final count = msg['count'] as int? ?? 0;
        state = state.copyWith(offlineQueueCount: count);
        break;
      case 'error':
        final errMsg = msg['message'] as String? ?? 'Terjadi kesalahan pada server';
        state = state.copyWith(lastError: () => errMsg);
        break;
      case 'connected':
        state = state.copyWith(status: TrackingConnectionStatus.connected);
        if (state.roomCode != null) joinRoom(state.roomCode!);
        break;
      case 'room_created':
        state = state.copyWith(status: TrackingConnectionStatus.connected, roomCode: () => msg['roomCode'] as String?);
        break;
      case 'room_left':
        state = state.copyWith(
          status: TrackingConnectionStatus.connected,
          roomCode: () => null,
          members: {},
          activeSos: () => null,
          pois: {},
          activePing: () => null,
          chatMessages: [],
          unreadChatCount: 0,
        );
        break;
      case 'room_joined':
        final roomCode = msg['roomCode'] as String?;
        final snapshot = msg['snapshot'] as Map<String, dynamic>?;

        // Fresh state from authoritative server snapshot to avoid stale ghost markers
        final initialMembers = <String, MemberLocation>{};
        final initialPois = <String, SharedPoi>{};
        SosAlert? initialSos;

        if (snapshot != null) {
          if (snapshot['members'] is List) {
            for (final m in snapshot['members'] as List) {
              try {
                final loc = MemberLocation.fromJson(m as Map<String, dynamic>);
                initialMembers[loc.id] = loc;
              } catch (_) {}
            }
          }
          if (snapshot['pois'] is List) {
            for (final p in snapshot['pois'] as List) {
              try {
                final poi = SharedPoi.fromJson(p as Map<String, dynamic>);
                initialPois[poi.id] = poi;
              } catch (_) {}
            }
          }
          if (snapshot['activeSos'] != null && snapshot['activeSos'] is Map<String, dynamic>) {
            try {
              initialSos = SosAlert.fromJson(snapshot['activeSos'] as Map<String, dynamic>);
            } catch (_) {}
          }
        }

        state = state.copyWith(
          status: TrackingConnectionStatus.connected,
          roomCode: () => roomCode,
          members: initialMembers,
          pois: initialPois,
          activeSos: () => initialSos,
        );
        break;
      case 'member_joined':
        final joinedUserId = msg['userId'] as String?;
        if (joinedUserId != null && !state.members.containsKey(joinedUserId)) {
          final placeholder = MemberLocation(
            id: joinedUserId,
            latitude: 0.0,
            longitude: 0.0,
            lastUpdated: DateTime.now(),
          );
          state = state.copyWith(
            members: {...state.members, joinedUserId: placeholder},
          );
        }
        break;
      case 'member_position':
        try { final loc = MemberLocation.fromJson(msg); state = state.copyWith(members: {...state.members, loc.id: loc}); } catch (_) {} break;
      case 'member_left':
        final id = msg['userId']; if (id != null) state = state.copyWith(members: Map.from(state.members)..remove(id)); break;
      case 'sos_alert':
        try {
          final alert = SosAlert.fromJson(msg);
          state = state.copyWith(activeSos: () => alert);
        } catch (_) {}
        break;
      case 'sos_dismiss':
        state = state.copyWith(activeSos: () => null);
        break;
      case 'tactical_ping':
        try {
          final ping = TacticalPing.fromJson(msg);
          state = state.copyWith(activePing: () => ping);
        } catch (_) {}
        break;
      case 'chat_message':
        try {
          final chat = ChatMessage.fromJson(msg);
          final updated = List<ChatMessage>.from(state.chatMessages)..add(chat);
          if (updated.length > 100) updated.removeAt(0);
          state = state.copyWith(
            chatMessages: updated,
            unreadChatCount: state.unreadChatCount + 1,
          );
        } catch (_) {}
        break;
      case 'poi_created':
        try {
          if (msg['poi'] != null) {
            final poi = SharedPoi.fromJson(msg['poi'] as Map<String, dynamic>);
            state = state.copyWith(pois: {...state.pois, poi.id: poi});
          }
        } catch (_) {}
        break;
      case 'poi_deleted':
        final pId = msg['poiId'] as String?;
        if (pId != null) {
          final updated = Map<String, SharedPoi>.from(state.pois)..remove(pId);
          state = state.copyWith(pois: updated);
        }
        break;
    }
  }
}
final roomProvider = NotifierProvider<RoomNotifier, RoomState>(RoomNotifier.new);

// --- Auto-Follow Camera State ---
final autoFollowProvider = StateProvider<bool>((ref) => true);

// --- Telemetry Dock Expansion State ---
final telemetryExpandedProvider = StateProvider<bool>((ref) => false);

// --- Trip Session (Optimized with displacement filter & downsampling) ---
class TripSessionNotifier extends Notifier<TripSession> {
  final _distCalc = const Distance();
  LatLng? _lastPos;
  Timer? _timer;
  DateTime? _startTime;
  double _maxSpeed = 0;
  int _stationaryTicks = 0;
  final ListQueue<RoutePoint> _routeBuffer = ListQueue<RoutePoint>(1024);
  final ListQueue<LatLng> _simplifiedCache = ListQueue<LatLng>(512);
  int _lastUiEmitMs = 0;
  int _lastBgDataMs = 0;

  List<RoutePoint> get routeBuffer => List.unmodifiable(_routeBuffer);
  List<LatLng> get simplifiedRoute => List.unmodifiable(_simplifiedCache);

  @override
  TripSession build() {
    ref.onDispose(() {
      _timer?.cancel();
      FlutterForegroundTask.removeTaskDataCallback(_onForegroundData);
    });

    FlutterForegroundTask.addTaskDataCallback(_onForegroundData);

    // Resilient dual-source GPS listener with automatic 4-second background fallback
    ref.listen(locationStreamProvider, (prev, next) {
      if (state.state != TripSessionState.active || !next.hasValue) return;
      
      final now = DateTime.now().millisecondsSinceEpoch;
      final isBgSupplyingData = ref.read(appSettingsProvider).backgroundService && 
          (now - _lastBgDataMs < 4000);
      
      // Skip foreground stream only when background service is actively delivering data
      if (isBgSupplyingData) return;

      final pos = next.value!;
      _processPosition(
        latitude: pos.latitude,
        longitude: pos.longitude,
        speedMps: pos.speed,
        heading: pos.heading,
        altitude: pos.altitude,
        accuracy: pos.accuracy,
        timestampMs: pos.timestamp.millisecondsSinceEpoch,
      );
    });

    return const TripSession();
  }

  void _onForegroundData(Object data) {
    if (data is Map<String, dynamic>) {
      if (data['action'] == 'stop_session') {
        stopSession();
      } else if (data.containsKey('lat') && data.containsKey('lng')) {
        _lastBgDataMs = DateTime.now().millisecondsSinceEpoch;
        _processPosition(
          latitude: (data['lat'] as num).toDouble(),
          longitude: (data['lng'] as num).toDouble(),
          speedMps: (data['speed'] as num?)?.toDouble() ?? 0.0,
          heading: (data['heading'] as num?)?.toDouble() ?? 0.0,
          altitude: (data['altitude'] as num?)?.toDouble(),
          accuracy: (data['accuracy'] as num?)?.toDouble() ?? 10.0,
          timestampMs: data['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
        );
      }
    }
  }

  void _processPosition({
    required double latitude,
    required double longitude,
    required double speedMps,
    required double heading,
    double? altitude,
    required double accuracy,
    required int timestampMs,
  }) {
    if (state.state != TripSessionState.active) return;
    if (accuracy > 25.0) return;

    final currentLatLng = LatLng(latitude, longitude);
    double addedDist = 0;
    if (_lastPos != null) {
      addedDist = _distCalc.as(LengthUnit.Meter, _lastPos!, currentLatLng);
      // Filter out micro jitter (< 2.0 meters) to avoid polyline bloating
      if (addedDist < 2.0) return;
    }
    _lastPos = currentLatLng;

    _routeBuffer.add(RoutePoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: timestampMs,
      speed: speedMps * 3.6,
      altitude: altitude,
    ));

    // Cap route buffer to max 1000 points to prevent memory leaks on multi-hour trips (O(1) FIFO eviction)
    if (_routeBuffer.length > 1000) {
      _routeBuffer.removeFirst();
    }

    // Dynamic downsampling: incremental push to simplified cache O(1) ring buffer
    _simplifiedCache.add(currentLatLng);
    if (_simplifiedCache.length > 500) {
      _simplifiedCache.removeFirst();
    }

    final speedKmh = speedMps * 3.6;
    if (speedKmh > _maxSpeed) _maxSpeed = speedKmh;

    final isSmartAutoPauseEnabled = ref.read(appSettingsProvider).smartAutoPause;
    bool isPausedNow = state.isAutoPaused;
    if (isSmartAutoPauseEnabled) {
      if (speedKmh < 1.0) {
        _stationaryTicks++;
        if (_stationaryTicks >= 8) {
          isPausedNow = true;
        }
      } else if (speedKmh >= 2.5) {
        _stationaryTicks = 0;
        isPausedNow = false;
      }
    } else {
      _stationaryTicks = 0;
      isPausedNow = false;
    }

    final totalDist = state.distanceMeters + addedDist;
    final avgSpeed = state.activeDurationSeconds > 0
        ? (totalDist / 1000) / (state.activeDurationSeconds / 3600)
        : 0.0;

    // Throttle state update to at most once per 500ms to preserve 60/120 FPS
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastUiEmitMs >= 500 || state.distanceMeters == 0 || isPausedNow != state.isAutoPaused) {
      _lastUiEmitMs = now;
      state = state.copyWith(
        distanceMeters: totalDist,
        currentSpeedKmh: speedKmh,
        avgSpeedKmh: avgSpeed,
        isAutoPaused: isPausedNow,
      );

      BackgroundTrackingManager.updateNotificationData(
        distance: state.formattedDistance,
        duration: state.formattedDuration,
      );
    }
  }

  void toggleSession() async {
    if (state.state == TripSessionState.inactive || state.state == TripSessionState.paused) {
      _startTime ??= DateTime.now();
      _stationaryTicks = 0;
      state = state.copyWith(state: TripSessionState.active, isAutoPaused: false);

      final backgroundEnabled = ref.read(appSettingsProvider).backgroundService;
      if (backgroundEnabled) {
        await BackgroundTrackingManager.startService();
      }

      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (state.state == TripSessionState.active) {
          if (state.isAutoPaused) return; // Freeze elapsed time during auto-pause
          final nextSecs = state.activeDurationSeconds + 1;
          final avgSpeed = nextSecs > 0
              ? (state.distanceMeters / 1000) / (nextSecs / 3600)
              : 0.0;
          state = state.copyWith(
            activeDurationSeconds: nextSecs,
            avgSpeedKmh: avgSpeed,
          );
          BackgroundTrackingManager.updateNotificationData(
            distance: state.formattedDistance,
            duration: state.formattedDuration,
          );
        }
      });
    } else {
      _lastPos = null;
      _stationaryTicks = 0;
      state = state.copyWith(state: TripSessionState.paused, currentSpeedKmh: 0, isAutoPaused: false);
      _timer?.cancel();
      _timer = null;
    }
  }

  Future<bool> stopSession() async {
    _timer?.cancel();
    await BackgroundTrackingManager.stopService();

    if (_routeBuffer.length < 2 || state.distanceMeters < 10) {
      _reset();
      return false;
    }

    final now = DateTime.now();
    final randomSuffix = (now.microsecondsSinceEpoch % 1000).toString().padLeft(3, '0');
    final trip = CompletedTrip(
      id: '${now.millisecondsSinceEpoch}_$randomSuffix',
      startTime: _startTime ?? now,
      endTime: now,
      durationSeconds: state.activeDurationSeconds,
      distanceMeters: state.distanceMeters,
      avgSpeedKmh: state.avgSpeedKmh,
      maxSpeedKmh: _maxSpeed,
      routePoints: List.unmodifiable(_routeBuffer),
    );

    final saved = await ref.read(tripHistoryProvider.notifier).saveTrip(trip);
    _reset();
    return saved;
  }

  void _reset() {
    _lastPos = null;
    _startTime = null;
    _maxSpeed = 0;
    _stationaryTicks = 0;
    _lastBgDataMs = 0;
    _routeBuffer.clear();
    _simplifiedCache.clear();
    state = const TripSession();
  }
}
final tripSessionProvider = NotifierProvider<TripSessionNotifier, TripSession>(TripSessionNotifier.new);

// --- Focus State ---
final focusedMemberProvider = StateProvider<MemberLocation?>((ref) => null);

// --- Target Vector Navigation ---
final navigationTargetProvider = StateProvider<LatLng?>((ref) => null);
final navigationTargetLabelProvider = StateProvider<String?>((ref) => null);

// --- Breadcrumb Backtrack Navigation State ---
final backtrackActiveProvider = StateProvider<bool>((ref) => false);

final backtrackProvider = Provider<BacktrackState>((ref) {
  final active = ref.watch(backtrackActiveProvider);
  final posAsync = ref.watch(locationStreamProvider);
  final routePoints = ref.watch(tripSessionProvider.notifier.select((n) => n.routeBuffer));

  LatLng? currentPos;
  if (posAsync.hasValue) {
    currentPos = LatLng(posAsync.value!.latitude, posAsync.value!.longitude);
  }

  return TrailBacktracker.computeBacktrack(
    active: active,
    currentPos: currentPos,
    outboundPoints: routePoints,
  );
});
