import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xtratv/l10n/generated/app_localizations.dart';

class ChannelsScreen extends ConsumerStatefulWidget {
  const ChannelsScreen({super.key});

  @override
  ConsumerState<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends ConsumerState<ChannelsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: Text(
              'TV',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Implementar búsqueda de canales
                },
                tooltip: l10n.search,
              ),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () {
                  // TODO: Implementar filtros de categoría
                },
                tooltip: 'Filtros',
              ),
            ],
          ),
          // Contenido principal
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sección de categorías
                  _buildCategoriesSection(theme),
                  const SizedBox(height: 24),
                  // Sección de canales destacados
                  _buildFeaturedChannels(theme, l10n),
                  const SizedBox(height: 24),
                  // Sección de canales por categoría
                  _buildChannelsByCategory(theme, 'Deportes'),
                  const SizedBox(height: 24),
                  _buildChannelsByCategory(theme, 'Noticias'),
                  const SizedBox(height: 24),
                  _buildChannelsByCategory(theme, 'Entretenimiento'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(ThemeData theme) {
    final categories = [
      {'icon': Icons.sports_soccer, 'name': 'Deportes', 'color': Colors.green},
      {'icon': Icons.newspaper, 'name': 'Noticias', 'color': Colors.blue},
      {'icon': Icons.movie, 'name': 'Películas', 'color': Colors.purple},
      {'icon': Icons.tv, 'name': 'Series', 'color': Colors.orange},
      {'icon': Icons.child_care, 'name': 'Kids', 'color': Colors.pink},
      {'icon': Icons.music_note, 'name': 'Música', 'color': Colors.red},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categorías',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () {
                    // TODO: Filtrar por categoría
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 100,
                    decoration: BoxDecoration(
                      color: (category['color'] as Color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (category['color'] as Color).withOpacity(0.5),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          category['icon'] as IconData,
                          size: 32,
                          color: category['color'] as Color,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['name'] as String,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedChannels(ThemeData theme, AppLocalizations l10n) {
    // Canales de ejemplo (esto se reemplazará con datos reales)
    final featuredChannels = [
      {'name': 'ESPN', 'logo': '🏀', 'viewers': '2.5K'},
      {'name': 'CNN', 'logo': '📰', 'viewers': '1.8K'},
      {'name': 'HBO', 'logo': '🎬', 'viewers': '3.2K'},
      {'name': 'Discovery', 'logo': '🌍', 'viewers': '1.5K'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destacados',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: featuredChannels.length,
            itemBuilder: (context, index) {
              final channel = featuredChannels[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () {
                    // TODO: Reproducir canal
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 160,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo del canal (placeholder)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              channel['logo'] as String,
                              style: const TextStyle(fontSize: 40),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          channel['name'] as String,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.visibility,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              channel['viewers'] as String,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChannelsByCategory(ThemeData theme, String categoryName) {
    // Canales de ejemplo por categoría
    final channels = List.generate(
      10,
      (index) => {
        'name': '$categoryName Channel ${index + 1}',
        'logo': '📺',
        'isLive': index % 2 == 0,
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              categoryName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Ver todos
              },
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3, // Mostrar solo 3 en la vista principal
          itemBuilder: (context, index) {
            final channel = channels[index];
            return ListTile(
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    channel['logo'] as String,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              title: Text(
                channel['name'] as String,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                (channel['isLive'] as bool) ? '🔴 En vivo' : 'Offline',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: (channel['isLive'] as bool)
                      ? Colors.red
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.play_circle_outline),
                onPressed: () {
                  // TODO: Reproducir canal
                },
              ),
              onTap: () {
                // TODO: Ver detalles del canal
              },
            );
          },
        ),
      ],
    );
  }
}
