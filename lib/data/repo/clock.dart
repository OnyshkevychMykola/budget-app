typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now().toUtc();

String stamp(Clock clock) => clock().toUtc().toIso8601String();
