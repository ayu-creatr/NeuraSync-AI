import 'models/activity_model.dart';

abstract class ActivityRepository {
  Future<List<ActivityModel>> getActivities({String? search, String? category, String? difficulty});
  Future<ActivityModel> getActivityDetail(String id);
}

class FakeActivityRepository implements ActivityRepository {
  final List<ActivityModel> _mockActivities = [
    const ActivityModel(
      id: 'a1111111-1111-1111-1111-111111111111',
      name: 'Fold Towel',
      category: 'Bimanual Coordination',
      difficulty: 'Easy',
      description: 'Rehab exercise focusing on folding a small towel using both hands on a table to improve arm and wrist coordination.',
      instructions: '1. Lay the small towel flat in front of you on the table.\n2. Reach with both hands to grab the top corners.\n3. Fold the towel in half from top to bottom.\n4. Smooth out any creases using your hands.\n5. Fold the towel again from left to right.\n6. Repeat 10 times.',
      requiredObjects: ['Towel', 'Table'],
      imageUrl: 'assets/images/towel_fold.png',
      videoUrl: 'https://example.com/videos/fold_towel.mp4',
    ),
    const ActivityModel(
      id: 'a2222222-2222-2222-2222-222222222222',
      name: 'Unscrew Bottle Cap',
      category: 'Fine Motor Skills',
      difficulty: 'Medium',
      description: 'Stabilize a bottle with your unaffected hand and use your affected hand to rotate and unscrew the cap.',
      instructions: '1. Hold the water bottle steady using your unaffected arm.\n2. Use your affected hand to grasp the cap.\n3. Turn the cap counter-clockwise to unscrew it completely.\n4. Place the cap down.\n5. Pick the cap back up and screw it back on clockwise.\n6. Repeat 5 times.',
      requiredObjects: ['Water Bottle'],
      imageUrl: 'assets/images/bottle_cap.png',
      videoUrl: 'https://example.com/videos/bottle_cap.mp4',
    ),
    const ActivityModel(
      id: 'a3333333-3333-3333-3333-333333333333',
      name: 'Pour Water from Cup',
      category: 'Gross Motor Skills',
      difficulty: 'Hard',
      description: 'Lift a filled cup with your affected hand and pour the water into another cup without spilling.',
      instructions: '1. Place two cups on the table, one filled with 100ml of water.\n2. Reach and grab the filled cup with your affected hand.\n3. Slowly lift the cup 3-5 inches off the table.\n4. Pour the water into the empty cup slowly.\n5. Place the cup back down.\n6. Repeat by pouring back and forth.',
      requiredObjects: ['Two Cups', 'Water'],
      imageUrl: 'assets/images/pour_water.png',
      videoUrl: 'https://example.com/videos/pour_water.mp4',
    ),
  ];

  @override
  Future<List<ActivityModel>> getActivities({String? search, String? category, String? difficulty}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    var results = List<ActivityModel>.from(_mockActivities);

    if (search != null && search.isNotEmpty) {
      final searchLower = search.toLowerCase();
      results = results.where((a) =>
        a.name.toLowerCase().contains(searchLower) ||
        a.description.toLowerCase().contains(searchLower)
      ).toList();
    }

    if (category != null && category.isNotEmpty && category != 'All') {
      results = results.where((a) => a.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All') {
      results = results.where((a) => a.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
    }

    return results;
  }

  @override
  Future<ActivityModel> getActivityDetail(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockActivities.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Activity not found'),
    );
  }
}
