{{
    config(
        materialized='view'
    )
}}

/*
    Staging model: stg_yellow_taxi_trips
    ------------------------------------
    Nettoyage et standardisation des données brutes Yellow Taxi NYC TLC 2025.
    - Cast des timestamps (stockés en NUMBER microsecondes) vers TIMESTAMP
    - Renommage des colonnes en snake_case explicite
    - Filtrage des valeurs aberrantes (distance, dates, montants, locations)
    - Vérification de cohérence financière (fare + tip <= total)
    - Déduplication des lignes identiques dans la source
*/

with raw_trips as (

    select
        VendorID,
        to_timestamp_ntz(tpep_pickup_datetime, 6) as tpep_pickup_datetime,
        to_timestamp_ntz(tpep_dropoff_datetime, 6) as tpep_dropoff_datetime,
        passenger_count,
        trip_distance,
        PULocationID,
        DOLocationID,
        RatecodeID,
        store_and_fwd_flag,
        payment_type,
        fare_amount,
        extra,
        mta_tax,
        tip_amount,
        tolls_amount,
        improvement_surcharge,
        congestion_surcharge,
        airport_fee,
        total_amount
    from {{ source('raw', 'YELLOW_TAXI_TRIPS') }}

),

cleaned as (

    select
        *,

        -- Déduplication : garder une seule ligne par combinaison unique
        row_number() over (
            partition by
                VendorID,
                tpep_pickup_datetime,
                tpep_dropoff_datetime,
                PULocationID,
                DOLocationID,
                trip_distance,
                fare_amount,
                total_amount
            order by tpep_pickup_datetime
        ) as row_num

    from raw_trips

    where
        -- Filtrage : distance strictement positive et < 1000 miles
        trip_distance > 0
        and trip_distance < 1000

        -- Filtrage : dropoff postérieur au pickup
        and tpep_dropoff_datetime > tpep_pickup_datetime

        -- Filtrage : uniquement les trajets de 2025
        and year(tpep_pickup_datetime) = 2025

        -- Filtrage : montants cohérents
        and fare_amount >= 0
        and total_amount >= 0

        -- Filtrage : nombre de passagers valide
        and passenger_count > 0

        -- Filtrage : zones de localisation renseignées
        and PULocationID is not null
        and DOLocationID is not null

        -- Filtrage : cohérence financière (fare + tip ne dépasse pas le total)
        and fare_amount + tip_amount <= total_amount

),

deduplicated as (

    select
        -- Identifiant unique du trajet (clé élargie avec distance et montants)
        {{ dbt_utils.generate_surrogate_key([
            'VendorID',
            'tpep_pickup_datetime',
            'tpep_dropoff_datetime',
            'PULocationID',
            'DOLocationID',
            'trip_distance',
            'fare_amount',
            'total_amount'
        ]) }} as trip_id,

        -- Informations vendeur
        VendorID as vendor_id,

        -- Horodatages
        tpep_pickup_datetime as pickup_datetime,
        tpep_dropoff_datetime as dropoff_datetime,

        -- Passagers et distance
        passenger_count,
        trip_distance,

        -- Localisation (zones TLC)
        PULocationID as pickup_location_id,
        DOLocationID as dropoff_location_id,

        -- Tarification
        RatecodeID as rate_code_id,
        store_and_fwd_flag,
        payment_type,

        -- Montants financiers
        fare_amount,
        extra as extra_charges,
        mta_tax,
        tip_amount,
        tolls_amount,
        improvement_surcharge,
        congestion_surcharge,
        airport_fee,
        total_amount

    from cleaned
    where row_num = 1

)

select * from deduplicated
