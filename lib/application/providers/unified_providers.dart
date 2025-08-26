// Central barrel file for providers.
// Keep this file strictly to exports to avoid directive-ordering issues.
export 'goals_provider.dart';
export 'heatmap_provider.dart';
export 'monthly_goals_provider.dart';
export 'nudge_settings_provider.dart';
export 'periods_provider.dart';
export 'settings_provider.dart';
export 'stats_provider.dart';
export 'streaks_provider.dart';
export 'trends_provider.dart';
export 'year_heatmap_provider.dart';

// Compat providers & shims (legacy names used across UI files)
export 'compat_stats_providers.dart';
export 'compat_shims.dart';