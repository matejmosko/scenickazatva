import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scenickazatva_app/providers/UserProvider.dart';
import 'package:scenickazatva_app/providers/EventsProvider.dart';
import 'package:scenickazatva_app/providers/FestivalProvider.dart';
import 'package:scenickazatva_app/widgets/EventListItem.dart';
import 'package:scenickazatva_app/requests/SystemServices.dart';
import 'package:scenickazatva_app/requests/AnalyticsEvents.dart';
import 'package:go_router/go_router.dart';

class FavoritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final eventsProvider = Provider.of<EventsProvider>(context);
    final festivalProvider = Provider.of<FestivalProvider>(context);
    final festival = festivalProvider.festival;

    final favoriteIds = userProvider.userData.favorites[festival.id] ?? [];
    final favoriteEvents = eventsProvider.events.where((e) => favoriteIds.contains(e.id)).toList();
    
    // Sort favorites by time
    favoriteEvents.sort((a, b) => (a.startTime ?? DateTime(0)).compareTo(b.startTime ?? DateTime(0)));

    return Scaffold(
      appBar: AppBar(
        title: Text("Moje obľúbené"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () => context.go('/'),
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () {
              Analytics().logEvent(AnalyticsEvents.menuSettings);
              context.go('/settings');
            },
          )
        ],
      ),
      body: favoriteEvents.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Zatiaľ nemáte žiadne obľúbené podujatia\npre festival ${festival.title}",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              // Bottom inset keeps the last row clear of the gesture bar
              // (edge-to-edge on Android 15+, targetSdk 35+).
              padding: EdgeInsets.fromLTRB(
                  8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
              itemCount: favoriteEvents.length,
              itemBuilder: (context, index) {
                return EventListItem(
                  event: favoriteEvents[index],
                  festival: festival,
                );
              },
            ),
    );
  }
}
