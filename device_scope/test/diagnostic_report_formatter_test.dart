import 'package:device_scope/features/report/domain/diagnostic_report_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sample_snapshot.dart';

void main() {
  const formatter = DiagnosticReportFormatter();

  test('formats useful, clearly scoped diagnostics', () {
    final report = formatter.format(sampleSnapshot());

    expect(report, contains('Google · Pixel Test · test_device'));
    expect(report, contains('Android: 16 (API 36)'));
    expect(report, contains('RAM available (snapshot): 3.0 GiB'));
    expect(report, contains('App-accessible internal storage volume'));
  });

  test('does not leak omitted native fields or package name', () {
    final report = formatter.format(sampleSnapshot());

    expect(report, isNot(contains('DO_NOT_LEAK_SERIAL')));
    expect(report, isNot(contains('secret.package.sentinel')));
    expect(report, isNot(contains('1789819200000')));
  });

  test('respects optional section choices', () {
    final report = formatter.format(
      sampleSnapshot(),
      sections: const ReportSections(
        system: false,
        display: false,
        resources: false,
        battery: false,
        capabilities: false,
      ),
    );

    expect(report, isNot(contains('## System')));
    expect(report, isNot(contains('## Display')));
    expect(report, contains('## App'));
    expect(report, contains('## Privacy exclusions'));
  });
}
