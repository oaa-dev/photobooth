/// The four print layouts a guest can choose from before capturing photos.
/// The chosen layout's `shots` count is exactly how many photos the camera
/// captures — there's no larger pool to pick from and no retake, so every
/// captured photo goes straight into the final print.
class LayoutTemplate {
  const LayoutTemplate({
    required this.id,
    required this.label,
    required this.sublabel,
    required this.shots,
  });

  final String id;
  final String label;
  final String sublabel;
  final int shots;
}

const layoutTemplates = [
  LayoutTemplate(
      id: 'solo', label: 'SOLO SHOT', sublabel: 'For 1 photo', shots: 1),
  LayoutTemplate(
      id: 'classic4', label: 'CLASSIC 4', sublabel: 'For 4 photos', shots: 4),
  LayoutTemplate(
      id: 'trio', label: 'TRIO SHOT', sublabel: 'For 3 photos', shots: 3),
  LayoutTemplate(
      id: 'sixStrip', label: 'SIX STRIP', sublabel: 'For 6 photos', shots: 6),
];
