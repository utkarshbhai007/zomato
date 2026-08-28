import 'dart:io';

/// Master QA Regression Test Suite Runner for the Multi-Vendor Food Delivery Ecosystem.
/// Runs all tests across core packages and client applications, producing a summary report.
Future<void> main() async {
  stdout.writeln('================================================================================');
  stdout.writeln('🚀 RUNNING MASTER QA REGRESSION SUITE (PRD Section 32)');
  stdout.writeln('================================================================================');

  final projects = [
    {'name': 'packages/core', 'path': 'packages/core'},
    {'name': 'packages/models', 'path': 'packages/models'},
    {'name': 'packages/ui', 'path': 'packages/ui'},
    {'name': 'packages/firebase', 'path': 'packages/firebase'},
    {'name': 'apps/customer', 'path': 'apps/customer'},
    {'name': 'apps/restaurant', 'path': 'apps/restaurant'},
    {'name': 'apps/rider', 'path': 'apps/rider'},
    {'name': 'apps/admin', 'path': 'apps/admin'},
    {'name': 'apps/web', 'path': 'apps/web'},
  ];

  int totalPassed = 0;
  int totalFailed = 0;
  final results = <Map<String, dynamic>>[];

  for (final project in projects) {
    final name = project['name']!;
    final path = project['path']!;

    stdout.write('⏳ Testing $name... ');

    final stopwatch = Stopwatch()..start();
    final result = await Process.run(
      'flutter',
      ['test'],
      workingDirectory: path,
      runInShell: true,
    );
    stopwatch.stop();

    final isSuccess = result.exitCode == 0;
    if (isSuccess) {
      totalPassed++;
      stdout.writeln('✅ PASS (${stopwatch.elapsed.inSeconds}s)');
    } else {
      totalFailed++;
      stdout.writeln('❌ FAIL (${stopwatch.elapsed.inSeconds}s)');
      stderr.writeln(result.stderr);
      stdout.writeln(result.stdout);
    }

    results.add({
      'name': name,
      'status': isSuccess ? 'PASS' : 'FAIL',
      'duration': '${stopwatch.elapsed.inSeconds}s',
    });
  }

  stdout.writeln('\n================================================================================');
  stdout.writeln('📊 MASTER QA REGRESSION SUITE SUMMARY');
  stdout.writeln('================================================================================');
  for (final r in results) {
    final icon = r['status'] == 'PASS' ? '✅' : '❌';
    stdout.writeln('$icon ${r['name']?.toString().padRight(25)} : ${r['status']} (${r['duration']})');
  }
  stdout.writeln('================================================================================');
  stdout.writeln('TOTAL SUITES: ${projects.length} | PASSED: $totalPassed | FAILED: $totalFailed');
  stdout.writeln('================================================================================\n');

  if (totalFailed > 0) {
    exit(1);
  }
}
