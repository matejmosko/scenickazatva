import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:scenickazatva_app/providers/EventsProvider.dart';
import 'package:scenickazatva_app/providers/InfoProvider.dart';
import 'package:scenickazatva_app/providers/NewsProvider.dart';
import 'package:scenickazatva_app/providers/FestivalProvider.dart';
import 'package:scenickazatva_app/providers/AppSettingsProvider.dart';
import 'package:scenickazatva_app/providers/UserProvider.dart';
import 'package:scenickazatva_app/models/Festival.dart';
import 'package:scenickazatva_app/views/CalendarView.dart';
import 'package:scenickazatva_app/views/InfoView.dart';
import 'package:scenickazatva_app/views/NewsView.dart';
import 'package:scenickazatva_app/views/MagazineView.dart';
import 'package:provider/provider.dart';
import 'package:scenickazatva_app/requests/SystemServices.dart';
import 'package:scenickazatva_app/requests/AnalyticsEvents.dart';
import 'package:scenickazatva_app/widgets/ConnectivityBanner.dart';
import 'package:scenickazatva_app/widgets/DeepLinkButton.dart';

class TabPage extends StatefulWidget {
  final initialIndex;
  TabPage({required this.initialIndex});
  @override
  _TabPageState createState() => _TabPageState();
}

class _TabPageState extends State<TabPage> {
  static List<Widget> _widgetOptions = <Widget>[
    MagazineView(),
    CalendarView(),
    NewsView(),
    InfoView(),
//    MagazineView(),
  ];
  Festival festival = Festival();
  int _selectedIndex = 0;
  PageController _pageController = PageController();

  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(
      initialPage: widget.initialIndex,
      keepPage: true,
    );
  }

  void _itemTapped(int index, newsProvider, eventsProvider, infoProvider) {
    Analytics().logEvent(AnalyticsEvents.tabSelected,
        parameters: {AnalyticsEvents.paramTabIndex: index});
    setState(() {
      _selectedIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  void pageChanged(
      int index, newsProvider, eventsProvider, infoProvider) async {

    if (index == 2) {
     // newsProvider.fetchWpNews();
    } else if (index == 1) {
      // Events are updated automatically via ProxyProvider
    } else if (index == 3) {
      // Info is updated automatically via ProxyProvider
    } else if (index == 0) {
      //newsProvider.fetchWpMagazine();
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  static const _tabPaths = ['/magazine', '/events', '/news', '/info'];
  String _tabPath(int index) => _tabPaths[index.clamp(0, _tabPaths.length - 1)];

  Widget buildPageView(newsProvider, eventsProvider, infoProvider) {
    return PageView(
        controller: _pageController,
        onPageChanged: (index) {
          pageChanged(index, newsProvider, eventsProvider, infoProvider);
        },
        children: _widgetOptions);
  }

  @override
  Widget build(BuildContext context) {
    final festivalProvider = Provider.of<FestivalProvider>(context, listen: false);
    final festival = festivalProvider.festival;

    return Scaffold(
      appBar: AppBar(
        title: _selectedIndex == 0
            ? const Text("javisko.sk")
            : Consumer<AppSettingsProvider>(
                builder: (context, settings, child) {
                  if (settings.allFestivals.isEmpty) return const Text("javisko.sk");
                  return DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      dropdownColor: Theme.of(context).primaryColor,
                      style: const TextStyle(
                        fontFamily: 'Space Grotesk',
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      value: settings.allFestivals.any((f) => f.id == settings.defaultfestival)
                          ? settings.defaultfestival
                          : (settings.allFestivals.isNotEmpty ? settings.allFestivals.first.id : null),
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                      selectedItemBuilder: (context) {
                        return settings.allFestivals.map((f) {
                          final title = festivalProvider.festival.title;
                          final displayTitle = (f.id == settings.defaultfestival && title.isNotEmpty)
                                  ? title
                                  : (f.title.isEmpty ? f.id : f.title);
                          return Center(
                            child: Text(
                              displayTitle,
                              style: const TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          );
                        }).toList();
                      },
                      items: settings.allFestivals.map((f) {
                        return DropdownMenuItem<String>(
                          value: f.id,
                          child: Text(
                            (f.title.isEmpty) ? f.id : f.title,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newId) {
                        if (newId != null) {
                          settings.changeFestival(newId);
                        }
                      },
                    ),
                  );
                },
              ),
        actions: <Widget>[
          DeepLinkButton(pathOverride: _tabPath(_selectedIndex)),
          IconButton(
            icon: const Icon(Icons.bookmark_outline, color: Colors.white70),
            onPressed: () {
              context.go('/read-later');
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white70),
            onPressed: () {
              Analytics().logEvent(AnalyticsEvents.menuFavorites);
              context.go('/favorites');
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: () {
              Analytics().logEvent(AnalyticsEvents.menuSettings);
              context.go('/settings');
            },
          ),
        ],
      ),
      body: Center(
        child: buildPageView(null, null, null),
      ),
      floatingActionButton: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          if ((_selectedIndex == 1 || _selectedIndex == 3) && userProvider.canEdit) {
            return FloatingActionButton(
              onPressed: () {
                if (_selectedIndex == 1) {
                  context.go("/events/new/edit");
                } else if (_selectedIndex == 3) {
                  context.go("/info/new/edit");
                }
              },
              child: const Icon(Icons.add),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ConnectivityBanner(),
          Consumer<NewsProvider>(
            builder: (context, newsProvider, _) {
              return NavigationBar(
                  destinations: <Widget>[
                    NavigationDestination(
                      icon: Badge(
                        label: Text(newsProvider.unreadMagazineCount.toString()),
                        isLabelVisible: newsProvider.unreadMagazineCount > 0,
                        child: const Icon(Icons.menu_book),
                      ),
                      label: 'javisko.sk',
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.date_range),
                      label: festival.displayMenuTitle,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.notifications),
                      label: 'Novinky',
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.info),
                      label: 'Info',
                    ),
                  ],
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    final eventsProvider = Provider.of<EventsProvider>(context, listen: false);
                    final infoProvider = Provider.of<InfoProvider>(context, listen: false);
                    _itemTapped(index, newsProvider, eventsProvider, infoProvider);
                  });
            },
          ),
        ],
      ),
    );
  }
}
