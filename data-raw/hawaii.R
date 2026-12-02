# The eight main Hawaiian islands, from Natural Earth 1:10m states and
# provinces (public domain). Requires rnaturalearth and rnaturalearthhires.
suppressPackageStartupMessages({
  library(dplyr)
  library(sf)
  library(rnaturalearth)
})

main_islands <- c(xmin = -160.6, ymin = 18.7, xmax = -154.6, ymax = 22.4)

# Approximate centres, used only to attach names to the polygons.
centres <- tibble::tribble(
  ~island     , ~lon    , ~lat  ,
  "Hawaii"    , -155.5  , 19.6  ,
  "Maui"      , -156.3  , 20.8  ,
  "Kahoolawe" , -156.6  , 20.55 ,
  "Lanai"     , -156.93 , 20.83 ,
  "Molokai"   , -157.0  , 21.13 ,
  "Oahu"      , -158.0  , 21.45 ,
  "Kauai"     , -159.5  , 22.05 ,
  "Niihau"    , -160.15 , 21.9
) |>
  st_as_sf(coords = c("lon", "lat"), crs = 4326)

polygons <- ne_states(
  country = "united states of america",
  returnclass = "sf"
) |>
  filter(name == "Hawaii") |>
  st_geometry() |>
  st_cast("POLYGON") |>
  st_sf(geometry = _) |>
  st_filter(st_as_sfc(st_bbox(main_islands, crs = 4326)))

hawaii <- polygons |>
  mutate(island = centres$island[st_nearest_feature(geometry, centres)]) |>
  filter(as.numeric(st_area(geometry)) > 5e7) |>
  select(island, geometry) |>
  arrange(island)

stopifnot(nrow(hawaii) == 8, !anyDuplicated(hawaii$island))

usethis::use_data(hawaii, overwrite = TRUE)
