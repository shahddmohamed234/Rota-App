enum CourseSortOption {
  codeAscending('Course Code (A-Z)'),
  titleAscending('Course Name (A-Z)'),
  mostNotes('Most Notes'),
  recentlyUpdated('Receently Updated');

  const CourseSortOption(this.displayLabel);

  final String displayLabel;
}