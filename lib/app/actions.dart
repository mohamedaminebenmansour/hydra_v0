import '../core/form/entry_action.dart';
import '../features/delivery/delivery_action.dart';
import '../features/evening/evening_action.dart';
import '../features/material/need_action.dart';
import '../features/money/ask_money_action.dart';
import '../features/paper/paper_action.dart';
import '../features/problem/problem_action.dart';
import '../features/say/say_action.dart';
import '../features/say/shared_action.dart';
import '../features/team/team_action.dart';
import '../features/work/work_action.dart';

/// The five buttons of the home page, « Dire » first, « Équipe » under them, then what opens from another page. A new action is one folder and
/// one line here: home, rights, routes and touch test read this list.
final entryActions = <EntryAction>[
  sayAction,
  workAction,
  deliveryAction,
  problemAction,
  paperAction,
  teamAction,
  eveningAction,
  askMoneyAction,
  sharedAction,
  replyAction,
  needAction,
  tookAction,
];
