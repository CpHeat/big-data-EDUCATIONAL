{{
    config(
        materialized='table'
    )
}}

/*
    Mart model: fact_trips
    ----------------------
    Table de faits principale regroupant toutes les dimensions
    et métriques des trajets Yellow Taxi NYC 2025.
    Sert de base pour toutes les analyses ad-hoc.
*/

select
    -- Clés
    trip_id,
    vendor_id,
    pickup_location_id,
    dropoff_location_id,
    rate_code_id,
    payment_type,

    -- Dimensions temporelles
    pickup_datetime,
    dropoff_datetime,
    date(pickup_datetime) as pickup_date,
    pickup_hour,
    pickup_day_of_week,
    pickup_day_name,
    is_weekend,
    time_of_day_category,

    -- Dimensions trajet
    passenger_count,
    trip_distance,
    distance_category,
    trip_duration_minutes,
    average_speed_mph,

    -- Montants financiers
    fare_amount,
    extra_charges,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    congestion_surcharge,
    airport_fee,
    total_amount,

    -- Métriques calculées
    tip_percentage,
    tip_category,
    cost_per_mile,
    store_and_fwd_flag

from {{ ref('int_trip_metrics') }}
