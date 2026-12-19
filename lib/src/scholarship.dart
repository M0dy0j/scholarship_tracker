/// Where an application stands.
enum AppStatus {
  planning('Planning'),
  applying('Applying'),
  submitted('Submitted'),
  interview('Interview'),
  accepted('Accepted'),
  rejected('Rejected');

  const AppStatus(this.label);
  final String label;

  bool get isClosed => this == accepted || this == rejected;
}

/// One scholarship the user is tracking.
class Scholarship {
  Scholarship({
    required this.id,
    required this.name,
    required this.country,
    required this.deadline,
    this.status = AppStatus.planning,
    this.link = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final String country;
  final DateTime deadline;
  final AppStatus status;
  final String link;
  final String notes;

  /// Whole days from [today] until the deadline. Negative once it has passed.
  int daysLeft(DateTime today) {
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(deadline.year, deadline.month, deadline.day);
    return b.difference(a).inDays;
  }

  Scholarship copyWith({
    String? name,
    String? country,
    DateTime? deadline,
    AppStatus? status,
    String? link,
    String? notes,
  }) =>
      Scholarship(
        id: id,
        name: name ?? this.name,
        country: country ?? this.country,
        deadline: deadline ?? this.deadline,
        status: status ?? this.status,
        link: link ?? this.link,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'deadline': deadline.toIso8601String(),
        'status': status.name,
        'link': link,
        'notes': notes,
      };

  factory Scholarship.fromJson(Map<String, dynamic> j) => Scholarship(
        id: j['id'] as String,
        name: j['name'] as String,
        country: j['country'] as String? ?? '',
        deadline: DateTime.parse(j['deadline'] as String),
        status: AppStatus.values.firstWhere((s) => s.name == j['status'],
            orElse: () => AppStatus.planning),
        link: j['link'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
      );
}

/// Open applications first, soonest deadline first; closed ones at the end.
List<Scholarship> sortForDisplay(Iterable<Scholarship> items) {
  final list = items.toList();
  list.sort((a, b) {
    if (a.status.isClosed != b.status.isClosed) {
      return a.status.isClosed ? 1 : -1;
    }
    return a.deadline.compareTo(b.deadline);
  });
  return list;
}
