import 'package:flutter/material.dart';

/// Cartão exibido após o agendamento: resumo + checklist de documentos.
class ResumoPreConsultaCard extends StatefulWidget {
  final DateTime dataHora;
  final String unidadeNome;
  final String? endereco;

  const ResumoPreConsultaCard({
    super.key,
    required this.dataHora,
    required this.unidadeNome,
    this.endereco,
  });

  @override
  State<ResumoPreConsultaCard> createState() => _ResumoPreConsultaCardState();
}

class _ResumoPreConsultaCardState extends State<ResumoPreConsultaCard> {
  bool _documentoFoto = false;
  bool _cartaoSus = false;

  String _dois(int n) => n.toString().padLeft(2, '0');

  String get _dataTexto =>
      '${_dois(widget.dataHora.day)}/${_dois(widget.dataHora.month)}/${widget.dataHora.year}';

  String get _horaTexto =>
      '${_dois(widget.dataHora.hour)}:${_dois(widget.dataHora.minute)}';

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final completo = _documentoFoto && _cartaoSus;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_available, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Resumo da sua consulta',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _linha(Icons.calendar_today, 'Data', _dataTexto),
            _linha(Icons.schedule, 'Horário', _horaTexto),
            _linha(Icons.local_hospital, 'Unidade (fictícia)',
                widget.unidadeNome),
            if (widget.endereco != null)
              _linha(Icons.place, 'Endereço (fictício)', widget.endereco!),
            const SizedBox(height: 12),
            Text('Leve no dia:',
                style: tema.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _documentoFoto,
              onChanged: (v) => setState(() => _documentoFoto = v ?? false),
              title: const Text('Documento com foto'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _cartaoSus,
              onChanged: (v) => setState(() => _cartaoSus = v ?? false),
              title: const Text('Cartão SUS'),
            ),
            if (completo)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('Tudo pronto! Chegue com antecedência.',
                          style: tema.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Dados fictícios. Este aplicativo não substitui a orientação de '
              'um profissional de saúde.',
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _linha(IconData icone, String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$rotulo: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: valor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
