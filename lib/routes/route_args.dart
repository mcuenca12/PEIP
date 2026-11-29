import 'package:flutter/material.dart';

import '../model/models.dart';
import '../model/vistas.dart';

// lo que recibe /evento: el evento y los callbacks hacia MainScreen
class DetalleArgs {
  final Evento evento;
  final List<TipoEntrada> entradas;
  // Resueltos por MainScreen, que es dueña de los catálogos: la Screen de
  // detalle no consulta nada, solo reparte.
  final Categoria categoria;
  final String ciudadNombre;
  final String organizadorNombre;
  final String? serieNombre;
  final String? edicionAnteriorTitulo;
  final List<Etiqueta> etiquetas;
  final bool guardado;
  final bool esPropio;
  final int? porcentajeAfinidad;
  final VoidCallback onToggleGuardado;
  final void Function(int idEntrada, int cantidad) onReservar;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const DetalleArgs({
    required this.evento,
    required this.entradas,
    required this.categoria,
    required this.ciudadNombre,
    required this.organizadorNombre,
    required this.serieNombre,
    required this.edicionAnteriorTitulo,
    required this.etiquetas,
    required this.guardado,
    required this.esPropio,
    required this.porcentajeAfinidad,
    required this.onToggleGuardado,
    required this.onReservar,
    required this.onEditar,
    required this.onEliminar,
  });
}

// resumen de la compra, onConfirmar es quien realmente crea la reserva
class PagoArgs {
  final String eventoTitulo;
  final TipoEntrada entrada;
  final int cantidad;
  final VoidCallback onConfirmar;

  const PagoArgs({
    required this.eventoTitulo,
    required this.entrada,
    required this.cantidad,
    required this.onConfirmar,
  });
}

class TicketArgs {
  final TicketVista ticket;
  final VoidCallback onCancelar;

  const TicketArgs({required this.ticket, required this.onCancelar});
}

class CrearEventoArgs {
  final Evento? evento;
  final List<TipoEntrada> entradasActuales;
  final List<Evento> edicionesAnteriores;
  final List<Categoria> categorias;
  final List<Ciudad> ciudades;
  final List<Etiqueta> etiquetas;
  // El organizador de la cuenta, para que un evento nuevo quede a su nombre.
  final int idOrganizador;
  final List<TipoEntrada> Function(int idEvento) entradasDe;
  final void Function(Evento evento, List<TipoEntrada> entradas) onGuardar;

  const CrearEventoArgs({
    required this.evento,
    required this.entradasActuales,
    required this.edicionesAnteriores,
    required this.categorias,
    required this.ciudades,
    required this.etiquetas,
    required this.idOrganizador,
    required this.entradasDe,
    required this.onGuardar,
  });
}
