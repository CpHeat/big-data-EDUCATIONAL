{{
    config(
        materialized='table'
    )
}}

/*
    Mart model: hourly_patterns
    ---------------------------
    Patterns de demande horaire des trajets Yellow Taxi NYC 2025.
    Analyse par heure et période pour identifier les pics de demande,
    les variations weekend/semaine, et les tendances financières.
*/

select
    -- Dimensions temporelles
    pickup_hour,
    time_of_day_category,
    is_weekend,

    -- Volume
    count(*) as total_trips,
    sum(passenger_count) as total_passengers,
    round(avg(passenger_count), 2) as avg_passengers_per_trip,

    -- Distance et durée
    round(avg(trip_distance), 2) as avg_trip_distance,
    round(avg(trip_duration_minutes), 2) as avg_trip_duration_minutes,
    round(avg(average_speed_mph), 2) as avg_speed_mph,

    -- Revenus
    round(sum(total_amount), 2) as total_revenue,
    round(avg(total_amount), 2) as avg_revenue_per_trip,
    round(avg(fare_amount), 2) as avg_fare,

    -- Pourboires
    round(avg(tip_percentage), 2) as avg_tip_percentage,
    round(
        count(case when tip_amount > 0 then 1 end) * 100.0 / count(*),
        2
    ) as pct_trips_with_tip,

    -- Répartition par catégorie de distance
    round(
        count(case when distance_category = 'court' then 1 end) * 100.0 / count(*),
        2
    ) as pct_short_trips,
    round(
        count(case when distance_category = 'long' or distance_category = 'tres_long' then 1 end) * 100.0 / count(*),
        2
    ) as pct_long_trips,

    -- Paiement
    round(
        count(case when payment_type = 1 then 1 end) * 100.0 / count(*),
        2
    ) as pct_credit_card

from {{ ref('int_trip_metrics') }}

group by
    pickup_hour,
    time_of_day_category,
    is_weekend

order by is_weekend, pickup_hour
