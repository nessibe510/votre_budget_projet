String formatAmount(double value) {
  final intVal = value.round();
  final negative = intVal < 0;
  final str = intVal.abs().toString();
  final buffer = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    buffer.write(str[i]);
    count++;
    if (count % 3 == 0 && i != 0) buffer.write(' ');
  }
  final result = buffer.toString().split('').reversed.join();
  return negative ? '-$result' : result;
}
