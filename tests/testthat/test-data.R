test_that("hawaii holds the eight main islands as polygons", {
  expect_s3_class(hawaii, "sf")
  expect_equal(nrow(hawaii), 8)
  expect_setequal(
    hawaii$island,
    c(
      "Hawaii",
      "Kahoolawe",
      "Kauai",
      "Lanai",
      "Maui",
      "Molokai",
      "Niihau",
      "Oahu"
    )
  )
  expect_equal(sf::st_crs(hawaii)$epsg, 4326)
  expect_true(all(sf::st_geometry_type(hawaii) == "POLYGON"))
})

test_that("alaska holds Alaska and its neighbours as multipolygons", {
  expect_s3_class(alaska, "sf")
  expect_equal(alaska$name, c("Alaska", "Canada", "Russia"))
  expect_equal(sf::st_crs(alaska)$epsg, 4326)
  expect_true(all(sf::st_geometry_type(alaska) == "MULTIPOLYGON"))
  expect_true(all(sf::st_is_valid(alaska)))
})

test_that("alaska_elevation() reads a raster that covers the land in alaska", {
  elevation <- alaska_elevation()
  bounds <- as.vector(terra::ext(elevation))
  land <- sf::st_bbox(alaska)

  expect_s4_class(elevation, "SpatRaster")
  expect_equal(names(elevation), "elevation")
  expect_equal(terra::nlyr(elevation), 1)
  expect_true(terra::is.lonlat(elevation))
  expect_equal(bounds[["xmin"]], land[["xmin"]], tolerance = 0.01)
  expect_equal(bounds[["ymax"]], land[["ymax"]], tolerance = 0.01)
  expect_gte(terra::minmax(elevation)[[1]], 0)
  expect_gt(terra::minmax(elevation)[[2]], 4000)
  expect_true(anyNA(terra::values(elevation)))
})
