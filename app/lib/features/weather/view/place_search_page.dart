import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/page_width.dart';
import '../../../core/text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_content.dart';
import '../../../l10n/app_localizations.dart';
import '../data/weather_repository.dart';
import '../model/place.dart';

/// Lets the user search for a place and returns the chosen one.
class PlaceSearchPage extends ConsumerStatefulWidget {
  const PlaceSearchPage({super.key});

  static Future<Place?> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<Place>(builder: (_) => const PlaceSearchPage()));

  @override
  ConsumerState<PlaceSearchPage> createState() => _PlaceSearchPageState();
}

class _PlaceSearchPageState extends ConsumerState<PlaceSearchPage> {
  static const _minNameLength = 2;

  final _name = TextEditingController();

  int _searches = 0;

  /// Null until the first search.
  AsyncValue<List<Place>>? _places;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.choosePlace,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              TextField(
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  labelText: l10n.placeName,
                  suffixIcon: IconButton(
                    onPressed: _search,
                    tooltip: l10n.search,
                    icon: const Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_places case final places?)
                AsyncContent(
                  value: places,
                  onRetry: _search,
                  builder: (places) => [
                    if (places.isEmpty)
                      Text(
                        l10n.noPlaces,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textMuted,
                        ),
                      ),
                    for (final place in places)
                      _PlaceCard(
                        place,
                        onTap: () => Navigator.of(context).pop(place),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _search() async {
    final name = trimToNull(_name.text);
    if (name == null || name.length < _minNameLength) {
      return;
    }

    final search = ++_searches;
    setState(() => _places = const AsyncLoading());
    final places = await AsyncValue.guard(
      () => ref.read(weatherRepositoryProvider).searchPlaces(name),
    );
    // Ignore the answer if the user has searched for something else since.
    if (mounted && search == _searches) {
      setState(() => _places = places);
    }
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard(this.place, {required this.onTap});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(
          place.name,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        if (place.area.isNotEmpty)
          Text(
            place.area,
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
      ],
    ),
  );
}
