import 'package:flutter/material.dart';

import '../model/models.dart';
import '../model/vistas.dart';
import '../pages/ajustes_page.dart';
import '../pages/explorar_page.dart';
import '../pages/guardados_page.dart';
import '../pages/mis_tickets_page.dart';
import '../routes/app_routes.dart';
import '../routes/route_args.dart';
import '../services/auth_service.dart';
import '../services/busqueda_service.dart';
import '../services/catalogo_service.dart';
import '../services/evento_service.dart';
import '../services/guardado_service.dart';
import '../services/perfil_service.dart';
import '../services/reserva_service.dart';
import '../widgets/widgets.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _titulos = ['Explorar', 'Guardados', 'Mis tickets', 'Ajustes'];

  int _tab = 0;
  String _consulta = '';
  int? _categoriaFiltro;
  bool _usuarioListo = false;
  int? _idRecienCreado;

  late Usuario _usuario;
  List<Evento> _eventos = [];
  List<TipoEntrada> _tiposEntrada = [];
  List<Reserva> _reservas = [];
  List<EventoGuardado> _guardados = [];
  List<BusquedaReciente> _busquedas = [];
  List<Categoria> _categorias = [];
  List<Ciudad> _ciudades = [];
  List<Etiqueta> _etiquetas = [];

  // La afinidad la calcula la base (v_evento.afinidad) y viene nula cuando el
  // usuario apagó la personalización. Se guarda por evento para no volver a
  // consultarla en cada construcción.
  final Map<int, int> _afinidad = {};

  // El organizador de la cuenta: lo crea el trigger al registrarse y es el
  // que decide qué eventos puede editar el usuario.
  int? _idOrganizador;

  // Resultado de la última búsqueda. Null significa que no hay consulta y se
  // muestran los recomendados.
  List<Evento>? _resultados;

  bool _perfilPedido = false;
  bool _errorPerfil = false;
  bool _cargando = true;
  bool _error = false;

  // Desde el login o el registro el usuario llega como argumento. Al abrir la
  // app con una sesión guardada no llega nada, y el perfil se carga con el id
  // de la sesión (guardia de sesión, SPEC-002).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_perfilPedido) return;
    _perfilPedido = true;
    final argumento = ModalRoute.of(context)!.settings.arguments;
    if (argumento is Usuario) {
      _usuario = argumento;
      _usuarioListo = true;
      _cargarTodo();
    } else {
      _cargarPerfil();
    }
  }

  Future<void> _cargarPerfil() async {
    final auth = AuthService();
    final idUsuario = auth.idUsuarioActual;
    if (idUsuario == null) {
      // Sin sesión no se puede estar aquí: de vuelta al login.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _irAlLogin();
      });
      return;
    }
    try {
      final usuario = await PerfilService().cargar(
        idUsuario,
        email: auth.emailActual ?? '',
      );
      if (!mounted) return;
      setState(() {
        _usuario = usuario;
        _usuarioListo = true;
        _errorPerfil = false;
      });
      await _cargarTodo();
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorPerfil = true);
    }
  }

  // Una sola carga para todo lo que la pantalla necesita. Si cualquiera de
  // las consultas falla se muestra el estado de error completo: media
  // pantalla con datos y media vacía sería peor que no mostrar nada.
  Future<void> _cargarTodo() async {
    setState(() {
      _cargando = true;
      _error = false;
      // Una recarga vuelve a los recomendados: los resultados anteriores
      // pueden referirse a eventos que ya no existen.
      _consulta = '';
      _resultados = null;
    });
    try {
      final eventos = EventoService();
      final catalogo = await CatalogoService().cargar();
      final vistas = await eventos.listar();
      final entradas = await eventos.entradas();
      final idOrganizador = await eventos.miOrganizador();
      final guardados = await GuardadoService().listar();
      final reservas = await ReservaService().listar();
      final busquedas = await BusquedaService().listar();
      if (!mounted) return;
      setState(() {
        _categorias = catalogo.categorias;
        _ciudades = catalogo.ciudades;
        _etiquetas = catalogo.etiquetas;
        _idOrganizador = idOrganizador;
        _eventos = [for (final v in vistas) v.evento];
        _afinidad
          ..clear()
          ..addEntries(
            vistas
                .where((v) => v.afinidad != null)
                .map((v) => MapEntry(v.evento.idEvento, v.afinidad!)),
          );
        _tiposEntrada = entradas;
        _guardados = guardados;
        _reservas = reservas;
        _busquedas = busquedas;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = true;
      });
    }
  }

  void _reintentarPerfil() {
    setState(() => _errorPerfil = false);
    _cargarPerfil();
  }

  Categoria _categoriaDe(int id) => _categorias.firstWhere((c) => c.idCategoria == id);

  Ciudad _ciudadDe(int id) => _ciudades.firstWhere((c) => c.idCiudad == id);

  // reduce falla con lista vacia, y un evento puede llegar sin entradas
  int _precioMinimoDe(int idEvento) {
    final precios = _entradasDe(idEvento).map((t) => t.precio);
    return precios.isEmpty ? 0 : precios.reduce((a, b) => a < b ? a : b);
  }

  List<Evento> get _vigentes => _eventos.where((e) => e.estado != 'cancelado').toList();

  List<Evento> get _porCategoria => _categoriaFiltro == null
      ? _vigentes
      : _vigentes.where((e) => e.idCategoria == _categoriaFiltro).toList();

  // recomendar_eventos ya devuelve la lista ordenada por afinidad y fecha, así
  // que aquí solo se sube el recién creado, que de otro modo cae al final.
  List<Evento> get _recomendados {
    final lista = List<Evento>.of(_porCategoria);
    final idx = lista.indexWhere((e) => e.idEvento == _idRecienCreado);
    if (idx <= 0) return lista;
    return [lista.removeAt(idx), ...lista];
  }

  // Sin consulta se muestran los recomendados. Con consulta, lo que devolvió
  // buscar_eventos; si no devolvió nada, los tres eventos más cercanos, y la
  // nota de la pantalla avisa que la coincidencia no es exacta.
  ({List<Evento> eventos, bool coincidenciaExacta}) get _resultadoBusqueda {
    final encontrados = _resultados;
    if (encontrados == null) {
      return (eventos: _recomendados, coincidenciaExacta: true);
    }
    if (encontrados.isNotEmpty) {
      return (eventos: encontrados, coincidenciaExacta: true);
    }
    return (eventos: _recomendados.take(3).toList(), coincidenciaExacta: false);
  }

  List<BusquedaReciente> get _busquedasDelUsuario =>
      (_busquedas.where((b) => b.idUsuario == _usuario.idUsuario).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha)));

  Future<void> _buscar(String texto) async {
    final t = texto.trim();
    if (t.isEmpty) {
      setState(() {
        _consulta = '';
        _resultados = null;
      });
      return;
    }
    setState(() => _consulta = t);
    try {
      final vistas = await EventoService().buscar(t);
      await BusquedaService().registrar(t);
      final busquedas = await BusquedaService().listar();
      if (!mounted) return;
      setState(() {
        _resultados = [for (final v in vistas) v.evento];
        _busquedas = busquedas;
      });
    } catch (_) {
      if (!mounted) return;
      _avisar('No pudimos buscar. Revisa tu conexión.');
    }
  }

  void _avisar(String mensaje) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));

  void _borrarBusqueda(int id) => setState(() => _busquedas.removeWhere((b) => b.idBusqueda == id));

  void _toggleCategoriaFiltro(int id) =>
      setState(() => _categoriaFiltro = _categoriaFiltro == id ? null : id);

  bool _estaGuardado(int idEvento) =>
      _guardados.any((g) => g.idUsuario == _usuario.idUsuario && g.idEvento == idEvento);

  void _toggleGuardado(int idEvento) {
    final uid = _usuario.idUsuario;
    setState(() {
      final antes = _guardados.length;
      _guardados.removeWhere((g) => g.idUsuario == uid && g.idEvento == idEvento);
      if (_guardados.length == antes) {
        _guardados.add(EventoGuardado(uid, idEvento, DateTime.now()));
      }
    });
  }

  List<Evento> get _misGuardados => _guardados
      .where((g) => g.idUsuario == _usuario.idUsuario)
      .map((g) => _eventos.firstWhere((e) => e.idEvento == g.idEvento))
      .toList();

  List<TicketVista> get _misTickets {
    final lista = _reservas.where((r) => r.idUsuario == _usuario.idUsuario).map((r) {
      final entrada = _tiposEntrada.firstWhere((t) => t.idEntrada == r.idEntrada);
      final evento = _eventos.firstWhere((e) => e.idEvento == entrada.idEvento);
      return (reserva: r, entrada: entrada, evento: evento);
    }).toList();
    lista.sort((a, b) => b.reserva.fechaReserva.compareTo(a.reserva.fechaReserva));
    return lista;
  }

  void _cancelarReserva(int idReserva) =>
      setState(() => _reservas.removeWhere((r) => r.idReserva == idReserva));

  void _togglePersonalizacion(bool activa) =>
      setState(() => _usuario = _usuario.copyWith(personalizacionActiva: activa));

  void _actualizarIntereses(Set<int> intereses) =>
      setState(() => _usuario = _usuario.copyWith(intereses: intereses));

  void _abrirEvento(int idEvento) {
    final evento = _eventos.firstWhere((e) => e.idEvento == idEvento);
    Navigator.pushNamed(
      context,
      AppRoutes.detalle,
      arguments: DetalleArgs(
        evento: evento,
        entradas: _entradasDe(idEvento),
        guardado: _estaGuardado(idEvento),
        esPropio: evento.idOrganizador == _idOrganizador,
        porcentajeAfinidad: _usuario.personalizacionActiva ? _afinidad[idEvento] : null,
        onToggleGuardado: () => _toggleGuardado(idEvento),
        onReservar: (idEntrada, cantidad) => _irAPagar(evento.titulo, idEntrada, cantidad),
        onEditar: () => _editarEvento(evento),
        onEliminar: () => _eliminarEvento(idEvento),
      ),
    );
  }

  void _irAPagar(String eventoTitulo, int idEntrada, int cantidad) {
    final entrada = _tiposEntrada.firstWhere((t) => t.idEntrada == idEntrada);
    Navigator.pushNamed(
      context,
      AppRoutes.pago,
      arguments: PagoArgs(
        eventoTitulo: eventoTitulo,
        entrada: entrada,
        cantidad: cantidad,
        onConfirmar: () => _reservar(idEntrada, cantidad),
      ),
    );
  }

  List<TipoEntrada> _entradasDe(int idEvento) =>
      _tiposEntrada.where((t) => t.idEvento == idEvento).toList();

  List<Evento> get _misEventos =>
      _eventos.where((e) => e.idOrganizador == _idOrganizador).toList();

  void _editarEvento(Evento evento) => Navigator.pushNamed(
    context,
    AppRoutes.crearEvento,
    arguments: CrearEventoArgs(
      evento: evento,
      entradasActuales: _entradasDe(evento.idEvento),
      edicionesAnteriores: _misEventos,
      entradasDe: _entradasDe,
      onGuardar: _guardarEvento,
    ),
  );

  void _guardarEvento(Evento e, List<TipoEntrada> entradas) {
    final nuevo = e.idEvento == 0;
    final idEvento = nuevo
        ? _eventos.fold(0, (m, x) => x.idEvento > m ? x.idEvento : m) + 1
        : e.idEvento;
    final guardado = Evento(
      idEvento: idEvento,
      titulo: e.titulo,
      eslogan: e.eslogan,
      descripcion: e.descripcion,
      fechaInicio: e.fechaInicio,
      fechaFin: e.fechaFin,
      todoElDia: e.todoElDia,
      lugar: e.lugar,
      estado: e.estado,
      aforo: e.aforo,
      imagenPath: e.imagenPath,
      idCategoria: e.idCategoria,
      idOrganizador: e.idOrganizador,
      idCiudad: e.idCiudad,
      idSerie: e.idSerie,
      idEventoAnterior: e.idEventoAnterior,
      idEtiquetas: e.idEtiquetas,
    );
    setState(() {
      if (nuevo) {
        _eventos.add(guardado);
        _idRecienCreado = idEvento;
      } else {
        _eventos[_eventos.indexWhere((x) => x.idEvento == idEvento)] = guardado;
        final conservadas = entradas.map((t) => t.idEntrada).toSet();
        final quitadas = _tiposEntrada
            .where((t) => t.idEvento == idEvento && !conservadas.contains(t.idEntrada))
            .map((t) => t.idEntrada)
            .toSet();
        _tiposEntrada.removeWhere((t) => quitadas.contains(t.idEntrada));
        _reservas.removeWhere((r) => quitadas.contains(r.idEntrada));
        _tiposEntrada.removeWhere(
          (t) => t.idEvento == idEvento && conservadas.contains(t.idEntrada),
        );
      }
      for (final t in entradas) {
        _tiposEntrada.add(
          TipoEntrada(
            idEntrada: t.idEntrada != 0
                ? t.idEntrada
                : _tiposEntrada.fold(0, (m, x) => x.idEntrada > m ? x.idEntrada : m) + 1,
            nombre: t.nombre,
            precio: t.precio,
            beneficios: t.beneficios,
            idEvento: idEvento,
          ),
        );
      }
    });
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(nuevo ? 'Evento publicado.' : 'Cambios guardados.')));
  }

  void _reservar(int idEntrada, int cantidad) {
    final siguiente = _reservas.fold(0, (m, r) => r.idReserva > m ? r.idReserva : m) + 1;
    final entrada = _tiposEntrada.firstWhere((t) => t.idEntrada == idEntrada);
    final reserva = Reserva(
      idReserva: siguiente,
      cantidad: cantidad,
      codigoQr: 'PEIP-E${entrada.idEvento}-R$siguiente',
      fechaReserva: DateTime.now(),
      idUsuario: _usuario.idUsuario,
      idEntrada: idEntrada,
    );
    setState(() => _reservas.add(reserva));
    final evento = _eventos.firstWhere((e) => e.idEvento == entrada.idEvento);
    // quitar Detalle y Pago de la pila antes de mostrar el ticket
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.main));
    Navigator.pushNamed(
      context,
      AppRoutes.ticket,
      arguments: TicketArgs(
        ticket: (reserva: reserva, entrada: entrada, evento: evento),
        onCancelar: () => _cerrarYCancelar(reserva.idReserva),
      ),
    );
  }

  void _eliminarEvento(int idEvento) {
    setState(() {
      final idsEntrada = _tiposEntrada
          .where((t) => t.idEvento == idEvento)
          .map((t) => t.idEntrada)
          .toSet();
      _reservas.removeWhere((r) => idsEntrada.contains(r.idEntrada));
      _tiposEntrada.removeWhere((t) => t.idEvento == idEvento);
      _guardados.removeWhere((g) => g.idEvento == idEvento);
      _eventos.removeWhere((e) => e.idEvento == idEvento);
    });
    Navigator.pop(context);
  }

  void _cerrarYCancelar(int idReserva) {
    _cancelarReserva(idReserva);
    Navigator.pop(context);
  }

  void _abrirTicket(int idReserva) {
    final ticket = _misTickets.firstWhere((t) => t.reserva.idReserva == idReserva);
    Navigator.pushNamed(
      context,
      AppRoutes.ticket,
      arguments: TicketArgs(ticket: ticket, onCancelar: () => _cerrarYCancelar(idReserva)),
    );
  }

  void _crearEvento() => Navigator.pushNamed(
    context,
    AppRoutes.crearEvento,
    arguments: CrearEventoArgs(
      evento: null,
      entradasActuales: const [],
      edicionesAnteriores: _misEventos,
      entradasDe: _entradasDe,
      onGuardar: _guardarEvento,
    ),
  );

  // Cierra la sesión en Supabase y vuelve al login limpiando la pila. Si no
  // hay conexión, signOut ya borró la sesión del dispositivo, así que se
  // navega igual: el usuario nunca queda atrapado dentro de su cuenta.
  Future<void> _cerrarSesion() async {
    try {
      await AuthService().cerrarSesion();
    } catch (_) {
      // La sesión local ya se borró; el aviso al servidor puede fallar.
    }
    if (!mounted) return;
    _irAlLogin();
  }

  void _irAlLogin() =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);

  @override
  Widget build(BuildContext context) {
    if (!_usuarioListo) {
      return Scaffold(
        body: SafeArea(
          child: _errorPerfil
              ? ErrorState(
                  mensaje: 'No pudimos cargar tu perfil. Revisa tu conexión '
                      'e inténtalo de nuevo.',
                  onReintentar: _reintentarPerfil,
                )
              : const LoadingState(mensaje: 'Cargando tu perfil...'),
        ),
      );
    }
    if (_cargando || _error) {
      return Scaffold(
        appBar: AppBar(title: Text(_titulos[_tab])),
        body: SafeArea(
          child: _error
              ? ErrorState(onReintentar: _cargarTodo)
              : const LoadingState(mensaje: 'Cargando eventos...'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_tab])),
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            ExplorarPage(
              resultado: _resultadoBusqueda,
              consulta: _consulta,
              recientes: _busquedasDelUsuario,
              categorias: _categorias,
              categoriaFiltro: _categoriaFiltro,
              categoriaDe: _categoriaDe,
              ciudadDe: _ciudadDe,
              estaGuardado: _estaGuardado,
              personalizacionActiva: _usuario.personalizacionActiva,
              onBuscar: _buscar,
              onBorrarReciente: _borrarBusqueda,
              onToggleCategoria: _toggleCategoriaFiltro,
              onToggleGuardado: _toggleGuardado,
              afinidadDe: (e) => _afinidad[e.idEvento] ?? 0,
              precioMinimoDe: _precioMinimoDe,
              onAbrirEvento: _abrirEvento,
            ),
            GuardadosPage(
              eventos: _misGuardados,
              categoriaDe: _categoriaDe,
              ciudadDe: _ciudadDe,
              precioMinimoDe: _precioMinimoDe,
              onToggleGuardado: _toggleGuardado,
              onAbrirEvento: _abrirEvento,
            ),
            MisTicketsPage(
              tickets: _misTickets,
              onCancelar: _cancelarReserva,
              onAbrirTicket: _abrirTicket,
            ),
            AjustesPage(
              usuario: _usuario,
              ciudad: _ciudadDe(_usuario.idCiudad),
              categorias: _categorias,
              etiquetas: _etiquetas,
              onTogglePersonalizacion: _togglePersonalizacion,
              onActualizarIntereses: _actualizarIntereses,
              onCerrarSesion: _cerrarSesion,
            ),
          ],
        ),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              onPressed: _crearEvento,
              tooltip: 'Crear evento',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Guardados',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_num_outlined),
            selectedIcon: Icon(Icons.confirmation_num),
            label: 'Tickets',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
