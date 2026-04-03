# NYC Yellow Taxi - dbt Core + Snowflake

Pipeline de transformation de données NYC TLC Yellow Taxi Trips 2025 avec dbt Core sur Snowflake.

## Architecture

```
NYC_TAXI_DB
├── RAW                  ← Données brutes (Parquet NYC TLC)
│   └── YELLOW_TAXI_TRIPS
├── base_staging         ← Nettoyage, filtrage, déduplication
│   └── stg_yellow_taxi_trips (view)
├── base_intermediate    ← Enrichissement, catégories, métriques
│   └── int_trip_metrics (view)
└── base_marts           ← Tables analytiques finales
    ├── fact_trips (table)
    ├── daily_summary (table)
    ├── zone_analysis (table)
    └── hourly_patterns (table)
```

## DAG (Lineage)

```
source(RAW.YELLOW_TAXI_TRIPS)
  → stg_yellow_taxi_trips
    → int_trip_metrics
      → fact_trips
      → daily_summary
      → zone_analysis
      → hourly_patterns
```

## Transformations implémentées

### Staging - Nettoyage des données
- Cast des timestamps (microsecondes → TIMESTAMP)
- Filtrage : distance > 0 et < 1000 miles
- Filtrage : dropoff > pickup, année 2025 uniquement
- Filtrage : montants cohérents (fare + tip ≤ total)
- Filtrage : zones de localisation non nulles
- Déduplication des lignes identiques dans la source

### Intermediate - Enrichissement
| Catégorie | Valeurs |
|-----------|---------|
| **Distance** | court (≤1 mi), moyen (1-5 mi), long (5-10 mi), tres_long (>10 mi) |
| **Période** | nuit (0-5h), rush_matin (6-9h), journee (10-15h), rush_soir (16-19h), soiree (20-23h) |
| **Jour** | semaine (lun-ven), weekend (sam-dim) |
| **Pourboire** | sans_pourboire, faible (<10%), standard (10-20%), genereux (20-30%), tres_genereux (>30%) |

Métriques calculées : durée (min), vitesse moyenne (mph), taux de pourboire (%), coût par mile.

### Marts - Tables analytiques
- **fact_trips** : Table de faits complète (toutes dimensions + métriques)
- **daily_summary** : Agrégats quotidiens (volume, revenus, pourboires, vitesse)
- **zone_analysis** : Métriques par zone TLC de départ
- **hourly_patterns** : Patterns de demande par heure et type de jour

## Installation et exécution

### Prérequis
- Python 3.12+
- dbt-core + dbt-snowflake
- Accès à un compte Snowflake avec la database NYC_TAXI_DB

### Setup local

```bash
# Installer les dépendances
pip install dbt-core dbt-snowflake

# Configurer le profil Snowflake dans ~/.dbt/profiles.yml
# (voir section Profil ci-dessous)

# Installer les packages dbt
cd dbt_core_snowflake
dbt deps

# Lancer les transformations
dbt run

# Exécuter les tests de qualité
dbt test

# Générer et consulter la documentation
dbt docs generate
dbt docs serve
```

### Profil Snowflake (~/.dbt/profiles.yml)

```yaml
dbt_core_snowflake:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <ACCOUNT>
      user: <USER>
      password: <PASSWORD>
      role: <ROLE>
      warehouse: <WAREHOUSE>
      database: NYC_TAXI_DB
      schema: base
      threads: 4
```

## Orchestration - GitHub Actions

Le pipeline s'exécute automatiquement le 1er de chaque mois (ou manuellement via `workflow_dispatch`).

Workflow : `.github/workflows/dbt_monthly.yml`

Secrets GitHub requis :
- `SNOWFLAKE_ACCOUNT`
- `SNOWFLAKE_USER`
- `SNOWFLAKE_PASSWORD`
- `SNOWFLAKE_ROLE`
- `SNOWFLAKE_WAREHOUSE`
- `SNOWFLAKE_DATABASE`

## Tests de qualité

- **unique** + **not_null** sur toutes les clés primaires
- **accepted_values** sur les catégories (distance, période, pourboire, paiement, vendeur)
- **Cohérence financière** : fare_amount + tip_amount ≤ total_amount
- **Cohérence temporelle** : dropoff > pickup, durée entre 1 et 720 minutes
