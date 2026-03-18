import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:todo_app/model/tododetail.dart';

class ToDo {
  final String id;
  final String title;
  final bool isDone;
  final DateTime date;
  final List<TodoDetail> list;

  const ToDo({
    required this.id,
    required this.title,
    required this.isDone,
    required this.date,
    this.list = const [],
  });

  ToDo copyWith({String? title, bool? isDone, List<TodoDetail>? list}) {
    return ToDo(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      date: date,
      list: list ?? this.list,
    );
  }

  double get toDoCompletePercent {
    if (list.isEmpty) return 0.0;
    int completeTodo = list.where((t) => t.isDone).length;
    return completeTodo / list.length;
  }
  Color get toDoCompleteColor {
    final percent = toDoCompletePercent;
    if(percent <= 0.3) return Colors.red;
    if(percent > 0.3 && percent <= 0.7) return Colors.orange;
    return Colors.green;
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
    'date': date.toIso8601String(),
    'list': list?.map((x) => x.toJson()).toList(),
  };

  factory ToDo.fromJson(Map<String, dynamic> json) => ToDo(
    id: json['id'],
    title: json['title'],
    isDone: json['isDone'],
    date: DateTime.parse(json['date']),
    list: List<TodoDetail>.from(
      json['list'].map((x) => TodoDetail.fromJson(x)),
    ),
  );

  @override
  List<Object?> get props => [id, title, isDone, date, list];
}
