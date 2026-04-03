select
    count(*) as total_trips,
    round(sum(total_revenue), 2) as total_revenue,
    round(avg(avg_revenue_per_trip), 2) as avg_revenue_per_trip,
    round(avg(avg_trip_distance), 2) as avg_distance,
    round(avg(avg_trip_duration_minutes), 2) as avg_duration_minutes,
    round(avg(avg_tip_percentage), 2) as avg_tip_pct,
    round(avg(avg_speed_mph), 2) as avg_speed_mph
from base_marts.daily_summary
