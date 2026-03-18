import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:todo_app/bloc/todo_bloc.dart';
import 'package:todo_app/bloc/todo_event.dart';
import 'package:todo_app/bloc/todo_state.dart';
import 'package:todo_app/model/todo.dart';
import 'package:todo_app/model/tododetail.dart';
import 'package:todo_app/todo_screen.dart';

class TodoDetailScreen extends StatelessWidget {
  final ToDo todo;

  const TodoDetailScreen({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danh sách Công Việc"),
        centerTitle: true,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              context.read<TodoBloc>().add(ChangeFilter(value));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 0, child: Text("Tất cả")),
              const PopupMenuItem(value: 1, child: Text("Hoàn Thành")),
              const PopupMenuItem(value: 2, child: Text("Chưa Hoàn Thành")),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                context.read<TodoBloc>().add(SearchToDo(value));
              },
              decoration: InputDecoration(
                hintText: "Tìm kiếm công việc...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<TodoBloc, TodoState>(
              builder: (context, state) {
                final currentTodo = state.todos.firstWhere(
                  (t) => t.id == todo.id,
                );
                final list = currentTodo.list;
                Iterable<TodoDetail> details;
                if (state.filterIndex == 1) {
                  details = list.where((t) => t.isDone).toList();
                } else if (state.filterIndex == 2) {
                  details = list.where((t) => !t.isDone).toList();
                } else {
                  details = list;
                }
                if (state.searchQuery.isNotEmpty) {
                  details = details.where(
                    (t) => t.title.toLowerCase().contains(
                      state.searchQuery.toLowerCase(),
                    ),
                  );
                }
                final finalList = details.toList();
                if (finalList.isEmpty) {
                  return Center(
                    child: Text(
                      state.filterIndex == 0
                          ? "Không có nội dung!!"
                          : "Không có mục nào phù hợp với bộ lọc!",
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: details.length,
                  itemBuilder: (context, index) {
                    final detail = finalList[index];
                    return Card(
                      child: InkWell(
                        onTap: () {
                          _showToDoDetail(context, detail);
                        },
                        onLongPress: () {
                          _showDelDialog(context, detail, todo);
                        },
                        child: ListTile(
                          title: Text(detail.title),
                          trailing: Checkbox(
                            value: detail.isDone,
                            onChanged: (_) {
                              context.read<TodoBloc>().add(
                                ToggleToDoDetail(todo.id, detail.id),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(context, todo);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, ToDo todo) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nhập dữ liệu"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: "Nhập tiêu đề"),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(hintText: "Nhập nội dung"),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              context.read<TodoBloc>().add(
                AddToDoDetail(
                  todo.id,
                  TodoDetail(
                    id: DateTime.now().toString(),
                    title: titleController.text,
                    content: contentController.text,
                    date: DateTime.now(),
                    isDone: false,
                  ),
                ),
              );
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              Future.delayed(const Duration(milliseconds: 500), () {
                Fluttertoast.showToast(
                  msg: "Thêm mới thành công!!!",
                  gravity: ToastGravity.BOTTOM,
                );
              });
            },
            child: const Text("Thêm"),
          ),
        ],
      ),
    );
  }

  void _showDelDialog(BuildContext context, TodoDetail detail, ToDo todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận Xóa!"),
        content: const Text("Bạn có muốn xóa ghi chú này không???"),
        actions: [
          ElevatedButton(
            onPressed: () {
              context.read<TodoBloc>().add(
                RemoveToDoDetail(todo.id, detail.id),
              );
              Navigator.pop(context);
              Fluttertoast.showToast(
                msg: "Xóa thành công!!!",
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  void _showToDoDetail(BuildContext context, TodoDetail detail) {
    final text = detail.isDone ? "Đã Xong" : "Chưa Xong";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Center(child: Text("Chi tiết việc: ${detail.title}")),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(detail.content),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              "Trạng thái: $text",
              style: TextStyle(
                color: detail.isDone ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Ngày tạo: ${getDay(detail.date)} - ${detail.date.day}/${detail.date.month}/${detail.date.year}",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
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
