const int mainRoadsNetworkLayerId = 78;
const String mainRoadsNetworkLayerName = 'Tandem Drive 1-10 All Networks';

typedef TandemDriveConstraintLayerPair = ({
  int bridge,
  int intersection,
});

const List<TandemDriveConstraintLayerPair> tandemDriveConstraintLayerPairs = [
  (bridge: 29, intersection: 30),
  (bridge: 34, intersection: 35),
  (bridge: 39, intersection: 40),
  (bridge: 44, intersection: 45),
  (bridge: 49, intersection: 50),
  (bridge: 54, intersection: 55),
  (bridge: 59, intersection: 60),
  (bridge: 64, intersection: 65),
  (bridge: 69, intersection: 70),
  (bridge: 74, intersection: 75),
];

String tandemDriveConstraintLayerName(
  int network, {
  required bool intersection,
}) =>
    'Tandem Drive Network $network '
    '${intersection ? 'Intersections' : 'Bridges'}';
