import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../model/models.dart';
import '../services/imagen_service.dart';
import '../theme/app_icons.dart';
import '../utils/formato.dart';
import '../widgets/widgets.dart';

class _EntradaForm {
  final int idEntrada; // 0 = nueva
  final TextEditingController nombre;
  final TextEditingController precio;
  final TextEditingController beneficios;

  _EntradaForm({
    this.idEntrada = 0,
    String nombre = '',
    int precio = 0,
    String beneficios = '',
  }) : nombre = TextEditingController(text: nombre),
       precio = TextEditingController(text: precio.toString()),
       beneficios = TextEditingController(text: beneficios);

  void dispose() {
    nombre.dispose();
    precio.dispose();
    beneficios.dispose();
  }
}

// si evento viene null es creación, si no es edición
class CrearEventoPage extends StatefulWidget {
  final Evento? evento;
  final List<TipoEntrada> entradasActuales;
  final List<Evento> edicionesAnteriores;
  final List<Categoria> categorias;
  final List<Ciudad> ciudades;
  final List<Etiqueta> etiquetas;
  final int idOrganizador;
  final List<TipoEntrada> Function(int idEvento) entradasDe;
  final void Function(Evento evento, List<TipoEntrada> entradas) onGuardar;

  const CrearEventoPage({
    super.key,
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

  @override
  State<CrearEventoPage> createState() => _CrearEventoPageState();
}

class _CrearEventoPageState extends State<CrearEventoPage> {
  final _titulo = TextEditingController();
  final _eslogan = TextEditingController();
  final _descripcion = TextEditingController();
  final _lugar = TextEditingController();
  final _aforo = TextEditingController();
  late int _idCategoria = widget.categorias.first.idCategoria;
  late int _idCiudad = widget.ciudades.first.idCiudad;
  bool _todoElDia = false;
  late DateTime _inicio = DateTime(2026, 12, 20, 18);
  late DateTime _fin = DateTime(2026, 12, 20, 21);
  final Set<int> _etiquetas = {};
  final List<_EntradaForm> _entradas = [];
  int? _idEventoAnterior;
  int? _idSerie;
  int? _anteriorElegido;
  // imagen elegida en la galería; solo se sube a Storage al guardar
  Uint8List? _imagen;
  String _extension = 'jpg';
  bool _subiendo = false;

  bool get _editando => widget.evento != null;

  @override
  void initState() {
    super.initState();
    final e = widget.evento;
    if (e != null) {
      _cargar(e, widget.entradasActuales, desplazar: false);
      _idEventoAnterior = e.idEventoAnterior;
      _idSerie = e.idSerie;
    } else {
      _entradas.add(_EntradaForm(nombre: 'General'));
    }
  }

  void _cargar(
    Evento e,
    List<TipoEntrada> entradas, {
    required bool desplazar,
  }) {
    _titulo.text = e.titulo;
    _eslogan.text = e.eslogan ?? '';
    _descripcion.text = e.descripcion ?? '';
    _lugar.text = e.lugar;
    _aforo.text = e.aforo?.toString() ?? '';
    _idCategoria = e.idCategoria;
    _idCiudad = e.idCiudad;
    _todoElDia = e.todoElDia;
    DateTime mover(DateTime d) =>
        desplazar ? DateTime(d.year, d.month + 1, d.day, d.hour, d.minute) : d;
    _inicio = mover(e.fechaInicio);
    _fin = mover(e.fechaFin);
    _etiquetas
      ..clear()
      ..addAll(e.idEtiquetas);
    for (final f in _entradas) {
      f.dispose();
    }
    _entradas
      ..clear()
      ..addAll(
        entradas.map(
          (t) => _EntradaForm(
            idEntrada: desplazar ? 0 : t.idEntrada,
            nombre: t.nombre,
            precio: t.precio,
            beneficios: t.beneficios ?? '',
          ),
        ),
      );
    if (_entradas.isEmpty) _entradas.add(_EntradaForm(nombre: 'General'));
  }

  @override
  void dispose() {
    for (final c in [_titulo, _eslogan, _descripcion, _lugar, _aforo]) {
      c.dispose();
    }
    for (final f in _entradas) {
      f.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _elegirFecha(DateTime actual) async {
    final d = await showDatePicker(
      context: context,
      initialDate: actual,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
    );
    if (d == null || !mounted) return null;
    if (_todoElDia) return DateTime(d.year, d.month, d.day);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(actual),
    );
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  void _aviso(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _elegirImagen() async {
    final archivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200, // se reduce para que la subida sea liviana
      imageQuality: 80,
    );
    if (archivo == null) return;
    final bytes = await archivo.readAsBytes();
    if (!mounted) return;
    setState(() {
      _imagen = bytes;
      _extension = archivo.name.split('.').last.toLowerCase();
    });
  }

  Future<void> _guardar(String estado) async {
    if (_titulo.text.trim().isEmpty || _lugar.text.trim().isEmpty) {
      _aviso('El título y el lugar son obligatorios.');
      return;
    }
    if (!_todoElDia && !_fin.isAfter(_inicio)) {
      _aviso('La fecha de fin debe ser posterior al inicio.');
      return;
    }
    final entradas = <TipoEntrada>[];
    for (final f in _entradas) {
      final nombre = f.nombre.text.trim();
      final precio = int.tryParse(f.precio.text.trim());
      if (nombre.isEmpty || precio == null || precio < 0) {
        _aviso('Cada entrada necesita nombre y un precio válido.');
        return;
      }
      entradas.add(
        TipoEntrada(
          idEntrada: f.idEntrada,
          nombre: nombre,
          precio: precio,
          beneficios: f.beneficios.text.trim().isEmpty
              ? null
              : f.beneficios.text.trim(),
          idEvento: widget.evento?.idEvento ?? 0,
        ),
      );
    }
    // si no se eligió otra imagen se conserva la que había (RN-05)
    var imagenPath = widget.evento?.imagenPath;
    if (_imagen != null) {
      setState(() => _subiendo = true);
      try {
        imagenPath = await ImagenService().subirPortada(_imagen!, _extension);
      } catch (_) {
        // sin conexión o sin permiso: se avisa y el formulario sigue abierto
        if (!mounted) return;
        setState(() => _subiendo = false);
        _aviso('No se pudo subir la imagen.');
        return;
      }
      if (!mounted) return;
      setState(() => _subiendo = false);
    }
    final evento = Evento(
      idEvento: widget.evento?.idEvento ?? 0,
      titulo: _titulo.text.trim(),
      eslogan: _eslogan.text.trim().isEmpty ? null : _eslogan.text.trim(),
      descripcion: _descripcion.text.trim().isEmpty
          ? null
          : _descripcion.text.trim(),
      fechaInicio: _inicio,
      fechaFin: _todoElDia && !_fin.isAfter(_inicio) ? _inicio : _fin,
      todoElDia: _todoElDia,
      lugar: _lugar.text.trim(),
      estado: estado,
      aforo: int.tryParse(_aforo.text.trim()),
      // la pantalla de imagen todavía no existe: se conserva la que ya tenía
      imagenPath: imagenPath,
      idCategoria: _idCategoria,
      idOrganizador: widget.evento?.idOrganizador ?? widget.idOrganizador,
      idCiudad: _idCiudad,
      idSerie: _idSerie,
      idEventoAnterior: _idEventoAnterior,
      idEtiquetas: _etiquetas.toList(),
    );
    widget.onGuardar(evento, entradas);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!_editando && widget.edicionesAnteriores.isNotEmpty)
          SelectorEdicionAnterior(
            ediciones: widget.edicionesAnteriores,
            idSeleccionado: _anteriorElegido,
            onSeleccionar: (e) => setState(() {
              _anteriorElegido = e.idEvento;
              _cargar(e, widget.entradasDe(e.idEvento), desplazar: true);
              _idEventoAnterior = e.idEvento;
              _idSerie = e.idSerie;
            }),
          ),
        PeipSectionCard(
          titulo: 'Imagen de portada',
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _imagen != null
                    ? Image.memory(
                        _imagen!,
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : ImagenEvento(
                        imagenPath: widget.evento?.imagenPath,
                        color: colorImagenEvento(widget.evento?.idEvento ?? 0),
                        width: double.infinity,
                        height: 140,
                        child: const Icon(
                          Icons.image,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              PeipButton(
                label: 'Elegir imagen',
                kind: PeipButtonKind.secondary,
                icon: Icons.photo_library,
                onPressed: _subiendo ? null : _elegirImagen,
              ),
            ],
          ),
        ),
        PeipSectionCard(
          titulo: 'Información básica',
          child: Column(
            children: [
              PeipFormField(
                label: 'Título',
                child: PeipTextField(controller: _titulo),
              ),
              const SizedBox(height: 12),
              PeipFormField(
                label: 'Eslogan',
                child: PeipTextField(controller: _eslogan),
              ),
              const SizedBox(height: 12),
              PeipFormField(
                label: 'Descripción',
                child: PeipTextField(controller: _descripcion, maxLines: 4),
              ),
              const SizedBox(height: 12),
              PeipFormField(
                label: 'Categoría',
                child: DropdownButtonFormField<int>(
                  initialValue: _idCategoria,
                  isExpanded: true,
                  items: [
                    for (final c in widget.categorias)
                      DropdownMenuItem(
                        value: c.idCategoria,
                        child: Text(c.nombre),
                      ),
                  ],
                  onChanged: (v) => setState(() => _idCategoria = v!),
                ),
              ),
              const SizedBox(height: 12),
              PeipFormField(
                label: 'Aforo',
                child: PeipTextField(
                  controller: _aforo,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ),
        PeipSectionCard(
          titulo: 'Cuándo',
          // sin esto el ListTile no se ve bien tocado
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Todo el día'),
                  value: _todoElDia,
                  onChanged: (v) => setState(() => _todoElDia = v),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: const Text('Inicio'),
                  subtitle: Text(
                    _todoElDia
                        ? fechaCorta(_inicio)
                        : '${fechaCorta(_inicio)} ${hora(_inicio)}',
                  ),
                  onTap: () async {
                    final d = await _elegirFecha(_inicio);
                    if (d != null) setState(() => _inicio = d);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_available),
                  title: const Text('Fin'),
                  subtitle: Text(
                    _todoElDia
                        ? fechaCorta(_fin)
                        : '${fechaCorta(_fin)} ${hora(_fin)}',
                  ),
                  onTap: () async {
                    final d = await _elegirFecha(_fin);
                    if (d != null) setState(() => _fin = d);
                  },
                ),
              ],
            ),
          ),
        ),
        PeipSectionCard(
          titulo: 'Dónde',
          child: Column(
            children: [
              PeipFormField(
                label: 'Ciudad',
                child: DropdownButtonFormField<int>(
                  initialValue: _idCiudad,
                  isExpanded: true,
                  items: [
                    for (final c in widget.ciudades)
                      DropdownMenuItem(
                        value: c.idCiudad,
                        child: Text(c.nombre),
                      ),
                  ],
                  onChanged: (v) => setState(() => _idCiudad = v!),
                ),
              ),
              const SizedBox(height: 12),
              PeipFormField(
                label: 'Lugar',
                child: PeipTextField(controller: _lugar),
              ),
            ],
          ),
        ),
        PeipSectionCard(
          titulo: 'Tipos de entrada',
          child: Column(
            children: [
              for (var i = 0; i < _entradas.length; i++)
                FilaTipoEntrada(
                  nombre: _entradas[i].nombre,
                  precio: _entradas[i].precio,
                  onQuitar: _entradas.length > 1
                      ? () => setState(() => _entradas.removeAt(i).dispose())
                      : null,
                ),
              PeipButton(
                label: 'Agregar tipo de entrada',
                kind: PeipButtonKind.secondary,
                icon: Icons.add,
                onPressed: () => setState(() => _entradas.add(_EntradaForm())),
              ),
            ],
          ),
        ),
        PeipSectionCard(
          titulo: 'Etiquetas',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in widget.etiquetas)
                PeipChip(
                  label: t.nombre,
                  selected: _etiquetas.contains(t.idEtiqueta),
                  onTap: () => setState(() {
                    if (!_etiquetas.add(t.idEtiqueta)) {
                      _etiquetas.remove(t.idEtiqueta);
                    }
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: PeipButton(
                label: 'Guardar borrador',
                kind: PeipButtonKind.secondary,
                onPressed: _subiendo ? null : () => _guardar('borrador'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PeipButton(
                label: _subiendo
                    ? 'Subiendo imagen...'
                    : (_editando ? 'Guardar cambios' : 'Publicar'),
                onPressed: _subiendo ? null : () => _guardar('publicado'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
