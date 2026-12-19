import 'erros.dart';
import 'mock_dados.dart';
import 'sessao_repository.dart';

/// Recuperação de senha SIMULADA (demonstração): nenhum e-mail é enviado.
/// O código aceito é sempre [MockDados.codigoRecuperacao] (123456).
class RecuperacaoSenha {
  String? _email;
  bool _verificado = false;

  bool get codigoVerificado => _verificado;

  Future<void> enviarCodigo(String email) async {
    _email = email.trim().toLowerCase();
    _verificado = false;
  }

  Future<void> verificarCodigo(String email, String codigo) async {
    if (codigo.trim() != MockDados.codigoRecuperacao) {
      throw const ErroApp('Código inválido ou expirado. Confira ou reenvie.');
    }
    _email = email.trim().toLowerCase();
    _verificado = true;
  }

  Future<void> redefinir(String senha) async {
    final email = _email;
    if (!_verificado || email == null) {
      throw const ErroApp('Valide o código antes de redefinir sua senha.');
    }
    SessaoRepository.instance.redefinirSenhaPorEmail(email, senha);
    await encerrar();
  }

  Future<void> encerrar() async {
    _email = null;
    _verificado = false;
  }
}
