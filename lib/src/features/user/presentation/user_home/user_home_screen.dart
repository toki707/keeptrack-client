import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keeptrack/src/common_widget/app_background.dart';
import 'package:keeptrack/src/common_widget/my_app_bar.dart';
import 'package:keeptrack/src/common_widget/section_title.dart';
import 'package:keeptrack/src/common_widget/styled_card.dart';
import 'package:keeptrack/src/constants/app_sizes.dart';
import 'package:keeptrack/src/features/circuit/domain/circuit.dart';
import 'package:keeptrack/src/features/circuit/presentation/list_circuits/list_circuits_screen.dart';
import 'package:keeptrack/src/features/user/data/remote/nodejs_users_repository.dart';
import 'package:keeptrack/src/features/user/domain/user.dart';
import 'package:keeptrack/src/features/user/presentation/profile/profile_screen.dart';
import 'package:keeptrack/src/features/user/presentation/user_home/last_result_widget/last_result.dart';
import 'package:keeptrack/src/features/user/presentation/user_home/last_track_driven.dart';
import 'package:keeptrack/src/features/user/presentation/user_home/objectifs_widget/objectifs_carousel.dart';
import 'package:keeptrack/theme/theme.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key, this.user, this.circuit});

  final User? user;
  final Circuit? circuit;

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  int _pageIndex = 0;

  void _changerPage(int index) {
    setState(() {
      _pageIndex = index;
    });
    Navigator.of(context).pop();
  }

  Widget _construirePage(User currentUser) {
    switch (_pageIndex) {
      case 1:
        return const ListCircuitsScreen();
      case 2:
        return ProfileScreen(currentUser);
      default:
        return HomeScreen(currentUser);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usersListValue = ref.watch(usersListFutureProvider);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.drawerBackground,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Sizes.p16,
              vertical: Sizes.p20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    "assets/images/KeepTrack_logo.png",
                    width: Sizes.p148,
                  ),
                ),
                gapH20,
                const Divider(color: AppColors.homeCardBorder, thickness: 0.8),
                gapH12,
                _DrawerNavItem(
                  icon: Icons.home_outlined,
                  label: "Accueil",
                  estActif: _pageIndex == 0,
                  onTap: () => _changerPage(0),
                ),
                gapH8,
                _DrawerNavItem(
                  icon: Icons.route_outlined,
                  label: "Circuits",
                  estActif: _pageIndex == 1,
                  onTap: () => _changerPage(1),
                ),
                gapH8,
                _DrawerNavItem(
                  icon: Icons.person_outline,
                  label: "Profil",
                  estActif: _pageIndex == 2,
                  onTap: () => _changerPage(2),
                ),
              ],
            ),
          ),
        ),
      ),
      body: AppBackground(
        child: NestedScrollView(
          floatHeaderSlivers: true,
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            const SliverAppBar(
              floating: true,
              snap: true,
              pinned: false,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: Sizes.p64,
              flexibleSpace: MyAppBar(),
            ),
          ],
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sizes.p16),
            child: usersListValue.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(Sizes.p16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Erreur: $error', textAlign: TextAlign.center),
                      gapH12,
                      ElevatedButton(
                        onPressed: () =>
                            ref.invalidate(usersListFutureProvider),
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (users) {
                if (users.isEmpty) {
                  return const Center(child: Text('Aucun utilisateur trouvé'));
                }

                final currentUser = users.first;
                return _construirePage(currentUser);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen(this.user, {super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SectionTitle("Objectifs en cours :"),
        gapH12,
        ObjectifsCarousel(user.objectifs, user.performances),
        gapH24,
        LastResult(user),
        gapH8,
        StyledCard(
          child: Column(
            children: [
              const SectionTitle("Derniers Circuits roules :"),
              ...user.performances.reversed.map(
                (performance) => LastTrackDriven(performance.circuit),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DrawerNavItem extends StatelessWidget {
  const _DrawerNavItem({
    required this.icon,
    required this.label,
    required this.estActif,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool estActif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.p10),
        side: estActif
            ? const BorderSide(color: AppColors.homeCardBorder, width: 1)
            : BorderSide.none,
      ),
      tileColor: estActif
          ? AppColors.primaryColor.withValues(alpha: 0.35)
          : Colors.transparent,
      leading: Icon(icon, color: AppColors.textColor),
      title: Text(
        label,
        style: TextStyle(
          color: AppColors.textColor,
          fontWeight: estActif ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
