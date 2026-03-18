import 'package:equatable/equatable.dart';
import 'package:replay_bloc/replay_bloc.dart';
import 'package:todo_app/model/todo.dart';

import '../model/tododetail.dart';

abstract class TodoEvent extends ReplayEvent {}

class AddToDo extends TodoEvent {
  final ToDo todo;

  AddToDo(this.todo);

  @override
  List<Object?> get props => [todo];
}

class ToggleToDo extends TodoEvent {
  final String id;

  ToggleToDo(this.id);

  @override
  List<Object?> get props => [id];
}

class RemoveToDo extends TodoEvent {
  final ToDo todo;

  RemoveToDo(this.todo);

  @override
  List<Object?> get props => [todo];
}

class AddToDoDetail extends TodoEvent {
  final String todoId;
  final TodoDetail detail;

  AddToDoDetail(this.todoId, this.detail);

  @override
  List<Object?> get props => [todoId, detail];
}

class RemoveToDoDetail extends TodoEvent {
  final String todoId;
  final String detailId;

  RemoveToDoDetail(this.todoId, this.detailId);

  @override
  List<Object?> get props => [todoId, detailId];
}

class ToggleToDoDetail extends TodoEvent {
  final String todoId;
  final String detailId;

  ToggleToDoDetail(this.todoId, this.detailId);

  @override
  List<Object?> get props => [todoId, detailId];
}

class ChangeFilter extends TodoEvent {
  final int index;

  ChangeFilter(this.index);

  @override
  List<Object?> get props => [index];
}

class SearchToDo extends TodoEvent {
  final String query;

  SearchToDo(this.query);

  @override
  List<Object?> get props => [query];
}
