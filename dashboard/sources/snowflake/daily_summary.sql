select
    trip_date,
    day_name,
    is_weekend,
    total_trips,
    total_passengers,
    avg_trip_distance,
    total_distance,
    avg_trip_duration_minutes,
    total_fare,
    total_tips,
    total_revenue,
    avg_revenue_per_trip,
    avg_tip_percentage,
    pct_trips_with_tip,
    avg_speed_mph,
    credit_card_trips,
    cash_trips
from base_marts.daily_summary
order by trip_date
