import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// resolver: 'kbs' | 'mbc' | 'sbs' | 'url' (resolver.dart가 재생 시점에 URL을 얻는 방식).
/// 'url'이면 code가 곧 m3u8 주소.
class Channel {
  final String id, name, resolver, code;

  /// 문자 참여 번호('#1077')와 요금 안내. 방송사 공식 페이지에서 확인된 채널만 있다.
  final String? sms, smsFee;
  const Channel({
    required this.id,
    required this.name,
    required this.resolver,
    required this.code,
    this.sms,
    this.smsFee,
  });

  factory Channel.fromJson(Map<String, dynamic> j) => Channel(
        id: j['id'] as String,
        name: j['name'] as String,
        resolver: j['resolver'] as String,
        code: j['code'] as String,
        sms: j['sms'] as String?,
        smsFee: j['smsFee'] as String?,
      );

  /// 방송국 키 ('kbs-2fm' → 'kbs').
  String get station => id.split('-').first;

  /// 방송국 공식 로고. 못 찾은 곳(SBS, TBS, BBS)은 null (앱은 색 타일).
  String? get logo => _logos[station];
}

const _logos = {
  'kbs': 'https://res.static.kbs.co.kr/favorite.png',
  'mbc': 'https://www.google.com/s2/favicons?domain=imbc.com&sz=256',
  'cbs': 'https://www.cbs.co.kr/data/cbs/upload/save/company/cbs16901960123237.png',
};

Future<List<Channel>> loadChannels() async {
  final raw = await rootBundle.loadString('assets/channels.json');
  return [
    for (final j in jsonDecode(raw) as List)
      Channel.fromJson(j as Map<String, dynamic>)
  ];
}
