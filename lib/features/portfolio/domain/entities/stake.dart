import 'package:equatable/equatable.dart';

class Stake extends Equatable {
  const Stake({
    required this.quantity,
    required this.yearlyReward,
    required this.since,
  });

  static const _year = Duration(days: 365);

  final double quantity;
  final double yearlyReward;
  final DateTime since;

  double get yearly => quantity * yearlyReward / 100;

  double rewardAt(DateTime now) =>
      yearly * now.difference(since).inMicroseconds / _year.inMicroseconds;

  @override
  List<Object?> get props => [quantity, yearlyReward, since];
}
