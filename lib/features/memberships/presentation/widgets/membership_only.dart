import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';

/// A widget that builds its child only if the current user's membership level
/// A widget that builds its child only if the current user's membership level
/// is present in the provided list of [allowedMembershipIds].
class MembershipOnly extends StatefulWidget {
  final List<MembershipLevel> allowedMembershipLevels;

  /// The widget to build if the current user's membership is allowed.
  final Widget child;

  final Widget loadingWidget;
  final Widget noMembershipWidget;

  /// Creates a [MembershipGateWidget].
  ///
  /// [allowedMembershipIds] must not be null or empty.
  /// [child] must not be null.
  const MembershipOnly({
    super.key,
    required this.allowedMembershipLevels,
    required this.child,
    this.loadingWidget = const Column(
      children: [
        SizedBox(
          height: 20,
        ),
        Center(child: CircularProgressIndicator()),
        SizedBox(
          height: 20,
        ),
      ],
    ),
    this.noMembershipWidget = const SizedBox.shrink(),
  });

  @override
  State<MembershipOnly> createState() => _MembershipOnlyState();
}

class _MembershipOnlyState extends State<MembershipOnly> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrentMembershipBloc, CurrentMembershipStates>(
      builder: (context, state) {
        if (state is CurrentMembershipLoading) {
          return widget.loadingWidget;
        }
        if (state is CurrentMembershipFetched) {
          if (widget.allowedMembershipLevels
              .contains(getMembershipLevelFromId(state.data))) {
            return widget.child;
          }
        }
        return widget.noMembershipWidget;
      },
    );
  }
}
