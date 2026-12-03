# Elevation of Alaska and the nearby parts of Canada and Russia at about
# 2.5 km resolution, from AWS Terrain Tiles via elevatr. Requires elevatr and
# terra. Run after data-raw/alaska.R.
suppressPackageStartupMessages({
  library(sf)
  library(terra)
})

load("data/alaska.rda")

view <- st_bbox(alaska)
tiles <- elevatr::get_elev_raster(
  st_sf(geometry = st_as_sfc(view)),
  z = 5,
  clip = "bbox"
) |>
  rast()

grid <- rast(
  ext(view[["xmin"]], view[["xmax"]], view[["ymin"]], view[["ymax"]]),
  resolution = c(0.05, 0.025),
  crs = "EPSG:4326"
)

elevation <- project(tiles, grid, method = "average") |>
  mask(vect(alaska)) |>
  clamp(lower = 0)
# Heights to the nearest 10 m, which keeps the file small.
elevation <- round(elevation / 10) * 10
names(elevation) <- "elevation"

writeRaster(
  elevation,
  "inst/extdata/alaska-elevation.tif",
  datatype = "INT2S",
  gdal = c("COMPRESS=DEFLATE", "PREDICTOR=2", "ZLEVEL=9"),
  overwrite = TRUE
)
