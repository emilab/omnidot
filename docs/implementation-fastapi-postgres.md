# OMNIDOT Database v2 — Implementazione consigliata (FastAPI + PostgreSQL)

Questa guida traduce i requisiti funzionali in una baseline implementabile e stabile.

## 1) Stack scelto

- **Backend:** FastAPI (Python 3.12)
- **DB:** PostgreSQL 16+
- **ORM:** SQLAlchemy 2 + Alembic
- **Validazione:** Pydantic v2
- **CSV import/export:** `csv` stdlib + `pandas` opzionale solo per debug
- **Auth:** JWT con ruoli `admin`, `editor`, `viewer`

## 2) Categorie (source of truth)

Le categorie sono seed statici e **immutabili**. Vedi file SQL seed: `db/001_init_schema.sql`.

## 3) Mappatura CSV → modello dati

Template da 36 colonne supportato integralmente.

### Asset Type
- `assetTypes_name` → `asset_types.name` (required)
- `assetTypes_description` → `asset_types.description`
- `assetTypes_productLink` → `asset_types.product_link`
- `assetTypes_mass` → `asset_types.mass`
- `assetTypes_dayRate` → `asset_types.day_rate`
- `assetTypes_weekRate` → `asset_types.week_rate`
- `assetTypes_value` → `asset_types.value`
- `assetCategories_id` → `asset_types.category_id` (required)
- `manufacturers_name` → `manufacturers.name`
- `assetType_definableFieldsName_1..10` → `asset_types.definable_fields` (array JSON)

### Asset
- `assets_tag` → `assets.tag` (required per creare asset)
- `assets_notes` → `assets.notes`
- `assets_storageLocation` → `assets.storage_location`
- `assets_dayRate` → `assets.day_rate`
- `assets_WeekRate` → `assets.week_rate` (**nota: W maiuscola nel CSV**)
- `assets_value` → `assets.value`
- `assets_mass` → `assets.mass`
- `asset_definableFields_1..10` → `assets.definable_values` (array JSON)

## 4) Regole di validazione

- `assetCategories_id` deve essere tra gli ID seedati.
- URL validi su `assetTypes_productLink` se presente.
- `mass/dayRate/weekRate/value` numeri >= 0.
- `assets_tag` non vuoto se si vuole creare/aggiornare asset.
- max 10 definable field labels/values.
- coerenza definable values: valori non possono eccedere il numero di label del type.

## 5) Regole di upsert

- **Manufacturer:** match case-insensitive su nome normalizzato (`trim/lower`).
- **Asset type:** chiave logica `(name + manufacturer_id)`.
- **Asset:** chiave univoca `tag`.
- Strategia default import: **patch** (aggiorna solo campi valorizzati in CSV).

## 6) API minima (REST)

- `GET /categories`
- `GET/POST/PATCH /manufacturers`
- `GET/POST/GET:id/PATCH:id /asset-types`
- `GET/POST/GET:id/PATCH:id /assets`
- `POST /import/assets-csv`
- `GET /export/assets-csv`

Contratto OpenAPI di esempio: `api/openapi.yaml`.

## 7) Pipeline import CSV

Per ogni riga:
1. valida `assetCategories_id`
2. upsert manufacturer
3. upsert asset type
4. aggiorna definable field labels del type (compattazione opzionale)
5. se `assets_tag` presente: upsert asset + definable values

Risposta import:
- `totalRows`
- contatori create/update per manufacturers/types/assets
- array `errors[]` con: row, field, message, rawValue

## 8) Test minimi obbligatori

- unit: categorie, parse numeri, validazione URL/range, compattazione definable fields
- integration: import solo type, type+asset, update asset, categoria invalida, rate negativo
- golden test: export coerente con CSV input atteso

## 9) Note operative

- Mantenere compatibilità con intestazione CSV originale (incl. `assets_WeekRate`).
- Non applicare scrittura diretta “assistant-like” senza preview confermata.
