import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../data/agendamento_repository.dart';
import '../data/catalogo.dart';
import '../data/erros.dart';
import '../models/agendamento.dart';
import '../models/unidade.dart';
import '../widgets/app_background.dart';
import '../widgets/app_header.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/botao_app.dart';
import '../widgets/lotacao_ubs_tag.dart';
import '../widgets/opcao_chip.dart';
import '../widgets/resumo_pre_consulta_card.dart';
import '../widgets/seletor_data_hora.dart';
import '../widgets/tile_unidade.dart';
import '../widgets/tipo_atendimento_icone.dart';

/// Formulário de novo agendamento. Ao confirmar, mostra o resumo
/// pré-consulta e fecha devolvendo o [Agendamento] criado (ou `null` se o
/// usuário voltar sem confirmar).
///
/// Com [unidadeInicial] a UBS já vem selecionada e só aparecem os tipos de
/// atendimento que ela oferece.
class NovoAgendamentoScreen extends StatefulWidget {
  const NovoAgendamentoScreen({super.key, this.unidadeInicial});

  final Unidade? unidadeInicial;

  @override
  State<NovoAgendamentoScreen> createState() => _NovoAgendamentoScreenState();
}

class _NovoAgendamentoScreenState extends State<NovoAgendamentoScreen> {
  TipoAtendimento? _tipo;
  String? _servico;
  Unidade? _unidade;
  DateTime? _dataHora;

  @override
  void initState() {
    super.initState();
    _unidade = widget.unidadeInicial;
  }

  bool get _completo =>
      _tipo != null &&
      _servico != null &&
      _unidade != null &&
      _dataHora != null;

  /// Um tipo só pode ser escolhido se a unidade (quando já escolhida) o oferece.
  bool _tipoDisponivel(TipoAtendimento tipo) =>
      _unidade == null || _unidade!.oferece(tipo);

  void _selecionarTipo(TipoAtendimento tipo) {
    if (tipo == _tipo) return;
    setState(() {
      _tipo = tipo;
      _servico = null; // os serviços dependem do tipo
    });
  }

  void _selecionarUnidade(Unidade unidade) {
    setState(() {
      _unidade = unidade;
      final tipo = _tipo;
      final servico = _servico;
      if (tipo != null &&
          servico != null &&
          !Catalogo.servicosDe(tipo, unidade: unidade).contains(servico)) {
        _servico = null; // a unidade não atende esse serviço
      }
    });
  }

  Future<void> _confirmar() async {
    final tipo = _tipo;
    final servico = _servico;
    final unidade = _unidade;
    final dataHora = _dataHora;
    if (tipo == null ||
        servico == null ||
        unidade == null ||
        dataHora == null) {
      return;
    }

    final repo = AgendamentoRepository.instance;
    if (!repo.horarioDisponivel(dataHora)) {
      AppSnackBar.mostrar(
        ScaffoldMessenger.of(context),
        'Esse horário não está mais disponível. Escolha outro.',
        icone: Icons.info_outline,
      );
      return;
    }

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final novo = await repo.adicionar(
        tipo: tipo,
        servico: servico,
        unidade: unidade,
        dataHora: dataHora,
      );
      if (!mounted) return;

      // Cartão de resumo pré-consulta (reduz faltas: data, unidade e
      // documentos para levar).
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _ResumoDialog(agendamento: novo),
      );
      navigator.pop(novo);
    } catch (erro) {
      AppSnackBar.mostrar(
        messenger,
        mensagemDeErro(erro),
        icone: Icons.error_outline,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipo = _tipo;
    final inferior = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackground()),
          Positioned.fill(
            child: Column(
              children: [
                AppHeader(
                  titulo: 'Novo agendamento',
                  subtitulo: widget.unidadeInicial?.nome,
                  onVoltar: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    children: [
                      _Secao(
                        numero: 1,
                        titulo: 'Tipo de atendimento',
                        child: _GradeTipos(
                          selecionado: tipo,
                          disponivel: _tipoDisponivel,
                          onSelecionar: _selecionarTipo,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _Secao(
                        numero: 2,
                        titulo: tipo?.rotuloServico ?? 'Especialidade / serviço',
                        child: tipo == null
                            ? Text(
                                'Escolha o tipo de atendimento primeiro.',
                                style: AppText.formAjuda,
                              )
                            : Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final servico in Catalogo.servicosDe(
                                    tipo,
                                    unidade: _unidade,
                                  ))
                                    OpcaoChip(
                                      rotulo: servico,
                                      selecionado: _servico == servico,
                                      onTap: () =>
                                          setState(() => _servico = servico),
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 24),
                      _Secao(
                        numero: 3,
                        titulo: 'Unidade',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (Catalogo.rankingDaLambda)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  'Ordenadas por proximidade e lotação '
                                  'estimada (localização fictícia).',
                                  style: AppText.formAjuda,
                                ),
                              ),
                            // buscarUnidades() já segue a ordem do ranking.
                            for (final unidade in Catalogo.buscarUnidades())
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TileUnidade(
                                      unidade: unidade,
                                      selecionada: _unidade?.id == unidade.id,
                                      motivoIndisponivel:
                                          tipo != null && !unidade.oferece(tipo)
                                              ? 'Não oferece ${tipo.rotulo}'
                                              : null,
                                      onTap: () => _selecionarUnidade(unidade),
                                    ),
                                    LotacaoUbsTag(unidadeId: unidade.id),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Secao(
                        numero: 4,
                        titulo: 'Data e horário',
                        child: SeletorDataHora(
                          onChanged: (valor) =>
                              setState(() => _dataHora = valor),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + inferior),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x1A173B68),
                        blurRadius: 12,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: BotaoApp(
                    rotulo: 'Confirmar Agendamento',
                    icone: Icons.check,
                    onPressed: _completo ? _confirmar : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Diálogo exibido logo após o agendamento, com o resumo pré-consulta.
class _ResumoDialog extends StatelessWidget {
  const _ResumoDialog({required this.agendamento});

  final Agendamento agendamento;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Agendamento confirmado!',
                        style: AppText.formSecao,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                'Protocolo: ${agendamento.protocolo}',
                style: AppText.formAjuda,
              ),
            ),
            ResumoPreConsultaCard(
              dataHora: agendamento.dataHora,
              unidadeNome: agendamento.unidade.nome,
              endereco: agendamento.unidade.endereco,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: BotaoApp(
                rotulo: 'Concluir',
                icone: Icons.check,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Título numerado + conteúdo de uma etapa do formulário.
class _Secao extends StatelessWidget {
  const _Secao({
    required this.numero,
    required this.titulo,
    required this.child,
  });

  final int numero;
  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.azulPrimario,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$numero',
                style: AppText.opcao(Colors.white, peso: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(titulo, style: AppText.formSecao),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

/// Grade 2x2 com os tipos de atendimento.
class _GradeTipos extends StatelessWidget {
  const _GradeTipos({
    required this.selecionado,
    required this.disponivel,
    required this.onSelecionar,
  });

  final TipoAtendimento? selecionado;
  final bool Function(TipoAtendimento) disponivel;
  final ValueChanged<TipoAtendimento> onSelecionar;

  @override
  Widget build(BuildContext context) {
    const tipos = TipoAtendimento.values;

    Widget linha(TipoAtendimento a, TipoAtendimento b) {
      Widget tile(TipoAtendimento tipo) => Expanded(
            child: _TileTipo(
              tipo: tipo,
              selecionado: selecionado == tipo,
              habilitado: disponivel(tipo),
              onTap: () => onSelecionar(tipo),
            ),
          );

      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [tile(a), const SizedBox(width: 10), tile(b)],
        ),
      );
    }

    return Column(
      children: [
        linha(tipos[0], tipos[1]),
        const SizedBox(height: 10),
        linha(tipos[2], tipos[3]),
      ],
    );
  }
}

class _TileTipo extends StatelessWidget {
  const _TileTipo({
    required this.tipo,
    required this.selecionado,
    required this.habilitado,
    required this.onTap,
  });

  final TipoAtendimento tipo;
  final bool selecionado;
  final bool habilitado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ativo = selecionado && habilitado;

    return Semantics(
      button: true,
      selected: selecionado,
      enabled: habilitado,
      label: habilitado
          ? tipo.rotulo
          : '${tipo.rotulo}, não oferecido nesta unidade',
      excludeSemantics: true,
      child: Material(
        color: !habilitado
            ? AppColors.fundo
            : (ativo ? AppColors.azulAbaInativa : Colors.white),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: ativo ? AppColors.azulPrimario : AppColors.azulBordaCard,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: habilitado ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: habilitado ? 1 : 0.4,
                  child: SvgPicture.asset(tipo.icone, width: 44, height: 44),
                ),
                const SizedBox(height: 6),
                Text(
                  tipo.rotulo,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppText.opcao(
                    habilitado ? AppColors.azulEscuro : AppColors.iconeInativo,
                    peso: ativo ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
