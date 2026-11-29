import 'models.dart';

/// Reserva con su tipo de entrada y evento ya resueltos (para listas).
typedef TicketVista = ({Reserva reserva, TipoEntrada entrada, Evento evento});

/// Evento de la vista `v_evento`, con el precio mínimo y la afinidad que ya
/// calcula la base. La afinidad es null si el usuario apagó la personalización.
typedef EventoVista = ({Evento evento, int precioMinimo, int? afinidad});

/// Los catálogos que la app carga una sola vez al entrar.
typedef Catalogo = ({
  List<Categoria> categorias,
  List<Ciudad> ciudades,
  List<Etiqueta> etiquetas,
  List<Organizador> organizadores,
  List<SerieEvento> series,
});
