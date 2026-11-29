const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String fechaCorta(DateTime d) => '${d.day} ${_meses[d.month - 1]} ${d.year}';

String hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String rangoFechas(DateTime ini, DateTime fin, bool todoElDia) {
  final mismoDia =
      ini.year == fin.year && ini.month == fin.month && ini.day == fin.day;
  if (todoElDia) {
    return mismoDia
        ? '${fechaCorta(ini)} · Todo el día'
        : '${fechaCorta(ini)} - ${fechaCorta(fin)} · Todo el día';
  }
  if (mismoDia) return '${fechaCorta(ini)} · ${hora(ini)} - ${hora(fin)}';
  return '${fechaCorta(ini)} ${hora(ini)} - ${fechaCorta(fin)} ${hora(fin)}';
}

String precioTexto(int precio) {
  if (precio == 0) return 'Gratis';
  final s = precio.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '\$ $buf';
}
