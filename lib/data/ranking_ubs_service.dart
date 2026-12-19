import 'dart:convert';

import 'package:http/http.dart' as http;

class UbsRanking {
  final String id;
  final String nome;
  final String bairro;
  final double distanciaKm;
  final int lotacaoPct;
  final double score;

  const UbsRanking({
    required this.id,
    required this.nome,
    required this.bairro,
    required this.distanciaKm,
    required this.lotacaoPct,
    required this.score,
  });

  factory UbsRanking.fromJson(Map<String, dynamic> json) => UbsRanking(
        id: json['id'].toString(),
        nome: json['nome'] as String,
        bairro: (json['bairro'] ?? '') as String,
        distanciaKm: (json['distancia_km'] as num).toDouble(),
        lotacaoPct: (json['lotacao_pct'] as num).toInt(),
        score: (json['score'] as num).toDouble(),
      );

  /// Texto curto para exibir na lista.
  String get lotacaoTexto {
    if (lotacaoPct < 40) return 'Lotação baixa ($lotacaoPct%)';
    if (lotacaoPct < 70) return 'Lotação moderada ($lotacaoPct%)';
    return 'Lotação alta ($lotacaoPct%)';
  }
}

class RankingUbsException implements Exception {
  final String mensagem;
  const RankingUbsException(this.mensagem);
  @override
  String toString() => mensagem;
}

class RankingUbsService {
  RankingUbsService._();

  /// Definida no build: --dart-define=API_UBS_URL=https://xxxx.lambda-url...
  static const String _baseUrl =
      String.fromEnvironment('API_UBS_URL', defaultValue: '');

  static bool get configurado => _baseUrl.isNotEmpty;

  static Future<List<UbsRanking>> buscar({
    required double latitude,
    required double longitude,
    int limite = 5,
    Duration timeout = const Duration(seconds: 8),
    http.Client? client,
  }) async {
    if (!configurado) {
      throw const RankingUbsException('API de ranking não configurada.');
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'lat': latitude.toStringAsFixed(6),
      'lon': longitude.toStringAsFixed(6),
      'limite': limite.toString(),
    });

    final c = client ?? http.Client();
    try {
      final resp = await c.get(uri).timeout(timeout);
      if (resp.statusCode != 200) {
        throw RankingUbsException('Erro ${resp.statusCode} ao buscar UBS.');
      }
      final dados =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      return (dados['ranking'] as List<dynamic>)
          .map((e) => UbsRanking.fromJson(e as Map<String, dynamic>))
          .toList();
    } on RankingUbsException {
      rethrow;
    } catch (_) {
      // Timeout, CORS, sem rede ou JSON inválido.
      throw const RankingUbsException(
          'Não foi possível carregar o ranking agora.');
    } finally {
      if (client == null) c.close();
    }
  }
}
