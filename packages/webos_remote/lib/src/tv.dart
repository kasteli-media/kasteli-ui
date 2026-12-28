import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'config.dart';
import 'registration.dart';

/// Teclas del mando que entiende la tele (son más; estas son las que se usan).
enum TvKey {
  up('UP'),
  down('DOWN'),
  left('LEFT'),
  right('RIGHT'),
  ok('ENTER'),
  back('BACK'),
  home('HOME'),
  exit('EXIT');

  const TvKey(this.code);

  final String code;
}

/// Conexión con una tele LG (protocolo SSAP). Una instancia por tele.
class WebosTv {
  WebosTv(this._config, {this.securePort = 3001, this.plainPort = 3000});

  /// Las teles nuevas solo atienden en el cifrado; las viejas, solo en el otro.
  final int securePort;
  final int plainPort;

  TvConfig _config;
  WebSocket? _socket;
  WebSocket? _keys;
  Future<void>? _connecting;
  int _lastId = 0;
  final _waiting = <String, Completer<Map<String, dynamic>>>{};

  /// Con la clave y las MAC ya puestas tras [connect]: es lo que se guarda.
  TvConfig get config => _config;
  bool get connected => _socket?.readyState == WebSocket.open;

  /// Teles LG encendidas en esta red.
  static Future<List<TvConfig>> discover({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    const target = 'urn:lge-com:service:webos-second-screen:1';
    final search = utf8.encode(
      'M-SEARCH * HTTP/1.1\r\n'
      'HOST: 239.255.255.250:1900\r\n'
      'MAN: "ssdp:discover"\r\n'
      'MX: 2\r\n'
      'ST: $target\r\n\r\n',
    );
    final found = <String, TvConfig>{};
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    final sub = socket.listen((_) {
      final d = socket.receive();
      if (d == null) return;
      final reply = utf8.decode(d.data, allowMalformed: true);
      final tv = parseReply(reply, d.address.address);
      if (tv != null) found[tv.host] = tv;
    }, onError: (_) {});
    try {
      // UDP se pierde: se pregunta varias veces.
      for (var n = 0; n < 3; n++) {
        try {
          socket.send(search, InternetAddress('239.255.255.250'), 1900);
        } on SocketException {
          break; // sin red
        }
        await Future<void>.delayed(timeout ~/ 3);
      }
    } finally {
      await sub.cancel();
      socket.close();
    }
    return found.values.toList();
  }

  /// Respuesta SSDP → tele, o null si es de otro aparato.
  static TvConfig? parseReply(String reply, String host) {
    if (!reply.contains('webos-second-screen')) return null;
    String? header(String name) => RegExp(
      '^$name:(.*)\$',
      multiLine: true,
      caseSensitive: false,
    ).firstMatch(reply)?.group(1)?.trim();
    final usn = header('USN')?.split('::').first;
    var name = header('DLNADeviceName.lge.com');
    try {
      if (name != null) name = Uri.decodeComponent(name);
    } on ArgumentError {
      // Un % suelto en el nombre: se queda como viene.
    }
    return TvConfig(
      host: host,
      id: usn == null || usn.isEmpty ? null : usn,
      name: name == null || name.isEmpty ? 'Tele LG' : name,
    );
  }

  /// Conecta y se identifica. Sin clave guardada, la tele enseña un aviso y
  /// se llama a [onPrompt]; se espera hasta dos minutos a que se acepte.
  Future<void> connect({void Function()? onPrompt}) {
    if (connected) return Future.value();
    return _connecting ??= _connect(
      onPrompt,
    ).whenComplete(() => _connecting = null);
  }

  Future<void> _connect(void Function()? onPrompt) async {
    WebSocket socket;
    try {
      socket = await _open('wss://${_config.host}:$securePort');
    } on TvException {
      socket = await _open('ws://${_config.host}:$plainPort');
    }
    socket.pingInterval = const Duration(seconds: 10);
    final answers = StreamController<Map<String, dynamic>>();
    socket.listen(
      (data) {
        final Map<String, dynamic> m;
        try {
          m = jsonDecode(data as String) as Map<String, dynamic>;
        } on Object {
          return;
        }
        final id = '${m['id']}';
        if (id.startsWith('register')) {
          answers.add(m);
        } else {
          _waiting.remove(id)?.complete(m);
        }
      },
      onError: (_) {},
      onDone: () {
        answers.close();
        if (identical(_socket, socket)) _dropped();
      },
    );
    final reader = StreamIterator(answers.stream);
    try {
      await _register(socket, reader, onPrompt);
    } on Object {
      unawaited(socket.close());
      rethrow;
    } finally {
      unawaited(reader.cancel());
    }
    _socket = socket;
    if (_config.macs.isEmpty) await _readMacs();
  }

  Future<void> _register(
    WebSocket socket,
    StreamIterator<Map<String, dynamic>> reader,
    void Function()? onPrompt,
  ) async {
    Future<Map<String, dynamic>> next(Duration limit) async {
      final more = await reader.moveNext().timeout(
        limit,
        onTimeout: () => throw const TvException(TvProblem.denied, 'timeout'),
      );
      if (!more) throw const TvException(TvProblem.unreachable, 'closed');
      return reader.current;
    }

    for (final signed in [true, false]) {
      socket.add(
        jsonEncode({
          'type': 'register',
          'id': 'register_${signed ? 0 : 1}',
          'payload': registration(clientKey: _config.clientKey, signed: signed),
        }),
      );
      var m = await next(const Duration(seconds: 10));
      final prompted = m['type'] == 'response';
      if (prompted) {
        onPrompt?.call();
        m = await next(const Duration(seconds: 130));
      }
      if (m['type'] == 'registered') {
        final key = (m['payload'] as Map?)?['client-key'] as String?;
        _config = _config.copyWith(clientKey: key);
        return;
      }
      // Rechazo sin preguntar: el firmware nuevo no quiere la firma.
      if (prompted || !signed) {
        throw TvException(TvProblem.denied, '${m['error']}');
      }
    }
  }

  Future<WebSocket> _open(String url) async {
    // La tele usa un certificado propio que nadie firma. Solo se acepta en
    // este cliente, que no habla con nada más.
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 3)
      ..badCertificateCallback = (_, _, _) => true;
    final opening = WebSocket.connect(url, customClient: client);
    try {
      return await opening.timeout(const Duration(seconds: 5));
    } on Exception catch (e) {
      // Si acaba abriendo tarde, que no se quede colgada.
      unawaited(opening.then((s) => s.close(), onError: (_) {}));
      client.close(force: true);
      throw TvException(TvProblem.unreachable, '$e');
    }
  }

  void _dropped() {
    _socket = null;
    unawaited(_keys?.close());
    _keys = null;
    final lost = _waiting.values.toList();
    _waiting.clear();
    for (final c in lost) {
      c.completeError(const TvException(TvProblem.unreachable, 'closed'));
    }
  }

  Future<void> close() async {
    final socket = _socket;
    _dropped();
    await socket?.close();
  }

  /// Orden suelta, p. ej. `request('audio/volumeUp')`.
  Future<Map<String, dynamic>> request(
    String path, [
    Map<String, dynamic> payload = const {},
    Duration limit = const Duration(seconds: 10),
  ]) async {
    final socket = _socket;
    if (socket == null) {
      throw const TvException(TvProblem.unreachable, 'not connected');
    }
    final id = 'r${++_lastId}';
    final done = _waiting[id] = Completer();
    socket.add(
      jsonEncode({
        'type': 'request',
        'id': id,
        'uri': 'ssap://$path',
        'payload': payload,
      }),
    );
    final Map<String, dynamic> m;
    try {
      m = await done.future.timeout(limit);
    } on TimeoutException {
      _waiting.remove(id);
      // Tras dormirse el móvil la conexión parece abierta y ya no lleva a nadie:
      // se tira, o las órdenes siguientes esperarían lo mismo para nada.
      if (identical(_socket, socket)) {
        _dropped();
        unawaited(socket.close());
      }
      throw TvException(TvProblem.unreachable, '$path: timeout');
    }
    final body = m['payload'] as Map<String, dynamic>? ?? const {};
    if (m['type'] == 'error' || body['returnValue'] == false) {
      throw TvException(
        TvProblem.refused,
        '$path: ${m['error'] ?? body['errorText']}',
      );
    }
    return body;
  }

  Future<void> _readMacs() async {
    try {
      final info = await request('com.webos.service.connectionmanager/getinfo');
      _config = _config.copyWith(
        macs: [
          for (final k in ['wiredInfo', 'wifiInfo'])
            if ((info[k] as Map?)?['macAddress'] case final String mac
                when _macBytes(mac) != null)
              mac,
        ],
      );
    } on TvException {
      // Teles muy viejas no la dan: solo se pierde el encendido.
    }
  }

  static List<int>? _macBytes(String mac) {
    final parts = mac.split(RegExp('[:-]'));
    final bytes = [for (final p in parts) ?int.tryParse(p, radix: 16)];
    return parts.length == 6 && bytes.length == 6 ? bytes : null;
  }

  /// Paquete de Wake-on-LAN para [mac], o null si no es una MAC.
  static List<int>? wakePacket(String mac) {
    final bytes = _macBytes(mac);
    return bytes == null
        ? null
        : [...List.filled(6, 0xff), for (var n = 0; n < 16; n++) ...bytes];
  }

  /// Manda la señal de encendido. No confirma nada: UDP no responde.
  Future<void> wake() async {
    final packets = [for (final m in _config.macs) ?wakePacket(m)];
    if (packets.isEmpty) return;
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    try {
      socket.broadcastEnabled = true;
      // Al router y a la subred: algunos solo dejan pasar uno de los dos.
      final subnet = _config.host.replaceFirst(RegExp(r'\d+$'), '255');
      for (var n = 0; n < 3; n++) {
        for (final to in {'255.255.255.255', subnet}) {
          final address = InternetAddress.tryParse(to);
          if (address == null) continue;
          for (final p in packets) {
            try {
              socket.send(p, address, 9);
            } on SocketException {
              // Sin red, o el móvil no deja ese destino.
            }
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } finally {
      socket.close();
    }
  }

  /// false en reposo o apagándose, que la tele también contesta. Cualquier otra
  /// cosa es encendida: hay estados de paso y salvapantallas con ella en marcha.
  Future<bool> isOn() async {
    try {
      final p = await request(
        'com.webos.service.tvpower/power/getPowerState',
        const {},
        const Duration(seconds: 3),
      );
      const off = {'Power Off', 'Suspend', 'Active Standby'};
      const leaving = {'Request Power Off', 'Request Suspend', 'Prepare Suspend'};
      return !off.contains(p['state']) && !leaving.contains(p['processing']);
    } on TvException catch (e) {
      // Las viejas no tienen esta orden, y apagadas no contestan a nada.
      if (e.problem == TvProblem.refused) return true;
      rethrow;
    }
  }

  /// Conecta, encendiéndola antes si hace falta. [onWaking] avisa de que va a
  /// tardar. La primera vez usa [connect]: aquí no hay quien acepte el aviso.
  Future<void> ensureOn({
    void Function()? onWaking,
    Duration limit = const Duration(seconds: 30),
    Duration retry = const Duration(seconds: 2),
  }) async {
    final end = DateTime.now().add(limit);
    var waking = false;
    var reused = connected;
    while (true) {
      try {
        await connect();
        if (await isOn()) return;
      } on TvException catch (e) {
        if (e.problem == TvProblem.denied) rethrow;
        // Lo muerto puede ser la conexión de antes, no la tele: probar con otra.
        if (reused) {
          reused = false;
          continue;
        }
      }
      if (!waking) {
        waking = true;
        await _findAgain();
        onWaking?.call();
      }
      if (DateTime.now().isAfter(end)) {
        throw const TvException(TvProblem.unreachable, 'no enciende');
      }
      await wake();
      await Future<void>.delayed(retry);
    }
  }

  /// Por si el router le ha dado otra dirección.
  Future<void> _findAgain() async {
    final id = _config.id;
    if (id == null || connected) return;
    try {
      for (final tv in await discover(timeout: const Duration(seconds: 2))) {
        if (tv.id == id) _config = _config.copyWith(host: tv.host);
      }
    } on SocketException {
      // Sin red: lo dirá el siguiente intento de conexión.
    }
  }

  Future<List<TvApp>> apps() async {
    final p = await request('com.webos.applicationManager/listLaunchPoints');
    return [
      for (final a in (p['launchPoints'] as List? ?? const []).cast<Map>())
        if (a['id'] case final String id) TvApp(id, '${a['title'] ?? id}'),
    ];
  }

  /// Abre una app. [contentTarget] es el código del contenido en el formato de
  /// esa app; [params] llega tal cual a las apps propias.
  Future<void> launch(
    String appId, {
    String? contentTarget,
    Map<String, dynamic> params = const {},
  }) => request('system.launcher/launch', {
    'id': appId,
    if (contentTarget != null || params.isNotEmpty)
      'params': {'contentTarget': ?contentTarget, ...params},
  });

  Future<void> volumeUp() => request('audio/volumeUp');
  Future<void> volumeDown() => request('audio/volumeDown');

  /// Quita o pone el sonido. Devuelve si se ha quedado en silencio.
  Future<bool> toggleMute() async {
    final p = await request('audio/getVolume');
    // Según la versión viene dentro de volumeStatus o suelto.
    final status = p['volumeStatus'] as Map? ?? p;
    final muted = (status['muteStatus'] ?? status['muted']) == true;
    await request('audio/setMute', {'mute': !muted});
    return !muted;
  }

  Future<void> play() => request('media.controls/play');
  Future<void> pause() => request('media.controls/pause');
  Future<void> turnOff() => request('system/turnOff');

  /// Escribe en el campo de texto que esté abierto en la tele.
  Future<void> typeText(String text) =>
      request('com.webos.service.ime/insertText', {'text': text, 'replace': 0});

  /// Pulsa una tecla del mando. Va por otra conexión que da la propia tele.
  Future<void> press(TvKey key) async {
    var keys = _keys;
    if (keys == null || keys.readyState != WebSocket.open) {
      final p = await request(
        'com.webos.service.networkinput/getPointerInputSocket',
      );
      keys = _keys = await _open(p['socketPath'] as String);
      keys.listen((_) {}, onError: (_) {});
    }
    keys.add('type:button\nname:${key.code}\n\n');
  }
}
