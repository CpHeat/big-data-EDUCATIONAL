---
title: NYC Yellow Taxi - Dashboard 2025
---

# NYC Yellow Taxi Trips 2025

Dashboard interactif des trajets Yellow Taxi de New York, alimenté par dbt Core + Snowflake.

```sql kpis
select * from snowflake.kpis
```

<BigValue
    data={kpis}
    value=total_trips
    title="Jours analysés"
/>

<BigValue
    data={kpis}
    value=total_revenue
    title="Revenu total ($)"
    fmt=num2
/>

<BigValue
    data={kpis}
    value=avg_revenue_per_trip
    title="Revenu moyen / trajet ($)"
    fmt=num2
/>

<BigValue
    data={kpis}
    value=avg_distance
    title="Distance moyenne (mi)"
    fmt=num2
/>

<BigValue
    data={kpis}
    value=avg_duration_minutes
    title="Durée moyenne (min)"
    fmt=num1
/>

<BigValue
    data={kpis}
    value=avg_tip_pct
    title="Pourboire moyen (%)"
    fmt=num1
/>

---

## Revenus quotidiens

```sql daily
select * from snowflake.daily_summary
```

<LineChart
    data={daily}
    x=trip_date
    y=total_revenue
    title="Revenu total quotidien ($)"
/>

## Volume de trajets quotidien

<BarChart
    data={daily}
    x=trip_date
    y=total_trips
    title="Nombre de trajets par jour"
/>

## Revenu moyen par trajet

<LineChart
    data={daily}
    x=trip_date
    y=avg_revenue_per_trip
    title="Revenu moyen par trajet ($)"
/>

---

Explorez les analyses détaillées :
- [Patterns horaires](/hourly)
- [Analyse par zone](/zones)
- [Tendances quotidiennes](/daily)
