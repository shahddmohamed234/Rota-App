enum ObjectionStatus {
  inReview('In Review'),
  resolved('Resolved'),
  rejected('Rejected');

  final String displayLabel;

  const ObjectionStatus(this.displayLabel);

  bool get isPendingOwnerAction => this == ObjectionStatus.inReview;

  bool get isFinalized =>
      this == ObjectionStatus.resolved || this == ObjectionStatus.rejected;

  String get key => name;

  static ObjectionStatus fromKey(String key) {
    return ObjectionStatus.values.firstWhere(
      (ObjectionStatus status) => status.name == key,
      orElse: () => ObjectionStatus.inReview,
    );
  }
}