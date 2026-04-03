---
title: Analyse par zone
---

# Analyse par zone géographique TLC

```sql zones
select * from snowflake.zone_analysis
```

```sql top20
select * from snowflake.zone_analysis
where total_trips > 100000
order by total_trips desc
```

## Top zones par volume de trajets

<BarChart
    data={top20}
    x=zone_name
    y=total_trips
    title="Zones avec le plus de trajets (>100k)"
    swapXY=true
/>

## Revenu moyen par zone

<BarChart
    data={top20}
    x=zone_name
    y=avg_revenue_per_trip
    title="Revenu moyen par trajet ($) - Top zones"
    swapXY=true
/>

## Pourboire moyen par zone

<BarChart
    data={top20}
    x=zone_name
    y=avg_tip_percentage
    title="Pourboire moyen (%) - Top zones"
    swapXY=true
/>

## Distance moyenne par zone

<BarChart
    data={top20}
    x=zone_name
    y=avg_trip_distance
    title="Distance moyenne (mi) - Top zones"
    swapXY=true
/>

## Répartition temporelle par zone

<BarChart
    data={top20}
    x=zone_name
    y={["pct_morning_trips", "pct_evening_trips"]}
    title="% trajets matin vs soir - Top zones"
    type=grouped
    swapXY=true
/>

## Diversité des destinations

<ScatterPlot
    data={top20}
    x=total_trips
    y=distinct_dropoff_zones
    title="Volume de trajets vs Diversité des destinations"
    xAxisTitle="Nombre de trajets"
    yAxisTitle="Zones de destination distinctes"
/>
