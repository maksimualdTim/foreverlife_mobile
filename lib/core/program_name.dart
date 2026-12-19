/// Display name of a program the API identifies by its stored letter.
String programName(Object? program) => switch (program?.toString()) {
      'A' || null => 'START',
      'B' => 'PRO',
      'C' => 'ELITE',
      final other => other,
    };
