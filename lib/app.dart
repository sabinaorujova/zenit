import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zenit/core/theme/app_theme.dart';
import 'package:zenit/features/alerts/presentation/bloc/alerts_cubit.dart';
import 'package:zenit/features/alerts/presentation/widgets/alert_banner.dart';
import 'package:zenit/features/market/presentation/bloc/connection_cubit.dart';
import 'package:zenit/features/market/presentation/widgets/offline_banner.dart';
import 'package:zenit/features/shell/presentation/pages/shell_page.dart';
import 'package:zenit/injection.dart';

class ZenitApp extends StatelessWidget {
  const ZenitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      builder: (context, _) => MultiBlocProvider(
        providers: [
          BlocProvider(lazy: false, create: (_) => sl<AlertsCubit>()),
          BlocProvider(lazy: false, create: (_) => sl<ConnectionCubit>()),
        ],
        child: MaterialApp(
          title: 'Zenit',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          builder: (context, child) => AlertBannerHost(
            child: Stack(
              children: [
                child!,
                Positioned(
                  top: MediaQuery.paddingOf(context).top,
                  left: 0,
                  right: 0,
                  child: const Center(child: OfflineBanner()),
                ),
              ],
            ),
          ),
          home: const ShellPage(),
        ),
      ),
    );
  }
}
