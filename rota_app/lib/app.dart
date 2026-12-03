import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/courses/presentation/cubit/course_detail_cubit.dart';
import 'features/courses/presentation/cubit/courses_cubit.dart';
import 'features/courses/presentation/cubit/saved_notes_cubit.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/note_upload/presentation/cubit/note_upload_cubit.dart';
import 'features/objections/presentation/cubit/objections_cubit.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';

class RotaApp extends StatelessWidget {
  const RotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<HomeCubit>(create: (_) => sl<HomeCubit>()),
        BlocProvider<CoursesCubit>(create: (_) => sl<CoursesCubit>()),
        BlocProvider<CourseDetailCubit>(create: (_) => sl<CourseDetailCubit>()),
        BlocProvider<SavedNotesCubit>(create: (_) => sl<SavedNotesCubit>()),
        BlocProvider<NoteUploadCubit>(create: (_) => sl<NoteUploadCubit>()),
        BlocProvider<ObjectionsCubit>(create: (_) => sl<ObjectionsCubit>()),
        BlocProvider<ProfileCubit>(create: (_) => sl<ProfileCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (BuildContext context, ThemeMode themeMode) {
          return MaterialApp.router(
            title: 'ROTA',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            themeMode: themeMode,
            routerConfig: sl<AppRouter>().router,
          );
        },
      ),
    );
  }
}
