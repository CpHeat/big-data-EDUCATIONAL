---
title: Patterns horaires
---

# Patterns de demande horaire

```sql hourly
select * from snowflake.hourly_patterns
```

```sql weekday
select * from snowflake.hourly_patterns
where is_weekend = false
```

```sql weekend
select * from snowflake.hourly_patterns
where is_weekend = true
```

## Volume de trajets par heure

<BarChart
    data={hourly}
    x=pickup_hour
    y=total_trips
    series=is_weekend
    title="Nombre de trajets par heure (semaine vs weekend)"
    type=grouped
/>

## Revenu moyen par heure

<LineChart
    data={hourly}
    x=pickup_hour
    y=avg_revenue_per_trip
    series=is_weekend
    title="Revenu moyen par trajet ($) selon l'heure"
/>

## Vitesse moyenne par heure

<LineChart
    data={hourly}
    x=pickup_hour
    y=avg_speed_mph
    series=is_weekend
    title="Vitesse moyenne (mph) par heure"
/>

## Pourboire moyen par heure

<BarChart
    data={hourly}
    x=pickup_hour
    y=avg_tip_percentage
    series=is_weekend
    title="Pourboire moyen (%) par heure"
    type=grouped
/>

## Types de trajets par heure (semaine)

<BarChart
    data={weekday}
    x=pickup_hour
    y={["pct_short_trips", "pct_long_trips"]}
    title="% courts vs longs trajets par heure (semaine)"
    type=stacked
/>

## Paiement par carte par heure

<LineChart
    data={hourly}
    x=pickup_hour
    y=pct_credit_card
    series=is_weekend
    title="% paiement carte bancaire par heure"
/>
