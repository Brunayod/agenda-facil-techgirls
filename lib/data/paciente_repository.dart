import 'package:flutter/foundation.dart';

import '../models/paciente.dart';

/// Repositório (singleton) dos dados do paciente com sessão ativa.
///
/// Versão de demonstração: tudo fica EM MEMÓRIA (dados 100% fictícios, sem
/// banco externo). É um [ChangeNotifier]: as telas reagem com
/// `ListenableBuilder`. Ao recarregar a página, os dados voltam ao início.
class PacienteRepository extends ChangeNotifier {
  PacienteRepository._();

  static final PacienteRepository instance = PacienteRepository._();

  Paciente? _paciente;

  bool get temPaciente => _paciente != null;

  /// Paciente com sessão ativa. Só use depois do login.
  Paciente get paciente {
    final atual = _paciente;
    if (atual == null) {
      throw StateError('Nenhum paciente carregado. Faça login primeiro.');
    }
    return atual;
  }

  /// Define o paciente da sessão (chamado pela [SessaoRepository] no login).
  void definir(Paciente paciente) {
    _paciente = paciente;
    notifyListeners();
  }

  /// Mantido por compatibilidade: os dados já estão em memória.
  Future<void> carregar() async {
    if (_paciente == null) throw StateError('Sem sessão ativa.');
    notifyListeners();
  }

  /// Esquece os dados (ao sair ou excluir a conta).
  void limpar() {
    _paciente = null;
    notifyListeners();
  }

  /// Substitui os dados editáveis (formulário "Editar dados" e preferências).
  /// CPF, CNS e data de nascimento devem permanecer os mesmos.
  Future<void> atualizar(Paciente novo) async {
    if (_paciente == null) throw StateError('Sem sessão ativa.');
    _paciente = novo;
    notifyListeners();
  }

  // ----- Alergias e condições -----

  /// Devolve `false` se o texto for vazio ou já existir na lista.
  Future<bool> adicionarAlergia(String item) async {
    final texto = item.trim();
    if (texto.isEmpty || _contem(paciente.alergias, texto)) return false;
    await atualizar(paciente.copyWith(alergias: [...paciente.alergias, texto]));
    return true;
  }

  Future<void> removerAlergia(String item) => atualizar(
        paciente.copyWith(
          alergias: paciente.alergias.where((a) => a != item).toList(),
        ),
      );

  /// Devolve `false` se o texto for vazio ou já existir na lista.
  Future<bool> adicionarCondicao(String item) async {
    final texto = item.trim();
    if (texto.isEmpty || _contem(paciente.condicoes, texto)) return false;
    await atualizar(
      paciente.copyWith(condicoes: [...paciente.condicoes, texto]),
    );
    return true;
  }

  Future<void> removerCondicao(String item) => atualizar(
        paciente.copyWith(
          condicoes: paciente.condicoes.where((c) => c != item).toList(),
        ),
      );

  // ----- Preferências -----

  Future<void> definirLembretes(bool ativos) =>
      atualizar(paciente.copyWith(lembretesAtivos: ativos));

  Future<void> definirTamanhoTexto(TamanhoTexto tamanho) =>
      atualizar(paciente.copyWith(tamanhoTexto: tamanho));

  static bool _contem(List<String> lista, String texto) {
    final alvo = texto.toLowerCase();
    return lista.any((item) => item.toLowerCase() == alvo);
  }
}
