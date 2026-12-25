// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'glass_card.dart';

/// Rich V2 botanical weather card with custom vector illustration.
/// Never invents temperature or forecast values when no live API is connected.
class GlassWeatherCard extends StatelessWidget {
  const GlassWeatherCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    this.temperatureText,
    this.humidityText,
    this.windText,
  });

  final String title;
  final String subtitle;
  final String statusLabel;
  final String? temperatureText;
  final String? humidityText;
  final String? windText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasLiveWeather = temperatureText != null;

    return GlassCard(
      enableBlur: true,
      blurSigma: 7,
      opacity: 0.94,
      tintColor: AppTheme.mainCard,
      borderColor: hasLiveWeather
          ? AppTheme.brightLeafGreen.withValues(alpha: 0.45)
          : AppTheme.cardBorder,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _WeatherIllustration(hasLiveWeather: hasLiveWeather),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppTheme.darkForestText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryText,
                  ),
                ),
                if (hasLiveWeather &&
                    (humidityText != null || windText != null)) ...[
                  const SizedBox(height: 6),
                  Text(
                    [?humidityText, ?windText].join(' • '),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: hasLiveWeather
                  ? AppTheme.highlight
                  : AppTheme.secondaryAccent.withValues(alpha: 0.22),
              border: Border.all(
                color: hasLiveWeather
                    ? AppTheme.primaryGreen.withValues(alpha: 0.30)
                    : AppTheme.secondaryAccent.withValues(alpha: 0.50),
              ),
            ),
            child: Text(
              hasLiveWeather ? temperatureText! : statusLabel,
              style:
                  (hasLiveWeather
                          ? textTheme.titleMedium
                          : textTheme.labelSmall)
                      ?.copyWith(
                        color: AppTheme.darkForestText,
                        fontWeight: FontWeight.w800,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherIllustration extends StatelessWidget {
  const _WeatherIllustration({required this.hasLiveWeather});

  final bool hasLiveWeather;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: hasLiveWeather
              ? const [Color(0xFFF6F8DC), Color(0xFFDCEBDB)]
              : [
                  AppTheme.secondarySurface,
                  AppTheme.highlight.withValues(alpha: 0.35),
                ],
        ),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.16),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 9,
            right: 10,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasLiveWeather
                    ? const Color(0xFFF3B34C)
                    : AppTheme.secondaryAccent.withValues(alpha: 0.65),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 10,
            child: Icon(
              hasLiveWeather ? Icons.cloud_rounded : Icons.cloud_off_rounded,
              size: 28,
              color: hasLiveWeather
                  ? AppTheme.primaryGreen
                  : AppTheme.darkForestText.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}
