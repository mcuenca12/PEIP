import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';
import '../model/vistas.dart';

// Tablas de referencia: ciudades, categorías, etiquetas, organizadores y
// series. Cualquiera las puede leer (políticas de select abiertas en el
// Bloque A) y no cambian durante la sesión, así que se cargan una vez al
// entrar y de ahí en adelante se resuelven en memoria.
class CatalogoService {
  final _db = Supabase.instance.client;

  Future<Catalogo> cargar() async {
    final categorias = await _db.from('categoria').select().order('nombre');
    final ciudades = await _db.from('ciudad').select().order('nombre');
    final etiquetas = await _db.from('etiqueta').select().order('nombre');
    final organizadores = await _db
        .from('organizador')
        .select()
        .order('nombre');
    final series = await _db.from('serie_evento').select().order('nombre');

    return (
      categorias: [for (final f in categorias) Categoria.fromMap(f)],
      ciudades: [for (final f in ciudades) Ciudad.fromMap(f)],
      etiquetas: [for (final f in etiquetas) Etiqueta.fromMap(f)],
      organizadores: [for (final f in organizadores) Organizador.fromMap(f)],
      series: [for (final f in series) SerieEvento.fromMap(f)],
    );
  }
}
