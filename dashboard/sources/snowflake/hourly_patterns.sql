select
    pickup_hour,
    time_of_day_category,
    is_weekend,
    total_trips,
    total_passengers,
    avg_passengers_per_trip,
    avg_trip_distance,
    avg_trip_duration_minutes,
    avg_speed_mph,
    total_revenue,
    avg_revenue_per_trip,
    avg_fare,
    avg_tip_percentage,
    pct_trips_with_tip,
    pct_short_trips,
    pct_long_trips,
    pct_credit_card
from base_marts.hourly_patterns
order by is_weekend, pickup_hour
