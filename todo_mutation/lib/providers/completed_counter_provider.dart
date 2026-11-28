import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'todo_list_provider.dart';

final completedCountProvider = Provider<int>((ref) {
  final todos = ref.watch(todoListProvider).value ?? [];
  return todos.where((t) => t.completed).length;
});
