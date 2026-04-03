{{
    config(
        materialized='table'
    )
}}

/*
    Mart model: daily_summary
    -------------------------
    Résumé quotidien des trajets Yellow Taxi NYC 2025.
    Agrégations par jour : volume, distances, revenus, pourboires, vitesse.
*/

select
    -- Dimension date
    date(pickup_datetime) as trip_date,
    pickup_day_name as day_name,
    is_weekend,

    -- Volume
    count(*) as total_trips,
    sum(passenger_count) as total_passengers,

    -- Distance
    round(avg(trip_distance), 2) as avg_trip_distance,
    round(sum(trip_distance), 2) as total_distance,

    -- Durée
    round(avg(trip_duration_minutes), 2) as avg_trip_duration_minutes,

    -- Revenus
    round(sum(fare_amount), 2) as total_fare,
    round(sum(tip_amount), 2) as total_tips,
    round(sum(total_amount), 2) as total_revenue,
    round(avg(total_amount), 2) as avg_revenue_per_trip,

    -- Pourboires
    round(avg(tip_percentage), 2) as avg_tip_percentage,
    round(
        count(case when tip_amount > 0 then 1 end) * 100.0 / count(*),
        2
    ) as pct_trips_with_tip,

    -- Vitesse
    round(avg(average_speed_mph), 2) as avg_speed_mph,

    -- Répartition par mode de paiement
    count(case when payment_type = 1 then 1 end) as credit_card_trips,
    count(case when payment_type = 2 then 1 end) as cash_trips

from {{ ref('int_trip_metrics') }}

group by
    date(pickup_datetime),
    pickup_day_name,
    is_weekend

order by trip_date
