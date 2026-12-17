// lib/models/task.dart
// Plain Dart model: no Flutter import, no UI.
class Task {
  Task(this.title, {this.done = false});

  final String title;

  /// Not final: Home changes it when Detail pops true.
  bool done;

  String get status => done ? 'Done' : 'Open';
}
