import 'package:equatable/equatable.dart';
import 'package:todo_app/model/todo.dart';

import '../status.dart';

class TodoState extends Equatable {
  final List<ToDo> todos;
  final int filterIndex;
  final String searchQuery;
  final Status status;
  final String? errorMessage;

  const TodoState({
    this.todos = const [],
    this.filterIndex = 0,
    this.searchQuery = "",
    this.status = Status.initial,
    this.errorMessage,
  });

  TodoState copyWith({
    List<ToDo>? todos,
    int? filterIndex,
    String? searchQuery,
    Status? status,
    String? errorMessage,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
      filterIndex: filterIndex ?? this.filterIndex,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'todos': todos.map((t) => t.toJson()).toList(),
      'filterIndex': filterIndex,
      'searchQuery': searchQuery,
      'status': status.name,
    };
  }

  factory TodoState.fromJson(Map<String, dynamic> json) {
    return TodoState(
      todos:
          (json['todos'] as List?)?.map((t) => ToDo.fromJson(t)).toList() ?? [],
      filterIndex: json['filterIndex'] as int? ?? 0,
      searchQuery: json['searchQuery'] as String? ?? "",
      status: Status.values.byName(json['status'] as String? ?? 'initial'),
    );
  }

  @override
  List<Object?> get props => [
    todos,
    filterIndex,
    searchQuery,
    status,
    errorMessage,
  ];
}
