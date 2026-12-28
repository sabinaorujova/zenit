import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zenit/features/market/presentation/bloc/connection_cubit.dart';

class ReconnectListener extends StatelessWidget {
  const ReconnectListener({
    required this.onReconnected,
    required this.child,
    super.key,
  });

  final VoidCallback onReconnected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionCubit, bool>(
      listenWhen: (_, isOnline) => isOnline,
      listener: (_, _) => onReconnected(),
      child: child,
    );
  }
}
