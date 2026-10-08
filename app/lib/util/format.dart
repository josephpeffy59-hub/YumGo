String formatFCFA(num amount) {
  final rounded = amount.round();
  final str = rounded.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write(' ');
    buf.write(str[i]);
  }
  final sign = rounded < 0 ? '-' : '';
  return '$sign${buf.toString()} FCFA';
}