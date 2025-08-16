// import 'package:drift/drift.dart';
// import 'app_db.dart';

// part 'location_point_dao.g.dart';

// @DriftAccessor(tables: [LocationPoints])
// class LocationPointDao extends DatabaseAccessor<AppDatabase>
//     with _$LocationPointDaoMixin {
//   LocationPointDao(AppDatabase db) : super(db);

//   Future<int> insertPoint(LocationPointsCompanion entry) =>
//       into(locationPoints).insert(entry);

//   Stream<List<LocationPoint>> watchPointsByRoute(String routeId) =>
//       (select(locationPoints)
//             ..where((t) => t.routeId.equals(routeId))
//             ..orderBy([(t) => OrderingTerm(expression: t.timestamp)]))
//           .watch();
// }
