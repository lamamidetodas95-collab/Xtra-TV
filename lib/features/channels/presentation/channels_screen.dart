import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xtratv/l10n/generated/app_localizations.dart';
import '../../../core/cloudstream/cloudstream_repository.dart';
import '../../../core/cloudstream/cloudstream_models.dart';
import '../../../shared/widgets/loading_indicator.dart';

class ChannelsScreen extends ConsumerStatefulWidget {
  const ChannelsScreen({super.key});

  @override
  ConsumerState<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends ConsumerState<ChannelsScreen> {
  String _selectedCategory = 'TV';
  int? _selectedChannelIndex;

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.tv, 'name': 'TV', 'key': 'all'},
    {'icon': Icons.star, 'name': 'DESTACADOS', 'key': 'featured'},
    {'icon': Icons.movie, 'name': 'PELICULA', 'key': 'movie'},
    {'icon': Icons.live_tv, 'name': 'SERIES', 'key': 'series'},
    {'icon': Icons.child_care, 'name': 'KIDS', 'key': 'kids'},
    {'icon': Icons.animation, 'name': 'ANIME', 'key': 'anime'},
    {'icon': Icons.explore, 'name': 'EXPLORAR', 'key': 'explore'},
  ];

  @override
  Widget build(BuildContext context) {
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

    // Check states
    if (!cloudStreamState.enabled) {
      return _buildCloudStreamDisabled(context, theme, l10n);
    }

    if (cloudStreamState.isLoading) {
      return const Scaffold(
        body: Center(child: AppLoadingIndicator()),
      );
    }

    if (liveProviders.isEmpty) {
      return _buildNoProviders(context, theme, l10n);
    }

    // Auto-select first channel if none selected
    if (_selectedChannelIndex == null && liveProviders.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _selectedChannelIndex = 0);
      });
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Row(
        children: [
          // Left sidebar - Categories
          _buildCategorySidebar(theme),

          // Center - Video Player
          Expanded(
            flex: 3,
            child: _buildVideoPlayer(
              theme,
              _selectedChannelIndex != null && _selectedChannelIndex! < liveProviders.length
                  ? liveProviders[_selectedChannelIndex!]
                  : null,
            ),
          ),

          // Right sidebar - Channels list
          Container(
            width: 320,
            color: const Color(0xFF1A1A1A),
            child: _buildChannelsList(theme, liveProviders),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySidebar(ThemeData theme) {
    return Container(
      width: 200,
      color: const Color(0xFF0D0D0D),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Categories
          Expanded(
            child: ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['name'];

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category['name'] as String;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.1)
                          : Colors.transparent,
                      border: Border(
                        left: BorderSide(
                          color: isSelected ? Colors.red : Colors.transparent,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          category['icon'] as IconData,
                          color: isSelected ? Colors.white : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            category['name'] as String,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer(
    ThemeData theme,
    ({CsInstalledPlugin plugin, CsProviderInfo provider})? selectedChannel,
  ) {
    return GestureDetector(
      onTap: () {
        if (selectedChannel != null) {
          // TODO: Open fullscreen player
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Abriendo ${selectedChannel.provider.name} en pantalla completa...'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Video placeholder (or actual player)
              Center(
                child: selectedChannel != null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (selectedChannel.plugin.info.iconUrl != null &&
                              selectedChannel.plugin.info.iconUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                selectedChannel.plugin.info.iconUrl!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.live_tv,
                                  size: 120,
                                  color: Colors.white54,
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.live_tv,
                              size: 120,
                              color: Colors.white54,
                            ),
                          const SizedBox(height: 24),
                          Text(
                            selectedChannel.provider.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selectedChannel.plugin.info.name,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          const Icon(
                            Icons.play_circle_outline,
                            size: 64,
                            color: Colors.white54,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Toca para reproducir en pantalla completa',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.tv_off,
                            size: 80,
                            color: Colors.white24,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Selecciona un canal para comenzar',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),

              // Top overlay - Channel name
              if (selectedChannel != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                selectedChannel.provider.name.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bottom overlay - Fullscreen hint
              if (selectedChannel != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.fullscreen,
                          color: Colors.white70,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Toca para pantalla completa',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelsList(
    ThemeData theme,
    List<({CsInstalledPlugin plugin, CsProviderInfo provider})> channels,
  ) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.list,
                color: Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'CANALES',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Text(
                '${channels.length}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Channels list
        Expanded(
          child: ListView.builder(
            itemCount: channels.length,
            itemBuilder: (context, index) {
              final channel = channels[index];
              final isSelected = _selectedChannelIndex == index;

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedChannelIndex = index;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withOpacity(0.1)
                        : Colors.transparent,
                    border: Border(
                      left: BorderSide(
                        color: isSelected ? Colors.red : Colors.transparent,
                        width: 4,
                      ),
                      bottom: BorderSide(
                        color: Colors.white.withOpacity(0.05),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Channel icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: channel.plugin.info.iconUrl != null &&
                                channel.plugin.info.iconUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  channel.plugin.info.iconUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.live_tv,
                                    color: Colors.white54,
                                    size: 24,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.live_tv,
                                color: Colors.white54,
                                size: 24,
                              ),
                      ),
                      const SizedBox(width: 12),

                      // Channel info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              channel.provider.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              channel.plugin.info.name,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Playing indicator
                      if (isSelected)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          child: const Icon(
                            Icons.play_arrow,
                            color: Colors.red,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCloudStreamDisabled(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 64,
                color: Colors.white38,
              ),
              const SizedBox(height: 16),
              const Text(
                'CloudStream Desactivado',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Activa CloudStream en Ajustes para ver canales IPTV',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Ir a Ajustes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoProviders(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.tv_off,
                size: 64,
                color: Colors.white38,
              ),
              const SizedBox(height: 16),
              const Text(
                'No hay canales IPTV',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Instala extensiones de tipo Live/IPTV desde CloudStream',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Repositorio recomendado:',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              const SelectableText(
                'https://raw.githubusercontent.com/DieGon7771/HalanStreaming/builds/repo.json',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.extension),
                label: const Text('Gestionar Extensiones'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
