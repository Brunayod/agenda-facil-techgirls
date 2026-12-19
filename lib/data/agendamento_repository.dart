import 'package:flutter/foundation.dart';

import '../models/agendamento.dart';
import '../models/unidade.dart';
import 'catalogo.dart';
import 'erros.dart';
import 'mock_dados.dart';
import 'paciente_repository.dart';

/// Repositório (singleton) dos agendamentos do paciente com sessão ativa.
///
/// Versão de demonstração: os agendamentos ficam EM MEMÓRIA (dados 100%
/// fictícios), separados por CPF. Ao recarregar a página, voltam ao início.
/// É um [ChangeNotifier]: telas com `ListenableBuilder` são reconstruídas ao
/// adicionar, cancelar ou reagendar. As regras que antes eram dos triggers do
/// banco (horário futuro, dia útil, sem horário repetido) são aplicadas aqui.
class AgendamentoRepository extends ChangeNotifier {
  AgendamentoRepository._();

  static final AgendamentoRepository instance = AgendamentoRepository._();

  /// "Banco" em memória: agendamentos por CPF.
  static final Map<String, List<Agendamento>> _banco = {};
  static int _sequencia = 0;

  final List<Agendamento> _itens = [];
  String? _cpf;

  /// Carrega os agendamentos do paciente da sessão. A conta de demonstração
  /// já começa com alguns agendamentos fictícios.
  Future<void> carregar() async {
    final cpf = PacienteRepository.instance.paciente.cpf;
    _cpf = cpf;
    final salvos = _banco.putIfAbsent(
      cpf,
      () => cpf == MockDados.cpf ? _semente() : <Agendamento>[],
    );
    _itens
      ..clear()
      ..addAll(salvos);
    notifyListeners();
  }

  /// Esquece os dados da tela (ao sair). Os agendamentos continuam no
  /// "banco" em memória até recarregar a página.
  void limpar() {
    _itens.clear();
    _cpf = null;
    notifyListeners();
  }

  /// Apaga de vez os agendamentos de um CPF (exclusão de conta).
  void excluirDados(String cpf) => _banco.remove(cpf);

  /// Agendamentos confirmados, do mais próximo para o mais distante.
  List<Agendamento> get ativos {
    final lista = _itens.where((a) => a.estaAtivo).toList()
      ..sort((a, b) => a.dataHora.compareTo(b.dataHora));
    return List.unmodifiable(lista);
  }

  /// Realizados, cancelados e faltas, do mais recente para o mais antigo.
  List<Agendamento> get historico {
    final lista = _itens.where((a) => !a.estaAtivo).toList()
      ..sort((a, b) => b.dataHora.compareTo(a.dataHora));
    return List.unmodifiable(lista);
  }

  Agendamento? porProtocolo(String protocolo) {
    for (final item in _itens) {
      if (item.protocolo == protocolo) return item;
    }
    return null;
  }

  /// O horário precisa ser futuro e o usuário não pode ter outro agendamento
  /// ativo exatamente na mesma data e hora.
  bool horarioDisponivel(DateTime dataHora, {String? ignorarProtocolo}) {
    if (!dataHora.isAfter(DateTime.now())) return false;
    return !_itens.any(
      (a) =>
          a.estaAtivo &&
          a.protocolo != ignorarProtocolo &&
          a.dataHora == dataHora,
    );
  }

  Future<Agendamento> adicionar({
    required TipoAtendimento tipo,
    required String servico,
    required Unidade unidade,
    required DateTime dataHora,
  }) async {
    if (_cpf == null) throw const ErroApp('Sessão expirada. Entre de novo.');
    _validar(dataHora);

    final novo = Agendamento(
      protocolo: _novoProtocolo(),
      tipo: tipo,
      servico: servico,
      unidade: unidade,
      profissional:
          Catalogo.profissionalPara(tipo, servico, unidade: unidade),
      dataHora: dataHora,
      status: _statusAtivo,
      orientacoes: Catalogo.orientacoesPara(tipo, servico),
    );

    _itens.add(novo);
    _persistir();
    notifyListeners();
    return novo;
  }

  /// Move o agendamento para o histórico com status "Cancelado".
  Future<void> cancelar(String protocolo) async {
    final indice = _itens.indexWhere((a) => a.protocolo == protocolo);
    if (indice < 0) return;
    _itens[indice] =
        _copiar(_itens[indice], status: StatusAgendamento.cancelado);
    _persistir();
    notifyListeners();
  }

  Future<void> reagendar(String protocolo, DateTime novaDataHora) async {
    final indice = _itens.indexWhere((a) => a.protocolo == protocolo);
    if (indice < 0) return;
    _validar(novaDataHora, ignorarProtocolo: protocolo);
    _itens[indice] = _copiar(_itens[indice], dataHora: novaDataHora);
    _persistir();
    notifyListeners();
  }

  // ----- Internos -----

  void _validar(DateTime dataHora, {String? ignorarProtocolo}) {
    if (!dataHora.isAfter(DateTime.now())) {
      throw const ErroApp('Escolha um horário futuro.');
    }
    if (dataHora.weekday == DateTime.saturday ||
        dataHora.weekday == DateTime.sunday) {
      throw const ErroApp('Agendamentos só em dias úteis.');
    }
    if (!horarioDisponivel(dataHora, ignorarProtocolo: ignorarProtocolo)) {
      throw const ErroApp('Você já tem um agendamento nesse horário.');
    }
  }

  void _persistir() {
    final cpf = _cpf;
    if (cpf != null) _banco[cpf] = List.of(_itens);
  }

  static String _novoProtocolo() =>
      'AF${DateTime.now().year}${(++_sequencia).toString().padLeft(5, '0')}';

  static Agendamento _copiar(
    Agendamento a, {
    DateTime? dataHora,
    StatusAgendamento? status,
  }) =>
      Agendamento(
        protocolo: a.protocolo,
        tipo: a.tipo,
        servico: a.servico,
        unidade: a.unidade,
        profissional: a.profissional,
        dataHora: dataHora ?? a.dataHora,
        status: status ?? a.status,
        orientacoes: a.orientacoes,
      );

  /// Status de um agendamento recém-criado (o que `estaAtivo` considera
  /// ativo). Descoberto pelo próprio modelo para não depender do nome do
  /// valor do enum; se preferir, troque por `StatusAgendamento.<nome>`.
  static StatusAgendamento get _statusAtivo {
    for (final s in StatusAgendamento.values) {
      final teste = Agendamento(
        protocolo: '',
        tipo: TipoAtendimento.consulta,
        servico: '',
        unidade: Catalogo.unidades.first,
        profissional: '',
        dataHora: DateTime.now(),
        status: s,
        orientacoes: const [],
      );
      if (teste.estaAtivo) return s;
    }
    return StatusAgendamento.values.first;
  }

  /// Agendamentos fictícios da conta de demonstração.
  static List<Agendamento> _semente() {
    final dias = Catalogo.proximosDias(quantidade: 4);

    Agendamento criar({
      required TipoAtendimento tipo,
      required String servico,
      required String unidadeId,
      required DateTime dataHora,
      required StatusAgendamento status,
    }) {
      final unidade = Catalogo.unidadePorId(unidadeId);
      return Agendamento(
        protocolo: _novoProtocolo(),
        tipo: tipo,
        servico: servico,
        unidade: unidade,
        profissional:
            Catalogo.profissionalPara(tipo, servico, unidade: unidade),
        dataHora: dataHora,
        status: status,
        orientacoes: Catalogo.orientacoesPara(tipo, servico),
      );
    }

    final ativo = _statusAtivo;
    final passado = DateTime.now().subtract(const Duration(days: 10));

    return [
      criar(
        tipo: TipoAtendimento.consulta,
        servico: 'Clínica Médica',
        unidadeId: 'vila-mariana',
        dataHora: DateTime(dias[2].year, dias[2].month, dias[2].day, 9, 30),
        status: ativo,
      ),
      criar(
        tipo: TipoAtendimento.exame,
        servico: 'Hemograma completo',
        unidadeId: 'santa-cecilia',
        dataHora: DateTime(dias[3].year, dias[3].month, dias[3].day, 8, 0),
        status: ativo,
      ),
      criar(
        tipo: TipoAtendimento.consulta,
        servico: 'Clínica Médica',
        unidadeId: 'republica',
        dataHora:
            DateTime(passado.year, passado.month, passado.day, 14, 0),
        status: StatusAgendamento.cancelado,
      ),
    ];
  }
}
