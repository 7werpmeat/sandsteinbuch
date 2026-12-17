class ClimbingRoute {
  const ClimbingRoute({
    required this.id,
    required this.name,
    required this.summit,
    required this.area,
    required this.grade,
    required this.description,
    this.isSample = false,
  });

  final int id;
  final String name;
  final String summit;
  final String area;
  final String grade;
  final String description;
  final bool isSample;
}
