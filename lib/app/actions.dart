import '../core/form/entry_action.dart';
import '../features/delivery/delivery_action.dart';
import '../features/paper/paper_action.dart';
import '../features/problem/problem_action.dart';
import '../features/work/work_action.dart';

/// The buttons of the home page, five at most. A new action is one folder and
/// one line here: home, rights, routes and touch test read this list.
final entryActions = <EntryAction>[
  workAction,
  deliveryAction,
  problemAction,
  paperAction,
];
