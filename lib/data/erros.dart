import 'package:flutter/foundation.dart';

import 'ranking_ubs_service.dart';

/// Erro de regra do app, com mensagem pronta para mostrar ao usuário.
class ErroApp implements Exception {
  const ErroApp(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

const mensagemSemConexao =
    'Sem conexão com o servidor. Verifique sua internet e tente de novo.';

const mensagemSemCadastro = 'Não encontramos o cadastro desta conta.';

/// Converte qualquer erro (regra do app, ranking de UBS, etc.) em texto
/// amigável.
String mensagemDeErro(Object erro) {
  // A causa real aparece no console (não vai para o usuário).
  debugPrint('mensagemDeErro -> ${erro.runtimeType}: $erro');

  if (erro is ErroApp) return erro.mensagem;
  if (erro is RankingUbsException) return erro.mensagem;
  if (erro is StateError) return 'Sessão expirada. Entre de novo.';

  return 'Não foi possível concluir a operação. Tente novamente.';
}
