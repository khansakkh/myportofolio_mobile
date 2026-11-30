import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});

  final ItemHomepage item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          if (item.name == 'Tambah Edukasi') {
            final allowed = await ensureLoggedIn(context);
            if (!context.mounted || !allowed) return;
            final saved = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => const EducationFormPage()),
            );
            if (context.mounted && saved == true) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EducationListScreen()),
              );
            }
            return;
          }
          if (item.name == 'Lihat Edukasi') {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EducationListScreen()),
            );
            return;
          }
          if (item.name == 'Lihat Proyek') {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProjectListScreen()),
            );
            return;
          }
          if (item.name == 'Tambah Proyek') {
            final allowed = await ensureLoggedIn(context);
            if (!context.mounted || !allowed) return;
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProjectFormPage()),
            );
            return;
          }
          if (context.read<AuthState>().isLoggedIn) {
            await logoutAndNotify(context);
          } else {
            await ensureLoggedIn(context);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  item.name == 'Logout' &&
                          !context.watch<AuthState>().isLoggedIn
                      ? 'Login'
                      : item.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
