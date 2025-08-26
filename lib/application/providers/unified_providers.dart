// lib/application/providers/unified_providers.dart

// EXPORTS UNIQUES (évite les collisions de noms)
export 'database_provider.dart' show databaseProvider;

export 'activities_provider.dart' show activitiesStreamProvider;
export 'timer_provider.dart' show activeTimerProvider;

export 'heatmap_provider.dart'
    show HeatDay, dailyTotalsProvider, last365DaysHeatmapProvider, last365HeatmapProvider, activityHeatmapProvider;

export 'stats_provider.dart'
    show
    PeriodStats,
    currentWeekStatsProvider,
    previousWeekStatsProvider,
    currentMonthStatsProvider,
    previousMonthStatsProvider,
    last365DaysFromStatsProvider;

export 'compat_stats_providers.dart'
    show
    StatsSummary,
    weekStatsSummaryProvider,
    monthStatsSummaryProvider,
    last7DaysTotalsProvider;
