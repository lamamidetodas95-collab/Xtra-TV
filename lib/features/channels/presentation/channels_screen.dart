import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xtratv/l10n/generated/app_localizations.dart';
import '../../../core/cloudstream/cloudstream_repository.dart';
import '../../../core/cloudstream/cloudstream_models.dart';
import '../../../shared/widgets/loading_indicator.dart';

class ChannelsScreen extends ConsumerWidget {
  const ChannelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cloudStreamState = ref.watch(cloudStreamRepositoryProvider);

    // Filter only Live/IPTV providers from installed plugins
    final livePlugins = cloudStreamState.installed.where((plugin) {
      return plugin.providers.any((provider) =>
        provider.types.any((type) =>
          type.toLowerCase() == 'live' ||
          type.toLowerCase() == 'iptv'
        )
      );
    }).toList();

    // Extract all Live providers with their plugin info
    final liveProviders = <({CsInstalledPlugin plugin, CsProviderInfo provider})>[];
    for (final plugin in livePlugins) {
      for (final provider in plugin.providers) {
        if (provider.types.any((type) =>
          type.toLowerCase() == 'live' ||
          type.toLowerCase() == 'iptv'
        )) {
          liveProviders.add((plugin: plugin, provider: provider));
        }
      }
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: Row(
              children: [
                const Icon(Icons.live_tv, size: 28),
                const SizedBox(width: 8),
                Text(
                  'TV en Vivo',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Implementar búsqueda de canales
                },
                tooltip: l10n.search,
              ),
            ],
          ),

          // Check if CloudStream is enabled
          if (!cloudStreamState.enabled)
            SliverFillRemaining(
              child: _buildCloudStreamDisabled(context, theme, l10n),
            )
          // Check if loading
          else if (cloudStreamState.isLoading)
            const SliverFillRemaining(
              child: Center(child: AppLoadingIndicator()),
            )
          // Check if no Live providers installed
          else if (liveProviders.isEmpty)
            SliverFillRemaining(
              child: _buildNoProviders(context, theme, l10n),
            )
          // Show Live providers
          else
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = liveProviders[index];
                    return _buildProviderCard(
                      context,
                      theme,
                      item.plugin,
                      item.provider,
                    );
                  },
                  childCount: liveProviders.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCloudStreamDisabled(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 64,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'CloudStream Desactivado',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Activa CloudStream en Ajustes para ver canales IPTV',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                // Navigate to CloudStream settings
                Navigator.of(context).pop();
                // User needs to manually navigate to Settings > CloudStream
              },
              icon: const Icon(Icons.settings),
              label: const Text('Ir a Ajustes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoProviders(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tv_off,
              size: 64,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No hay canales IPTV',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Instala extensiones de tipo Live/IPTV desde CloudStream para ver canales',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Repositorio recomendado:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            SelectableText(
              'https://raw.githubusercontent.com/DieGon7771/HalanStreaming/builds/repo.json',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                // Navigate to CloudStream settings
                Navigator.of(context).pop();
                // User needs to manually navigate to Settings > CloudStream
              },
              icon: const Icon(Icons.extension),
              label: const Text('Gestionar Extensiones'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderCard(
    BuildContext context,
    ThemeData theme,
    CsInstalledPlugin plugin,
    CsProviderInfo provider,
  ) {
    final cs = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // TODO: Navigate to provider's channel list or home page
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Abriendo ${provider.name}...'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Provider icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: plugin.info.iconUrl != null && plugin.info.iconUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          plugin.info.iconUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.live_tv,
                            color: cs.primary,
                            size: 28,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.live_tv,
                        color: cs.primary,
                        size: 28,
                      ),
              ),
              const SizedBox(width: 16),
              // Provider info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plugin.info.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        // Type badges
                        for (final type in provider.types)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.secondaryContainer.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: cs.secondary.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              type,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSecondaryContainer,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        // Language badge
                        if (provider.lang != null && provider.lang!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.tertiaryContainer.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: cs.tertiary.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              provider.lang!.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onTertiaryContainer,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        // Main page badge
                        if (provider.hasMainPage)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: cs.primary.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.home,
                                  size: 10,
                                  color: cs.onPrimaryContainer,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Página principal',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onPrimaryContainer,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Arrow icon
              Icon(
                Icons.chevron_right,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
