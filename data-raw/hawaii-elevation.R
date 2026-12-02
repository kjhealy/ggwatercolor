# Elevation of the main Hawaiian islands at about 550 m resolution, from AWS
# Terrain Tiles via elevatr. Requires elevatr and terra. Run after
# data-raw/hawaii.R.
suppressPackageStartupMessages({
  library(sf)
  library(terra)
})

load("data/hawaii.rda")

tiles <- elevatr::get_elev_raster(hawaii, z = 9, clip = "locations") |>
  rast()

grid <- rast(
  ext(vect(hawaii)) + 0.05,
  resolution = 0.005,
  crs = "EPSG:4326"
)

elevation <- project(tiles, grid, method = "average") |>
  mask(vect(hawaii)) |>
  clamp(lower = 0) |>
  round()
names(elevation) <- "elevation"

writeRaster(
  elevation,
  "inst/extdata/hawaii-elevation.tif",
  datatype = "INT2S",
  gdal = c("COMPRESS=DEFLATE", "PREDICTOR=2", "ZLEVEL=9"),
  overwrite = TRUE
)
