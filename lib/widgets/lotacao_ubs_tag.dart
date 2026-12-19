import 'package:flutter/material.dart';

import '../data/catalogo.dart';

/// Linha com a lotação estimada da UBS (dados fictícios da AWS Lambda).
/// Não mostra nada quando o ranking da Lambda não está disponível.
class LotacaoUbsTag extends StatelessWidget {
  const LotacaoUbsTag({super.key, required this.unidadeId});

  final String unidadeId;

  @override
  Widget build(BuildContext context) {
    final pct = Catalogo.lotacaoDe(unidadeId);
    final texto = Catalogo.lotacaoTextoDe(unidadeId);
    if (pct == null || texto == null) return const SizedBox.shrink();

    final cor = pct < 40
        ? const Color(0xFF1B6E3C)
        : pct < 70
            ? const Color(0xFF8A5A00)
            : const Color(0xFFB3261E);

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      child: Row(
        children: [
          Icon(Icons.groups_outlined, size: 18, color: cor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$texto · estimativa fictícia',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
