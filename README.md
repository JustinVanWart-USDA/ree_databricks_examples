# NASS Databricks Examples

[![Databricks](https://img.shields.io/badge/Databricks-DBR%2010.x+-red?logo=databricks)](https://databricks.com)
[![Python](https://img.shields.io/badge/Python-3.8+-blue?logo=python)](https://python.org)
[![R](https://img.shields.io/badge/R-4.x-blue?logo=r)](https://r-project.org)

> **Estimated completion time:** 4–8 hours for all modules (self-paced)

## Table of Contents
- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Learning Path](#learning-path)
- [Quickstart](#quickstart-databricks)
- [Repository Structure](#repository-structure)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

## Overview

Hands-on Databricks learning materials tailored for **USDA NASS** and **USDA REE** training. This repository provides synthetic data examples, notebooks in Python, R, and SQL, and scripts that demonstrate ingestion, processing, visualization, mapping, and machine learning workflows on Databricks (commercial).

### What You Will Learn
- How to ingest and transform data using PySpark, SparkR, and SQL
- Building interactive visualizations with Plotly and Leaflet maps
- Training and tracking ML models with scikit-learn, Spark ML, and MLflow
- Writing to Delta Lake and organizing data in medallion architecture (bronze/silver/gold)
- Best practices for reproducible, collaborative notebooks

## Prerequisites

Before you begin, you should have:
- **Databricks workspace access** with permission to create clusters and run notebooks
- **Basic programming knowledge** in at least one of: Python, R, or SQL
- **Familiarity with data concepts**: tables, joins, aggregations
- *(Optional)* Git basics for cloning and version control

No prior Spark or Databricks experience is required—this repo teaches those skills!

## Learning Path

Follow this recommended order for the best learning experience:

| Module | Notebooks | Skills | Time |
|--------|-----------|--------|------|
| 1. Data Ingestion | `01-data-ingest` | Read CSV, Spark basics, DataFrame API | 30 min |
| 2. Data Cleaning | `02-data-cleaning` | Null handling, type casting, quality checks | 45 min |
| 3. EDA & Visualization | `03-eda-visualization` | Plotly, display(), interactive tables, maps | 1 hr |
| 4. Machine Learning | `04-ml-regression` | scikit-learn, Spark ML, MLflow tracking | 1.5 hr |
| 5. SQL & Delta | `sql/01-create-tables` | Delta Lake, SQL queries, table management | 45 min |

*Each module is available in Python, R, and SQL where applicable.*

## Quickstart (Databricks)

1. **Clone the repo** into your Databricks workspace via Repos → Add Repo → paste the GitHub URL.
2. **Create a cluster** with DBR 10.4 LTS+ (or later). Enable both Python and R.
3. **Install libraries** (choose one method):
   - *Cluster libraries (recommended):* Attach `pandas`, `plotly`, `scikit-learn`, `mlflow`, `folium`, `geopandas` via the Libraries tab.
   - *Notebook-scoped:* Run `%pip install -r requirements.txt` in the first cell.
4. **Run notebooks in order** starting with `notebooks/python/01-data-ingest.ipynb`.

> 💡 **Tip:** Use a single-node cluster (e.g., `i3.xlarge`) for learning—this keeps costs low and is sufficient for example datasets.

## Security & Data Notice

⚠️ **All datasets included are synthetic and intended for training only.**

- Do **NOT** put protected USDA data in this public example content.
- For production or sensitive data workflows, follow USDA/agency data governance.
- Run protected workloads only in an approved secure environment (USDA .gov Databricks).

## Repository Structure

```
nass-databricks-examples/
├── README.md                 # This file
├── instructions.md           # Agent scaffolding instructions
├── requirements.txt          # Python dependencies
├── data/
│   └── raw/                  # Sample CSVs for demos
├── notebooks/
│   ├── python/               # Python/PySpark notebooks
│   ├── r/                    # R/SparkR notebooks
│   └── sql/                  # SQL notebooks (Delta, queries)
├── scripts/
│   ├── python/               # Data generators, ETL helpers
│   └── r/                    # R data generation scripts
├── models/                   # Saved models & registry guidance
├── docs/                     # SECURITY.md, package lists
└── tests/                    # Smoke tests for pipelines
```

## Examples Included

| Category | Description |
|----------|-------------|
| **Data Generation** | Python and R scripts to create synthetic county-level agriculture data (yield, rainfall, soil pH) |
| **Visualization** | Interactive Plotly charts, Folium/Leaflet maps, and Databricks `display()` tables |
| **Machine Learning** | Regression (predict crop yield), classification (high/low yield), MLflow experiment tracking |
| **Delta Lake** | Create and query Delta tables, partitioning strategies, MERGE/UPSERT patterns |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `ModuleNotFoundError` | Run `%pip install <package>` or add library to cluster |
| Cluster won't start | Check quota limits; try a smaller node type |
| R kernel not available | Enable R in cluster Advanced Options → Spark → `spark.databricks.cluster.profile: serverless` is off |
| Map not rendering | Ensure `folium` or `leaflet` is installed; try `displayHTML()` for HTML output |

## Contributing

Contributions are welcome! To add new examples:
1. Fork the repo and create a feature branch.
2. Follow the naming convention: `NN-short-description.ipynb` (e.g., `05-time-series.ipynb`).
3. Include a header cell with purpose, runtime, and required libraries.
4. Submit a pull request with a descriptive commit message.

## Resources

- [Databricks Documentation](https://docs.databricks.com/)
- [Delta Lake Guide](https://docs.delta.io/latest/index.html)
- [MLflow Docs](https://mlflow.org/docs/latest/index.html)
- [USDA NASS QuickStats](https://quickstats.nass.usda.gov/) *(public data for inspiration)*

## Contact

Prepared for **USDA National Agricultural Statistics Service (NASS)** / REE training.

For questions, open an issue or contact the repository maintainer.