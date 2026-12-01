class LearnerProfile {
  LearnerProfile({
    this.name = 'Learner',
    this.streak = 0,
    this.xp = 0,
    this.cowries = 0,
    this.hearts = 5,
    this.goal = '',
    this.cadence = 'Steady',
    this.level = 'Beginner',
    this.placementDone = false,
    this.currentUnit = 1,
    this.currentLesson = 1,
  });

  String name;
  int streak;
  int xp;
  int cowries;
  int hearts;
  String goal;
  String cadence;
  String level;
  bool placementDone;
  int currentUnit;
  int currentLesson;

  factory LearnerProfile.fromJson(Map<String, dynamic> json) {
    return LearnerProfile(
      name: json['name'] as String? ?? 'Learner',
      streak: json['streak'] as int? ?? 0,
      xp: json['xp'] as int? ?? 0,
      cowries: json['cowries'] as int? ?? 0,
      hearts: json['hearts'] as int? ?? 5,
      goal: json['goal'] as String? ?? '',
      cadence: json['cadence'] as String? ?? 'Steady',
      level: json['level'] as String? ?? 'Beginner',
      placementDone: json['placement_done'] as bool? ?? false,
      currentUnit: json['current_unit'] as int? ?? 1,
      currentLesson: json['current_lesson'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streak': streak,
      'xp': xp,
      'cowries': cowries,
      'hearts': hearts,
      'goal': goal,
      'cadence': cadence,
      'level': level,
      'placement_done': placementDone,
      'current_unit': currentUnit,
      'current_lesson': currentLesson,
      // name is not updated in the backend model but kept in frontend if needed, though backend is the source of truth for profile state
    };
  }
}
