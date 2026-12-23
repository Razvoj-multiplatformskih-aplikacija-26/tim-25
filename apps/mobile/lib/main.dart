import 'package:domain/domain.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:frizeraj_location/frizeraj_location.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';

import 'app.dart';
import 'data/android_session_storage.dart';
import 'data/queue_cache_database.dart';

void main() {
  const fake = bool.fromEnvironment('FRIZERAJ_FAKE');
  runApp(
    fake
        ? const FrizerajMobile(salonLocation: DeviceSalonLocation())
        : const _MobileClient(),
  );
}

class _MobileClient extends StatefulWidget {
  const _MobileClient();

  @override
  State<_MobileClient> createState() => _MobileClientState();
}

class _MobileClientState extends State<_MobileClient> {
  static const _defaultApiUrl = kIsWeb
      ? 'http://localhost:8080'
      : 'http://10.0.2.2:8080';
  late final _database =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? QueueCacheDatabase(driftDatabase(name: 'frizeraj_queue'))
      : null;
  late final _namespace = 'client_${_apiUrl.origin}';

  Uri get _apiUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    return Uri.parse(configured.isEmpty ? _defaultApiUrl : configured);
  }

  @override
  void dispose() {
    _database?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SessionGate(
    role: Role.client,
    title: 'Frizeraj',
    defaultApiUrl: _defaultApiUrl,
    storage: (namespace) => AndroidSessionStorage(
      namespace,
      clearQueueCache: () async => _database?.clearSession(namespace),
    ),
    content: (actor, repository, onSessionExpired) => FrizerajMobile(
      actor: actor,
      repository: repository,
      queueCache: _database?.forUser(_namespace, actor.id),
      onSessionExpired: onSessionExpired,
      salonLocation: const DeviceSalonLocation(),
    ),
  );
}
