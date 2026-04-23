set.seed(42)
library(dplyr)
library(tibble)
states <- list(
  list(state = "IA", state_fips = "19", counties = list(
    list(name = "Polk", fips = "19153", lat = 41.6276, lon = -93.5812),
    list(name = "Black Hawk", fips = "19013", lat = 42.4473, lon = -92.3046),
    list(name = "Linn", fips = "19113", lat = 42.0664, lon = -91.6761)
  )),
  list(state = "IL", state_fips = "17", counties = list(
    list(name = "Cook", fips = "17031", lat = 41.7377, lon = -87.6976),
    list(name = "Will", fips = "17197", lat = 41.4436, lon = -87.6731),
    list(name = "DuPage", fips = "17043", lat = 41.8241, lon = -88.0706)
  )),
  list(state = "KS", state_fips = "20", counties = list(
    list(name = "Sedgwick", fips = "20173", lat = 37.6847, lon = -97.5046),
    list(name = "Johnson", fips = "20091", lat = 38.8996, lon = -94.8319)
  )),
  list(state = "NE", state_fips = "31", counties = list(
    list(name = "Douglas", fips = "31055", lat = 41.2949, lon = -96.1717),
    list(name = "Hall", fips = "31079", lat = 40.8810, lon = -98.5021)
  )),
  list(state = "MN", state_fips = "27", counties = list(
    list(name = "Hennepin", fips = "27053", lat = 44.9634, lon = -93.2783),
    list(name = "Ramsey", fips = "27123", lat = 45.0276, lon = -93.1062)
  ))
)
crops <- list(
  list(crop = "CORN", yield_mean = 180, yield_sd = 15),
  list(crop = "SOYBEANS", yield_mean = 52, yield_sd = 6),
  list(crop = "WHEAT", yield_mean = 45, yield_sd = 8),
  list(crop = "SORGHUM", yield_mean = 70, yield_sd = 10)
)
years <- 2018:2024
rows <- list()
for (s in states) {
  for (c in s$counties) {
    for (y in years) {
      for (cr in crops) {
        acres <- sample(1000:500000, 1)
        yld <- round(rnorm(1, cr$yield_mean, cr$yield_sd), 1)
        rainfall <- round(runif(1, 400, 1200), 1)
        soil_ph <- round(runif(1, 5.5, 7.8), 2)
        rows[[length(rows)+1]] <- tibble(
          year = y,
          state = s$state,
          state_fips = s$state_fips,
          county_fips = c$fips,
          county_name = c$name,
          lat = c$lat,
          lon = c$lon,
          crop = cr$crop,
          acres_harvested = acres,
          yield = yld,
          rainfall_mm = rainfall,
          soil_ph = soil_ph
        )
      }
    }
  }
}
ag_data <- bind_rows(rows)
write.csv(ag_data, "../../data/raw/sample_ag_data.csv", row.names = FALSE)
# Optionally add geometry for mapping:
# library(sf)
# ag_data_sf <- st_as_sf(ag_data, coords = c("lon", "lat"), crs = 4326)
