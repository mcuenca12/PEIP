import 'package:flutter/material.dart';

import '../model/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../utils/formato.dart';
import 'imagen_evento.dart';
import 'peip_badge.dart';

class ResultRow extends StatelessWidget {
  final Evento evento;
  final Categoria categoria;
  final int precioMinimo;
  final int? porcentajeAfinidad;
  final VoidCallback onTap;

  const ResultRow({
    super.key,
    required this.evento,
    required this.categoria,
    required this.precioMinimo,
    required this.onTap,
    this.porcentajeAfinidad,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ImagenEvento(
              imagenPath: evento.imagenPath,
              color: colorImagenEvento(evento.idEvento),
              width: 44,
              height: 44,
              borderRadius: BorderRadius.circular(10),
              child: Icon(
                iconoDe(categoria.icono),
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    evento.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${categoria.nombre} · ${fechaCorta(evento.fechaInicio)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (porcentajeAfinidad != null)
                  PeipBadge(
                    tipo: PeipBadgeType.match,
                    texto: '$porcentajeAfinidad%',
                  ),
                const SizedBox(height: 4),
                precioMinimo == 0
                    ? const PeipBadge(
                        tipo: PeipBadgeType.gratis,
                        texto: 'Gratis',
                      )
                    : Text(
                        precioTexto(precioMinimo),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
