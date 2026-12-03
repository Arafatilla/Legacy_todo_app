// 3. Extend ConsumerWidget instead of StatelessWidget
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo.dart';
import '../providers/completed_counter_provider.dart';
import '../providers/filter_todos_provider.dart';
import '../providers/todo_list_provider.dart';
import 'add_todo_page.dart';
import 'update_todo_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todoListProvider);

    return todosAsync.when(
      data: (todos) {
        //  final todos = todoListState.todos;
        final completedtedCount = ref.watch(completedCountProvider);
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text('$completedtedCount/${todos.length} Completed '),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddTodoPage()),
                    );
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
              bottom: const TabBar(
                tabs: [
                  Tab(text: "All"),
                  Tab(text: "completed"),
                  Tab(text: "pending"),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                TodoList(filter: "All"),
                TodoList(filter: "completed"),
                TodoList(filter: "pending"),
              ],
            ),
          ),
        );
      },
      error: (error, StackTrace) {
        return Scaffold(
          appBar: AppBar(title: const Text('Iniatialization error')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  "Failed to fetch data : \n${todosAsync.error}",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(todoListProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },
      loading: () {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}

class TodoList extends ConsumerWidget {
  const TodoList({super.key, required this.filter});
  final String filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredTodosProvider(filter));
    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return TodoItem(todo: filtered[index]);
      },
    );
  }
}

// TodoItem  widget

class TodoItem extends ConsumerWidget {
  final Todo todo;
  const TodoItem({super.key, required this.todo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleteState = deleteTodoMutation(todo.id);
    // final deletingTodoId = ref.watch(
    // deleteTodoMutation only manages the lifcyle of DeleteTodo
    //   todoListProvider.select((state) => state.value?.deletingTodoId),
    // );
    return ListTile(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => UpdateTodoPage(todo: todo)));
      },
      title: Text(
        todo.description,
        style: TextStyle(
          decoration: todo.completed ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: deleteState is MutationPending
          ? const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(),
            )
          : IconButton(
              onPressed: () async {
                // so we used this technique of showing the snack bar before the todo is deleted
                //which is an important technique useful in practice when handling asynchronous actions that destroy themselves such as deleting items or immedialty switching screens
                final messegner = ScaffoldMessenger.of(context);
                try {
                  //  ref.read(todoListProvider.notifier).deleteTodo(todo.id); instead ww will use tsx.get because it fits better a mutation
                  final value = await deleteTodoMutation(todo.id)
                      .run(ref, (tsx) async {
                        await tsx
                            .get(todoListProvider.notifier)
                            .deleteTodo(todo.id);
                        return todo.id; /* the todo.id returned from the callback of the run function is passed as a value argument to MutationSucess */
                      });
                  messegner
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text("Todo ($value) deleted")),
                    );
                } catch (error) {
                  messegner
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text("Error $error")));
                }
              },
              icon: const Icon(Icons.delete),
            ),
    );
  }
}
