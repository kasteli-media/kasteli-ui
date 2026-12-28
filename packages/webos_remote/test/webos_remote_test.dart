import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:webos_remote/webos_remote.dart';

/// Tele de mentira: contesta como una LG de verdad.
class FakeTv {
  late HttpServer _server;
  final seen = <Map<String, dynamic>>[];
  final keys = <String>[];
  bool accept = true;
  bool rejectSignature = false;
  String state = 'Active';
  String? processing;

  /// Conexión abierta que ya no contesta, como tras dormirse el móvil.
  bool mute = false;
  final _sockets = <WebSocket>[];

  int get port => _server.port;

  Future<void> start([int port = 0]) async {
    _server = await HttpServer.bind('127.0.0.1', port);
    _server.listen((r) async {
      final s = await WebSocketTransformer.upgrade(r);
      _sockets.add(s);
      if (r.uri.path == '/keys') {
        s.listen((d) => keys.add('$d'));
      } else {
        s.listen((d) => _answer(s, jsonDecode('$d') as Map<String, dynamic>));
      }
    });
  }

  Future<void> stop() async {
    for (final s in _sockets) {
      await s.close();
    }
    await _server.close(force: true);
  }

  void _answer(WebSocket s, Map<String, dynamic> m) {
    seen.add(m);
    void send(String type, Object? payload, [String? error]) => s.add(
      jsonEncode({
        'type': type,
        'id': m['id'],
        'payload': payload,
        'error': ?error,
      }),
    );
    final payload = m['payload'] as Map;
    if (m['type'] == 'register') {
      final signed = (payload['manifest'] as Map).containsKey('signatures');
      if (rejectSignature && signed) {
        return send('error', null, '403 signature');
      }
      if (payload['client-key'] == 'k1') {
        return send('registered', {'client-key': 'k1'});
      }
      send('response', {'pairingType': 'PROMPT', 'returnValue': true});
      return accept
          ? send('registered', {'client-key': 'k1'})
          : send('error', '', '403 User denied access');
    }
    switch ('${m['uri']}'.replaceFirst('ssap://', '')) {
      case 'com.webos.service.connectionmanager/getinfo':
        send('response', {
          'returnValue': true,
          'wiredInfo': {'macAddress': 'AA:BB:CC:DD:EE:01'},
          'wifiInfo': {'macAddress': ''},
        });
      case 'com.webos.service.tvpower/power/getPowerState':
        if (mute) {
          mute = false; // la siguiente conexión sí contesta
          return;
        }
        send('response', {
          'returnValue': true,
          'state': state,
          'processing': ?processing,
        });
      case 'com.webos.applicationManager/listLaunchPoints':
        send('response', {
          'returnValue': true,
          'launchPoints': [
            {'id': 'netflix', 'title': 'Netflix'},
          ],
        });
      case 'com.webos.service.networkinput/getPointerInputSocket':
        send('response', {'socketPath': 'ws://127.0.0.1:$port/keys'});
      case 'audio/getVolume':
        send('response', {
          'volumeStatus': {'volume': 7, 'muteStatus': true},
        });
      case 'media.controls/play':
        send('error', {}, '500 Application error');
      default:
        send('response', {'returnValue': true});
    }
  }
}

void main() {
  late FakeTv fake;
  setUp(() async {
    fake = FakeTv();
    await fake.start();
  });
  tearDown(() => fake.stop());

  WebosTv tv({String? key, int? port}) => WebosTv(
    TvConfig(host: '127.0.0.1', clientKey: key),
    securePort: 1, // cerrado: obliga a pasar al puerto sin cifrar
    plainPort: port ?? fake.port,
  );

  final Matcher throwsProblem = throwsA(isA<TvException>());

  test('empareja, guarda la clave y las MAC, y lista las apps', () async {
    final t = tv();
    var prompts = 0;
    await t.connect(onPrompt: () => prompts++);
    expect(prompts, 1);
    expect(t.config.clientKey, 'k1');
    expect(t.config.macs, ['AA:BB:CC:DD:EE:01']);
    expect((await t.apps()).single.id, 'netflix');
    expect(TvConfig.fromJson(t.config.toJson()).toJson(), t.config.toJson());
    await t.close();
    expect(t.connected, false);
  });

  test('con la clave guardada no pregunta', () async {
    final t = tv(key: 'k1');
    await t.connect(onPrompt: () => fail('no debe preguntar'));
    await t.close();
  });

  test('un no en la tele es un no', () async {
    fake.accept = false;
    await expectLater(
      tv().connect(),
      throwsA(
        isA<TvException>().having((e) => e.problem, 'p', TvProblem.denied),
      ),
    );
  });

  test('si el firmware rechaza la firma, prueba sin ella', () async {
    fake.rejectSignature = true;
    final t = tv();
    await t.connect();
    expect(t.config.clientKey, 'k1');
    await t.close();
  });

  test('abre con contenido, pulsa teclas y cuenta los errores', () async {
    final t = tv(key: 'k1');
    await t.connect();
    await t.launch('amazon', contentTarget: 'amzn1.dv.gti.x');
    expect(fake.seen.last['payload'], {
      'id': 'amazon',
      'params': {'contentTarget': 'amzn1.dv.gti.x'},
    });
    await t.launch('netflix');
    expect(fake.seen.last['payload'], {'id': 'netflix'});
    await t.press(TvKey.ok);
    await t.press(TvKey.back);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fake.keys, [
      'type:button\nname:ENTER\n\n',
      'type:button\nname:BACK\n\n',
    ]);
    expect(await t.toggleMute(), false);
    expect(fake.seen.last['payload'], {'mute': false});
    await expectLater(t.play(), throwsProblem);
    await t.close();
  });

  test('una tele encendida no se da por apagada', () async {
    final t = tv(key: 'k1');
    await t.connect();
    fake.processing = 'LastInput Ready';
    expect(await t.isOn(), isTrue);
    fake
      ..processing = null
      ..state = 'Screen Saver';
    expect(await t.isOn(), isTrue);
    fake
      ..processing = 'Request Power Off'
      ..state = 'Active';
    expect(await t.isOn(), isFalse);
  });

  test('con la conexión muerta conecta de nuevo sin decir que enciende', () async {
    final t = tv(key: 'k1');
    await t.connect();
    fake.mute = true;
    var waking = 0;
    await t.ensureOn(onWaking: () => waking++);
    expect(waking, 0);
    expect(t.connected, isTrue);
  });

  test('ensureOn espera a que encienda', () async {
    final port = fake.port;
    await fake.stop();
    final t = tv(key: 'k1', port: port);
    var waking = 0;
    final done = t.ensureOn(
      onWaking: () => waking++,
      retry: const Duration(milliseconds: 50),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    fake = FakeTv()..state = 'Active Standby';
    await fake.start(port);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    fake.state = 'Active';
    await done;
    expect(waking, 1);
    expect(t.connected, true);
    await t.close();
  });

  test(
    'si se corta a media orden, falla en vez de quedarse esperando',
    () async {
      final t = tv(key: 'k1');
      await t.connect();
      await fake.stop();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(t.connected, false);
      await expectLater(t.volumeUp(), throwsProblem);
      fake = FakeTv();
      await fake.start();
    },
  );

  test('respuestas de la búsqueda', () {
    final t = WebosTv.parseReply(
      'HTTP/1.1 200 OK\r\n'
          'ST: urn:lge-com:service:webos-second-screen:1\r\n'
          'USN: uuid:abc::urn:lge-com:service:webos-second-screen:1\r\n'
          'DLNADeviceName.lge.com: %5bLG%5d%20Sal%C3%B3n\r\n\r\n',
      '192.168.1.5',
    )!;
    expect(t.name, '[LG] Salón');
    expect(t.id, 'uuid:abc');
    expect(WebosTv.parseReply('HTTP/1.1 200 OK\r\nST: otra\r\n', 'x'), null);
  });

  test('paquete de encendido', () {
    final p = WebosTv.wakePacket('AA:BB:CC:DD:EE:01')!;
    expect(p.length, 102);
    expect(p.sublist(96), [0xaa, 0xbb, 0xcc, 0xdd, 0xee, 1]);
    expect(WebosTv.wakePacket('no'), null);
  });
}
