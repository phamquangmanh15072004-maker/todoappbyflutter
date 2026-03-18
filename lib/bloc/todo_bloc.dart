import 'dart:math';

import 'package:replay_bloc/replay_bloc.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:todo_app/bloc/todo_event.dart';
import 'package:todo_app/bloc/todo_state.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:todo_app/model/todo.dart';

class TodoBloc extends HydratedBloc<TodoEvent, TodoState>
    with ReplayBlocMixin<TodoEvent, TodoState> {
  TodoBloc() : super(const TodoState()) {
    limit = 5;
    on<AddToDo>((event, emit) {
      final updated = [...state.todos, event.todo];
      emit(state.copyWith(todos: updated));
    });
    on<ToggleToDo>((event, emit) {
      final newTodo = state.todos.map((todo) {
        return todo.id == event.id ? todo.copyWith(isDone: !todo.isDone) : todo;
      }).toList();
      emit(state.copyWith(todos: newTodo));
    });
    on<RemoveToDo>((event, emit) {
      final updated = state.todos.where((t) => t.id != event.todo.id).toList();
      emit(state.copyWith(todos: updated));
    });
    on<AddToDoDetail>((event, emit) {
      final updateToDo = state.todos.map((todo) {
        if (todo.id == event.todoId) {
          final newList = [...todo.list, event.detail];
          return todo.copyWith(list: newList);
        }
        return todo;
      }).toList();
      emit(state.copyWith(todos: updateToDo));
    });
    on<RemoveToDoDetail>((event, emit) {
      final updateTodDo = state.todos.map((todo) {
        if (todo.id == event.todoId) {
          final newList = todo.list
              .where((t) => t.id != event.detailId)
              .toList();
          return todo.copyWith(list: newList);
        }
        return todo;
      }).toList();
      emit(state.copyWith(todos: updateTodDo));
    });
    on<ToggleToDoDetail>((event, emit) {
      final updateToDo = state.todos.map((todo) {
        if (todo.id == event.todoId) {
          final newList = todo.list.map((detail) {
            if (detail.id == event.detailId) {
              return detail.copyWith(isDone: !detail.isDone);
            }
            return detail;
          }).toList();
          return todo.copyWith(list: newList);
        }
        return todo;
      }).toList();
      emit(state.copyWith(todos: updateToDo));
    });
    on<ChangeFilter>((event, emit) {
      emit(state.copyWith(filterIndex: event.index));
    });
    on<SearchToDo>(
      (event, emit) {
        emit(state.copyWith(searchQuery: event.query));
      },
      transformer: (event, mapper) {
        return event
            .debounce(const Duration(milliseconds: 500))
            .switchMap(mapper);
      },
    );
  }

  @override
  TodoState? fromJson(Map<String, dynamic> json) {
    return TodoState.fromJson(json);
  }

  @override
  Map<String, dynamic>? toJson(TodoState state) {
    return state.toJson();
  }
}
