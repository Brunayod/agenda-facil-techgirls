import 'package:flutter/foundation.dart';

import '../models/paciente.dart';
import 'agendamento_repository.dart';
import 'erros.dart';
import 'mock_dados.dart';
import 'paciente_repository.dart';

class _Conta {
  _Conta(this.paciente, this.senha);

  Paciente paciente;
  String senha;
}

/// Repositório (singleton) da sessão.
///
/// Versão de demonstração: não há servidor nem banco. As contas ficam EM
/// MEMÓRIA (dados 100% fictícios) e somem ao recarregar a página. Existe uma
/// conta de demonstração pronta ([entrarComoDemo]) e é possível criar contas
/// novas em [cadastrar] durante a sessão do navegador.
/// Os métodos que podem falhar devolvem uma mensagem de erro (ou `null`).
class SessaoRepository extends ChangeNotifier {
  SessaoRepository._() {
    _contas[MockDados.cpf] = _Conta(MockDados.pacienteDemo(), MockDados.senha);
  }

  static final SessaoRepository instance = SessaoRepository._();

  /// Contas por CPF.
  final Map<String, _Conta> _contas = {};

  bool _logado = false;

  bool get logado => _logado;

  /// CPF (só dígitos) da conta logada.
  String? get cpfAtivo => PacienteRepository.instance.temPaciente
      ? PacienteRepository.instance.paciente.cpf
      : null;

  /// Não há sessão salva para restaurar. Mantido para o `main`.
  Future<void> inicializar() async {}

  /// Entra com CPF (11 dígitos) ou CNS (15 dígitos) e senha.
  Future<String?> entrar({
    required String identificador,
    required String senha,
  }) async {
    final digitos = identificador.replaceAll(RegExp(r'\D'), '');
    final conta = _buscar((p) => p.cpf == digitos || p.cns == digitos);
    if (conta == null || conta.senha != senha) {
      return 'CPF/CNS ou senha incorretos.';
    }
    return _iniciar(conta);
  }

  /// Cria a conta (em memória) de um novo paciente e já entra com ela.
  Future<String?> cadastrar({
    required Paciente paciente,
    required String senha,
  }) async {
    if (_buscar((p) => p.cpf == paciente.cpf) != null) {
      return 'Já existe uma conta com este CPF.';
    }
    if (_buscar((p) => p.cns == paciente.cns) != null) {
      return 'Já existe uma conta com este CNS.';
    }
    if (_buscar((p) => _mesmoEmail(p.email, paciente.email)) != null) {
      return 'Já existe uma conta com este e-mail.';
    }

    final conta = _Conta(paciente, senha);
    _contas[paciente.cpf] = conta;
    return _iniciar(conta);
  }

  /// Entra direto com a paciente de demonstração (dados fictícios).
  Future<String?> entrarComoDemo() async {
    final conta = _contas[MockDados.cpf];
    if (conta == null) return 'Conta de demonstração indisponível.';
    return _iniciar(conta);
  }

  /// Encerra a sessão. As alterações do perfil ficam guardadas em memória.
  Future<void> sair() async {
    final repo = PacienteRepository.instance;
    if (repo.temPaciente) {
      final atual = repo.paciente;
      _contas[atual.cpf]?.paciente = atual;
    }
    _limpar();
  }

  /// Exclui a conta e todos os dados (direito de exclusão da LGPD).
  /// Devolve uma mensagem de erro, ou `null` se deu certo.
  Future<String?> excluirConta() async {
    final cpf = cpfAtivo;
    if (cpf == null) return 'Sessão expirada. Entre de novo.';
    _contas.remove(cpf);
    AgendamentoRepository.instance.excluirDados(cpf);
    _limpar();
    return null;
  }

  /// Usado pela recuperação de senha simulada. Não revela se o e-mail existe.
  void redefinirSenhaPorEmail(String email, String novaSenha) {
    final conta = _buscar((p) => _mesmoEmail(p.email, email));
    if (conta == null) return;
    if (conta.senha == novaSenha) {
      throw const ErroApp('Escolha uma senha diferente da anterior.');
    }
    conta.senha = novaSenha;
  }

  // ----- Internos -----

  _Conta? _buscar(bool Function(Paciente p) criterio) {
    for (final conta in _contas.values) {
      if (criterio(conta.paciente)) return conta;
    }
    return null;
  }

  static bool _mesmoEmail(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();

  Future<String?> _iniciar(_Conta conta) async {
    try {
      PacienteRepository.instance.definir(conta.paciente);
      await AgendamentoRepository.instance.carregar();
    } catch (erro) {
      debugPrint('SessaoRepository: falha ao iniciar a sessão ($erro)');
      PacienteRepository.instance.limpar();
      return mensagemDeErro(erro);
    }
    _logado = true;
    notifyListeners();
    return null;
  }

  void _limpar() {
    // Primeiro troca a tela (AppRaiz volta ao login), depois apaga os dados.
    _logado = false;
    notifyListeners();
    PacienteRepository.instance.limpar();
    AgendamentoRepository.instance.limpar();
  }
}
