import 'package:flutter_test/flutter_test.dart';
import 'package:metrics/metrics.dart' show ActivityLabel;
import 'package:training_os/data/training.dart' show kSports;
import 'package:training_os/design/sand_icons.dart';
import 'package:training_os/screens/training/common.dart' show sportIcon;
import 'package:training_os/screens/training/start_flow.dart' show labelForSport;

void main() {
  test('padel, spinning and table tennis map to labels, icons and names', () {
    expect(kSports.keys, containsAll(['padel', 'spinning', 'tabletennis']));
    expect(labelForSport('padel'), ActivityLabel.padel);
    expect(labelForSport('spinning'), ActivityLabel.spinning);
    expect(labelForSport('tabletennis'), ActivityLabel.tabletennis);
    expect(sportIcon('padel'), SandIcons.padel);
    expect(sportIcon('spinning'), SandIcons.spinning);
    expect(sportIcon('tabletennis'), SandIcons.tableTennis);
    expect(ActivityLabel.padel.training, isTrue);
    expect(ActivityLabel.spinning.training, isTrue);
    expect(ActivityLabel.tabletennis.training, isTrue);
    expect(ActivityLabel.byName('padel'), ActivityLabel.padel);
  });
}
