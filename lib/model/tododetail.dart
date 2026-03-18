class TodoDetail {
  final String id;
  final String title;
  final bool isDone;
  final DateTime date;
  final String content;

  const TodoDetail({
    required this.id,
    required this.title,
    required this.isDone,
    required this.date,
    required this.content,
  });

  TodoDetail copyWith({String? title, bool? isDone, String? content}) {
    return TodoDetail(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      date: date,
      content: content ?? this.content,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
    'date': date.toIso8601String(),
    'content': content,
  };

  factory TodoDetail.fromJson(Map<String, dynamic> json) => TodoDetail(
    id: json['id'],
    title: json['title'],
    isDone: json['isDone'],
    date: DateTime.parse(json['date']),
    content: json['content'],
  );
  @override
  List<Object?> get props => [id, title, isDone, date, content];
}
