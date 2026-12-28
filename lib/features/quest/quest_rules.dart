/// XP needed for level 1, 2, 3 and so on.
const levelThresholds = [0, 100, 250, 500, 850, 1300, 1900, 2600];

const dailyRecordPoints = 10;
const weeklyReviewPoints = 20;

int levelFor(int xp) => levelThresholds.lastIndexWhere((t) => xp >= t) + 1;

/// Pip's outfits. Names are stored, so never rename one.
enum Outfit {
  scarf(2),
  glasses(4),
  cap(6),
  cape(8);

  const Outfit(this.level);
  final int level;
}

/// Names are stored, so never rename one.
enum Milestone {
  firstEntry(1),
  recordingDays3(3),
  recordingDays7(7),
  recordingDays30(30),
  firstIncome(1),
  firstExpense(1),
  customCategory(1),
  firstReview(1),
  threeReviews(3),
  firstBudget(1),
  firstGoal(1),
  goalLogs4(4);

  const Milestone(this.target);
  final int target;
}
