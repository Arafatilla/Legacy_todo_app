import 'dart:convert';

import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:uuid/uuid.dart';

import '../models/todo.dart';
part 'todo_list_provider.g.dart';

// here we have added the mutations that we need in our todo app
// since we don't need to return any type of data when a mutation success we make it of void type
final addTodoMutation = Mutation<String>();
final updateTodoMutation = Mutation<String>();
final deleteTodoMutation = Mutation<String>();

@riverpod
class TodoList extends _$TodoList {
  static const _storageKey = 'todos';

  @override
  FutureOr<List<Todo>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    final todos = jsonString == null
        ? <Todo>[]
        : (jsonDecode(jsonString) as List<dynamic>)
              .map((json) => Todo.fromJson(json as Map<String, dynamic>))
              .toList();
    await Future.delayed(const Duration(seconds: 2));
    //throw 'initial loading failure ';
    // We use jsonDecode() to convert the jsonString into a List<dynamic>.
    // Then, we use .map() to iterate over each element in the list.
    // Each element is a Map<String, dynamic>, which we convert into a
    // Todo object using Todo.fromJson().
    // The map() method produces an Iterable<Todo>.
    // Finally, .toList() converts the Iterable<Todo> into a List<Todo>.
    // Note : when the build function is first executed the state becomes AyncLoading if an error occurs it becomes and AysncError
    return todos;
  }

  // a method to save a next todo or a deleted to do into the storagekey to keep the shared prefernces updated

  Future<void> _saveToprefs(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonSting = jsonEncode(todos.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonSting);
  }

  // add a note method
  Future<void> addTodo(String description) async {
    // this part is no longer needed because we will later call this addTodo function via mutation in the UI
    // final initialModel = state.value;
    // if (initialModel == null) return;
    // state = AsyncData(initialModel.copyWith(status: TodoListStatus.adding));

    await Future.delayed(Duration(seconds: 1));
    // throw 'addTodo failure ';
    // we remove this line because mutation is internally executed within a stron try catch bock and stateError is thrown also as MutationError
    // if (!ref.mounted) return;
    final currentTodos = state.value;
    if (currentTodos == null) return;
    final newTodo = Todo(id: const Uuid().v4(), description: description);
    final updatedTodos = [newTodo, ...currentTodos];
    state = AsyncData(updatedTodos);
    await _saveToprefs(updatedTodos);

    // we removed the catch bloc because when the mutation fails the Mutation state changes to MutationError and passes error ralted informations to teh mutation's error object

    // } catch (e) {
    // here is the disadvantage of using riverpod without mutations

    //   if (!ref.mounted) return;
    //   final currentTodos = state.value;
    //   if (currentTodos == null) return;
    //   state = AsyncData(
    //     currentTodos.copyWith(
    //       status: TodoListStatus.addFailure,
    //       transientFailure: () => e.toString(),
    //     ),
    //   );
    // }
  }

  // update a note method
  Future<void> updateTodo(String id, String description, bool comp) async {
    // final initialModel = state.value;
    // if (initialModel == null) return;
    // state = AsyncData(initialModel.copyWith(status: TodoListStatus.updating));

    // simulating the API request time
    await Future.delayed(const Duration(seconds: 1));
    // throw 'updateTodo failure ';

    final currentTodos = state.value;
    if (currentTodos == null) return;
    final updatedTodos = currentTodos.map((todo) {
      if (todo.id == id) {
        return Todo(
          id: id,
          description: description,
          completed: comp,
          updatedAt: DateTime.now(),
        );
      }
      return todo;
    }).toList();

    state = AsyncData(updatedTodos);

    await _saveToprefs(updatedTodos);
  }

  // delete a note method
  Future<void> deleteTodo(String id) async {
    // simulating the API request time
    await Future.delayed(Duration(seconds: 1));
    // throw 'deleteTodo failure ';

    final currentTodos = state.value;
    if (currentTodos == null) return;
    final updatedTodos = currentTodos.where((e) => e.id != id).toList();
    state = AsyncData(updatedTodos);

    await _saveToprefs(updatedTodos);
  }
}

// method to clearTransientFailure and reset the state to loading

// this function is responsible for returning the state back to 'loaded' and clearing the error message when an error occurs but wiht mutation we don't need this tedious task mutation automatically clears the previous error state and start over with a new one when it runs or intialized again this means we never manually need to clear errors

// void clearTransientFailure() {
//   final currentTodos = state.value;
//   if (currentTodos != null && currentTodos.transientFailure != null) {
//     // it means an error exists so =>
//     AsyncData(
//       currentTodos.copyWith(
//         status: TodoListStatus.loaded,
//         deletingTodoId: () => null,
//       ),
//     );
//     // note here in this method we didn't use initial model and a !ref.mounted why because this method is sync not an async method
//   }
// }

// for the same reason thsi function is also not needed
// void clearStatus() {
//   final currentTodos = state.value;
//   if (currentTodos != null) {
//     state = AsyncData(
//       currentTodos.copyWith(
//         status: TodoListStatus.loaded,
//         transientFailure: () => null,
//       ),
//     );
//   }
// }
