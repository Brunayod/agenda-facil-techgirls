import '../models/paciente.dart';

/// Dados 100% FICTÍCIOS usados no modo demonstração (sem banco externo).
/// Nenhum nome, documento ou dado de saúde aqui é real.
abstract final class MockDados {
  static const cpf = '00000000000';
  static const cns = '000000000000000';
  static const senha = 'demo1234';
  static const email = 'paciente.demo@example.com';

  /// Código fixo aceito na recuperação de senha de demonstração.
  static const codigoRecuperacao = '123456';

  static Paciente pacienteDemo() => Paciente(
        nome: 'Maria Exemplo da Silva',
        cns: cns,
        cpf: cpf,
        dataNascimento: DateTime(1990, 5, 14),
        tipoSanguineo: 'O+',
        telefone: '(11) 90000-0000',
        email: email,
        endereco: 'Rua Exemplo, 100 - Bairro Fictício, São Paulo - SP',
        unidadeReferenciaId: 'vila-mariana',
        alergias: const ['Poeira (exemplo)'],
        condicoes: const ['Rinite (exemplo)'],
        lembretesAtivos: true,
        tamanhoTexto: TamanhoTexto.normal,
      );
}
