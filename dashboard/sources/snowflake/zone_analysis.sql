select
    pickup_zone_name as zone_name,
    pickup_borough as borough,
    pickup_location_id,
    total_trips,
    total_passengers,
    most_common_dropoff_zone_name,
    avg_trip_distance,
    avg_trip_duration_minutes,
    total_revenue,
    avg_revenue_per_trip,
    avg_fare,
    avg_tip_percentage,
    pct_trips_with_tip,
    avg_speed_mph,
    pct_weekend_trips,
    pct_morning_trips,
    pct_evening_trips,
    distinct_dropoff_zones
from base_marts.zone_analysis
order by total_trips desc
