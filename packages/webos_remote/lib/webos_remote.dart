/// Mando de teles LG con webOS por la red de casa.
///
/// ```dart
/// final found = await WebosTv.discover();
/// final tv = WebosTv(found.first);
/// await tv.connect();          // la primera vez, la tele pide permiso
/// save(tv.config.toJson());    // con la clave: ya no vuelve a preguntar
/// await tv.launch('netflix', contentTarget: 'm=https://…');
/// ```
library;

export 'src/config.dart';
export 'src/tv.dart';
