import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/bloc/todo_bloc.dart';
import 'package:todo_app/bloc/todo_event.dart';
import 'package:todo_app/bloc/todo_state.dart';
import 'package:todo_app/model/todo.dart';
import 'package:todo_app/model/tododetail.dart';
import 'package:todo_app/status.dart';

import 'todo_detail_screen.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ToDo App"),
        centerTitle: true,
        actions: [
          BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              final bloc = context.read<TodoBloc>();
              return Row(
                children: [
                  IconButton(
                    onPressed: bloc.canUndo ? () => bloc.undo() : null,
                    icon: Icon(Icons.undo),
                  ),
                  IconButton(
                    onPressed: bloc.canRedo ? () => bloc.redo() : null,
                    icon: Icon(Icons.redo),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if(state.status == Status.loading){
            return const Center(child: CircularProgressIndicator());
          }
          if(state.status == Status.failure){
            return Center(child: Text(state.errorMessage ?? "Đã có lỗi"));
          }
          return ListView.builder(
            itemCount: state.todos.length,
            itemBuilder: (context, index) {
              final todo = state.todos[index];
              return Card(
                child: InkWell(
                  onLongPress: () {
                    _showDeleteDialog(context, todo);
                  },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TodoDetailScreen(todo: todo),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(todo.title),
                        subtitle: Text(
                          "Ngày tạo: ${getDay(todo.date)} - ${todo.date.day}/${todo.date.month}/${todo.date.year}",
                        ),
                        trailing: SizedBox(
                          height: 50,
                          width: 50,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: todo.toDoCompletePercent,
                                backgroundColor: todo.toDoCompleteColor
                                    .withValues(alpha: 0.2),
                                strokeWidth: 4,
                                color: todo.toDoCompleteColor,
                              ),
                              Text(
                                "${(todo.toDoCompletePercent * 100).toInt()}%",
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Thêm Công Việc"),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Nhập công việc"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final todo = ToDo(
                  id: DateTime.now().toString(),
                  title: controller.text,
                  isDone: false,
                  date: DateTime.now(),
                  list: const [],
                );
                context.read<TodoBloc>().add(AddToDo(todo));
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Thêm mới thành công!!")),
              );
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ToDo todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận xóa!"),
        content: const Text("Bạn có muốn xóa Ghi chú này không??"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy bỏ"),
          ),
          TextButton(
            onPressed: () {
              context.read<TodoBloc>().add(RemoveToDo(todo));
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Xóa ghi chú thành công!!!")));
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  String getDay(DateTime date) {
    switch (date.weekday) {
      case 1:
        return "Thứ Hai";
      case 2:
        return "Thứ Ba";
      case 3:
        return "Thứ Tư";
      case 4:
        return "Thứ Năm";
      case 5:
        return "Thứ Sáu";
      case 6:
        return "Thứ Bảy";
      case 7:
        return "Chủ Nhật";
      default:
        return "";
    }
  }
}
