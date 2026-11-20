import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// Pixels lógicos do Flutter por milímetro, quando conhecemos o modelo.
///
/// O iOS não informa o tamanho físico da tela, então usamos uma tabela por
/// modelo. No Android o valor informado pelo sistema nem sempre é confiável,
/// por isso lá pedimos a calibração com cartão.
Future<double?> knownLogicalPxPerMm() async {
  try {
    if (!Platform.isIOS) return null;
    final info = await DeviceInfoPlugin().iosInfo;
    final ppi = iosPointsPerInch(info.utsname.machine);
    return ppi == null ? null : ppi / 25.4;
  } catch (_) {
    return null;
  }
}

/// Pontos (pixels lógicos) por polegada = ppi físico ÷ escala da tela.
/// [id] é o identificador interno, ex.: "iPhone15,2" (iPhone 14 Pro).
double? iosPointsPerInch(String id) {
  if (id.startsWith('iPad')) {
    const minis = {
      'iPad11,1', 'iPad11,2', // mini 5
      'iPad14,1', 'iPad14,2', // mini 6
      'iPad16,1', 'iPad16,2', // mini A17 Pro
    };
    return minis.contains(id) ? 326 / 2 : 264 / 2;
  }
  if (id.startsWith('iPhone')) {
    const lcd326 = {
      'iPhone10,1', 'iPhone10,4', // 8
      'iPhone11,8', // XR
      'iPhone12,1', // 11
      'iPhone12,8', 'iPhone14,6', // SE 2ª e 3ª ger.
    };
    const minis = {'iPhone13,1', 'iPhone14,4'}; // 12 mini, 13 mini
    if (lcd326.contains(id)) return 326 / 2;
    if (minis.contains(id)) return 476 / 3;
    final major = int.tryParse(id.substring(6).split(',').first) ?? 0;
    // XS em diante (OLED): 458–460 ppi @3x. Diferença < 0,5 %.
    if (major >= 11) return 460 / 3;
  }
  return null;
}
