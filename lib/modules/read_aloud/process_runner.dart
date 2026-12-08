import 'dart:async';
import 'dart:io';

/// A program started in the background.
class RunningProcess {
  RunningProcess({required this.exitCode, required this.kill});

  /// Completes when the program ends.
  final Future<int> exitCode;

  /// Ends the program.
  final void Function() kill;
}

/// Runs programs; tests pass a fake so nothing is actually spoken.
abstract interface class ProcessRunner {
  /// Runs a program to its end and returns its output.
  Future<ProcessResult> run(String executable, List<String> arguments);

  /// Starts a program and returns at once.
  Future<RunningProcess> start(String executable, List<String> arguments);
}

/// The real thing, through `dart:io`.
class SystemProcessRunner implements ProcessRunner {
  const SystemProcessRunner();

  @override
  Future<ProcessResult> run(String executable, List<String> arguments) =>
      Process.run(executable, arguments);

  @override
  Future<RunningProcess> start(
    String executable,
    List<String> arguments,
  ) async {
    final p = await Process.start(executable, arguments);
    // Unread output would fill the pipe and stall the program.
    unawaited(p.stdout.drain<void>());
    unawaited(p.stderr.drain<void>());
    return RunningProcess(exitCode: p.exitCode, kill: () => p.kill());
  }
}
