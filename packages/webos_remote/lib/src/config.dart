/// Lo que hay que guardar de una tele para volver a usarla.
class TvConfig {
  const TvConfig({
    required this.host,
    this.name = 'Tele LG',
    this.id,
    this.clientKey,
    this.macs = const [],
  });

  final String host;
  final String name;

  /// Identificador fijo (USN de SSDP): sirve para encontrarla si el router le
  /// cambia la dirección. null si se escribió la dirección a mano.
  final String? id;

  /// Permiso que da la tele al emparejar. Es un secreto: no lo publiques.
  final String? clientKey;

  /// Para encenderla. Las da la tele al conectar.
  final List<String> macs;

  TvConfig copyWith({
    String? host,
    String? name,
    String? id,
    String? clientKey,
    List<String>? macs,
  }) => TvConfig(
    host: host ?? this.host,
    name: name ?? this.name,
    id: id ?? this.id,
    clientKey: clientKey ?? this.clientKey,
    macs: macs ?? this.macs,
  );

  Map<String, dynamic> toJson() => {
    'host': host,
    'name': name,
    'id': id,
    'clientKey': clientKey,
    'macs': macs,
  };

  static TvConfig fromJson(Map<String, dynamic> j) => TvConfig(
    host: j['host'] as String,
    name: j['name'] as String? ?? 'Tele LG',
    id: j['id'] as String?,
    clientKey: j['clientKey'] as String?,
    macs: [...?(j['macs'] as List?)?.cast<String>()],
  );
}

/// App instalada en la tele.
class TvApp {
  const TvApp(this.id, this.title);

  final String id;
  final String title;
}

enum TvProblem {
  /// Apagada, en otra red o con otra dirección.
  unreachable,

  /// Se ha dicho que no en la tele, o nadie ha contestado.
  denied,

  /// La tele ha rechazado la orden.
  refused,
}

class TvException implements Exception {
  const TvException(this.problem, [this.detail]);

  final TvProblem problem;
  final String? detail;

  @override
  String toString() => 'TvException(${problem.name}: $detail)';
}
