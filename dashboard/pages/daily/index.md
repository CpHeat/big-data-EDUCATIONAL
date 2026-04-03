---
title: Tendances quotidiennes
---

# Analyse quotidienne des trajets

```sql daily
select * from snowflake.daily_summary
```

## Revenus : semaine vs weekend

<LineChart
    data={daily}
    x=trip_date
    y=total_revenue
    series=is_weekend
    title="Revenu quotidien par type de jour"
/>

## Volume de trajets

<BarChart
    data={daily}
    x=trip_date
    y=total_trips
    title="Nombre de trajets par jour"
/>

## Distance et durée moyennes

<LineChart
    data={daily}
    x=trip_date
    y={["avg_trip_distance", "avg_trip_duration_minutes"]}
    title="Distance (mi) et durée (min) moyennes"
/>

## Pourboires

<LineChart
    data={daily}
    x=trip_date
    y=avg_tip_percentage
    title="Taux de pourboire moyen (%)"
/>

<BarChart
    data={daily}
    x=trip_date
    y=pct_trips_with_tip
    title="% des trajets avec pourboire"
/>

## Modes de paiement

<BarChart
    data={daily}
    x=trip_date
    y={["credit_card_trips", "cash_trips"]}
    title="Trajets par mode de paiement"
    type=stacked
/>

## Vitesse moyenne

<LineChart
    data={daily}
    x=trip_date
    y=avg_speed_mph
    title="Vitesse moyenne (mph)"
/>
