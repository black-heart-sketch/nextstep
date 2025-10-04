class SubjectMark {
  final String name;
  final int mark;
  final String uid;

  SubjectMark({
    required this.name,
    required this.mark,
    required this.uid,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectMark &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          mark == other.mark &&
          uid == other.uid;

  @override
  int get hashCode => name.hashCode ^ mark.hashCode ^ uid.hashCode;
}