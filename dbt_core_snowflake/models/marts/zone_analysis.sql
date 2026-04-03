{{
    config(
        materialized='table'
    )
}}

/*
    Mart model: zone_analysis
    -------------------------
    Analyse par zone géographique TLC (pickup et dropoff).
    Jointure avec le seed taxi_zone_lookup pour afficher les noms de zones.
    Métriques de volume, revenus et caractéristiques des trajets par zone de départ.
*/

with trip_metrics as (

    select
        pickup_location_id,
        count(*) as total_trips,
        sum(passenger_count) as total_passengers,
        mode(dropoff_location_id) as most_common_dropoff_zone_id,
        round(avg(trip_distance), 2) as avg_trip_distance,
        round(avg(trip_duration_minutes), 2) as avg_trip_duration_minutes,
        round(sum(total_amount), 2) as total_revenue,
        round(avg(total_amount), 2) as avg_revenue_per_trip,
        round(avg(fare_amount), 2) as avg_fare,
        round(avg(tip_percentage), 2) as avg_tip_percentage,
        round(
            count(case when tip_amount > 0 then 1 end) * 100.0 / count(*),
            2
        ) as pct_trips_with_tip,
        round(avg(average_speed_mph), 2) as avg_speed_mph,
        round(
            count(case when is_weekend then 1 end) * 100.0 / count(*),
            2
        ) as pct_weekend_trips,
        round(
            count(case when time_of_day_category = 'rush_matin' then 1 end) * 100.0 / count(*),
            2
        ) as pct_morning_trips,
        round(
            count(case when time_of_day_category in ('rush_soir', 'soiree') then 1 end) * 100.0 / count(*),
            2
        ) as pct_evening_trips,
        count(distinct dropoff_location_id) as distinct_dropoff_zones

    from {{ ref('int_trip_metrics') }}
    group by pickup_location_id

),

zones as (

    select * from {{ ref('taxi_zone_lookup') }}

)

select
    t.pickup_location_id,
    z_pickup.Zone as pickup_zone_name,
    z_pickup.Borough as pickup_borough,
    t.total_trips,
    t.total_passengers,
    t.most_common_dropoff_zone_id,
    z_dropoff.Zone as most_common_dropoff_zone_name,
    t.avg_trip_distance,
    t.avg_trip_duration_minutes,
    t.total_revenue,
    t.avg_revenue_per_trip,
    t.avg_fare,
    t.avg_tip_percentage,
    t.pct_trips_with_tip,
    t.avg_speed_mph,
    t.pct_weekend_trips,
    t.pct_morning_trips,
    t.pct_evening_trips,
    t.distinct_dropoff_zones

from trip_metrics t
left join zones z_pickup
    on t.pickup_location_id = z_pickup.LocationID
left join zones z_dropoff
    on t.most_common_dropoff_zone_id = z_dropoff.LocationID

order by t.total_trips desc
