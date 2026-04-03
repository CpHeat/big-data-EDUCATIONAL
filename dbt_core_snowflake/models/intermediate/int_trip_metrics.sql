{{
    config(
        materialized='view'
    )
}}

/*
    Intermediate model: int_trip_metrics
    -------------------------------------
    Enrichissement des trajets avec :
    - Durée du trajet en minutes
    - Vitesse moyenne (mph)
    - Catégories de distance (court ≤1mi, moyen 1-5mi, long 5-10mi, très long >10mi)
    - Période temporelle (nuit, rush_matin, journée, rush_soir, soirée)
    - Jour de la semaine et indicateur weekend
    - Taux de pourboire et catégorie de pourboire
*/

with staged_trips as (

    select * from {{ ref('stg_yellow_taxi_trips') }}

),

enriched as (

    select
        *,

        -- ============================================================
        -- Métriques temporelles
        -- ============================================================

        -- Durée du trajet en minutes
        datediff('minute', pickup_datetime, dropoff_datetime) as trip_duration_minutes,

        -- Jour de la semaine (1=lundi ... 7=dimanche)
        dayofweek(pickup_datetime) as pickup_day_of_week,

        -- Nom du jour
        dayname(pickup_datetime) as pickup_day_name,

        -- Indicateur weekend (samedi=6, dimanche=0 dans Snowflake)
        case
            when dayofweek(pickup_datetime) in (0, 6) then true
            else false
        end as is_weekend,

        -- Heure de prise en charge
        hour(pickup_datetime) as pickup_hour,

        -- Période temporelle de la journée (5 catégories avec rush)
        case
            when hour(pickup_datetime) between 0 and 5 then 'nuit'
            when hour(pickup_datetime) between 6 and 9 then 'rush_matin'
            when hour(pickup_datetime) between 10 and 15 then 'journee'
            when hour(pickup_datetime) between 16 and 19 then 'rush_soir'
            when hour(pickup_datetime) between 20 and 23 then 'soiree'
        end as time_of_day_category,

        -- ============================================================
        -- Métriques de distance
        -- ============================================================

        -- Catégorie de distance (seuils du sujet)
        case
            when trip_distance <= 1 then 'court'
            when trip_distance <= 5 then 'moyen'
            when trip_distance <= 10 then 'long'
            else 'tres_long'
        end as distance_category,

        -- ============================================================
        -- Métriques de vitesse
        -- ============================================================

        -- Vitesse moyenne en mph (protection division par zéro)
        case
            when datediff('minute', pickup_datetime, dropoff_datetime) > 0
            then round(
                trip_distance / (datediff('minute', pickup_datetime, dropoff_datetime) / 60.0),
                2
            )
            else 0
        end as average_speed_mph,

        -- ============================================================
        -- Métriques financières
        -- ============================================================

        -- Taux de pourboire (% du fare_amount)
        case
            when fare_amount > 0
            then round(tip_amount / fare_amount * 100, 2)
            else 0
        end as tip_percentage,

        -- Catégorie de pourboire
        case
            when tip_amount = 0 then 'sans_pourboire'
            when fare_amount > 0 and (tip_amount / fare_amount) < 0.10 then 'faible'
            when fare_amount > 0 and (tip_amount / fare_amount) < 0.20 then 'standard'
            when fare_amount > 0 and (tip_amount / fare_amount) < 0.30 then 'genereux'
            else 'tres_genereux'
        end as tip_category,

        -- Coût par mile
        case
            when trip_distance > 0
            then round(total_amount / trip_distance, 2)
            else 0
        end as cost_per_mile

    from staged_trips

    -- Exclure les trajets avec durée aberrante (> 12h ou < 1 min)
    where datediff('minute', pickup_datetime, dropoff_datetime) between 1 and 720

)

select * from enriched
