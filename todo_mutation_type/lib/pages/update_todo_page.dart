// 3. Extend ConsumerWidget instead of StatelessWidget
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo.dart';
import '../providers/todo_list_provider.dart';

class UpdateTodoPage extends ConsumerStatefulWidget {
  const UpdateTodoPage({super.key, required this.todo});
  final Todo todo;

  @override
  ConsumerState<UpdateTodoPage> createState() => _UpdateTodoPageState();
}

class _UpdateTodoPageState extends ConsumerState<UpdateTodoPage> {
  late final TextEditingController _controller;
  late bool _completed;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo.description);
    _completed = widget.todo.completed;
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MutationState<String>>(updateTodoMutation, (previous, next) {
      switch (next) {
        case MutationSuccess(:final value):
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Todo ($value) updated')));
          Navigator.pop(context);
        case MutationError(:final error):
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error $error')));
        case _:
      }
    });
    final updateState = ref.watch(updateTodoMutation(widget.todo.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Update Todo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: "description"),
              enabled: updateState is! MutationPending,
            ),
            CheckboxListTile(
              title: const Text('Completed'),
              value: _completed,
              onChanged: (value) => setState(() {
                _completed = value!;
              }),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_controller.text.trim().isNotEmpty) {
                  updateTodoMutation.run(ref, (tsx) async {
                    await tsx
                        .get(todoListProvider.notifier)
                        .updateTodo(
                          widget.todo.id,
                          _controller.text,
                          _completed,
                        );
                    return _controller.text;
                  });
                }
                // Navigator.pop(context);
              },
              child: updateState is MutationPending
                  ? const CircularProgressIndicator()
                  : const Text("update"),
            ),
          ],
        ),
      ),
    );
  }
}
