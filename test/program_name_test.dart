import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/program_name.dart';

void main() {
  test('program letters are shown by their names', () {
    expect(['A', 'B', 'C', null].map(programName),
        ['START', 'PRO', 'ELITE', 'START']);
  });
}
