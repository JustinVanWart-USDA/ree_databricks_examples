import numpy as np
import pandas as pd
import random

np.random.seed(42)
random.seed(42)

states = [
    {"state": "IA", "state_fips": "19", "counties": [("Polk", "19153", 41.6276, -93.5812), ("Black Hawk", "19013", 42.4473, -92.3046), ("Linn", "19113", 42.0664, -91.6761)]},
    {"state": "IL", "state_fips": "17", "counties": [("Cook", "17031", 41.7377, -87.6976), ("Will", "17197", 41.4436, -87.6731), ("DuPage", "17043", 41.8241, -88.0706)]},
    {"state": "KS", "state_fips": "20", "counties": [("Sedgwick", "20173", 37.6847, -97.5046), ("Johnson", "20091", 38.8996, -94.8319)]},
    {"state": "NE", "state_fips": "31", "counties": [("Douglas", "31055", 41.2949, -96.1717), ("Hall", "31079", 40.8810, -98.5021)]},
    {"state": "MN", "state_fips": "27", "counties": [("Hennepin", "27053", 44.9634, -93.2783), ("Ramsey", "27123", 45.0276, -93.1062)]}
]
crops = [
    {"crop": "CORN", "yield_mean": 180, "yield_std": 15},
    {"crop": "SOYBEANS", "yield_mean": 52, "yield_std": 6},
    {"crop": "WHEAT", "yield_mean": 45, "yield_std": 8},
    {"crop": "SORGHUM", "yield_mean": 70, "yield_std": 10}
]
years = list(range(2018, 2025))
rows = []
for state in states:
    for county in state["counties"]:
        for year in years:
            for crop in crops:
                acres = np.random.randint(1000, 500000)
                yld = np.round(np.random.normal(crop["yield_mean"], crop["yield_std"]), 1)
                rainfall = np.round(np.random.uniform(400, 1200), 1)
                soil_ph = np.round(np.random.uniform(5.5, 7.8), 2)
                rows.append([
                    year,
                    state["state"],
                    state["state_fips"],
                    county[1],
                    county[0],
                    county[2],
                    county[3],
                    crop["crop"],
                    acres,
                    yld,
                    rainfall,
                    soil_ph
                ])

df = pd.DataFrame(rows, columns=[
    "year", "state", "state_fips", "county_fips", "county_name", "lat", "lon", "crop", "acres_harvested", "yield", "rainfall_mm", "soil_ph"
])

df.to_parquet("../../data/raw/sample_ag_data.parquet", index=False)

df.to_csv("../../data/raw/sample_ag_data.csv", index=False)
df.to_parquet("../../data/raw/sample_ag_data.parquet", index=False)

print("Synthetic ag data generated and saved as CSV and Parquet. Upload to Databricks via Repos or the UI if needed.")
