import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/di/di.dart';
import 'package:flutter_bloc_template/navigation/router.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/navigator/app_navigator.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const _navRadius = BorderRadius.vertical(top: Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    return AutoTabsScaffold(
      // Warna di balik sudut melengkung bottom nav. Diset eksplisit supaya
      // tidak muncul putih saat tema gelap.
      backgroundColor: AppColors.current.scaffoldColor,
      routes: SL.get<AppRouter>().tabRoutes,
      bottomNavigationBuilder: (context, tabsRouter) {
        SL.get<AppNavigator>().tabsRouter = tabsRouter; // <- diubah
        return Container(
          decoration: BoxDecoration(
            color: AppColors.current.otherWhite,
            borderRadius: _navRadius,
            boxShadow: [
              BoxShadow(
                color: const Color(0xff0F172A).withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: _navRadius,
            child: BottomNavigationBar(
              onTap: (index) {
                HapticFeedback.selectionClick();
                tabsRouter.setActiveIndex(index);
              },
              currentIndex: tabsRouter.activeIndex,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.current.otherWhite,
              elevation: 0,
              selectedLabelStyle: AppTextStyles.bodyXSmallBold
                  .copyWith(color: AppColors.current.primary500),
              unselectedLabelStyle: AppTextStyles.bodyXSmallMedium
                  .copyWith(color: AppColors.current.greyscale500),
              unselectedFontSize: 11,
              selectedFontSize: 11,
              useLegacyColorScheme: false,
              items: BottomTab.values
                  .mapIndexed<BottomNavigationBarItem>(
                      (idx, e) => BottomNavigationBarItem(
                            icon: e.fromWidget(idx == tabsRouter.activeIndex),
                            label: e.fromTitle(),
                          ))
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
