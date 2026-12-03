test_that("check_mask() returns the geometry of a mask", {
  shape <- sf::st_polygon(list(rbind(
    c(0, 0),
    c(1, 0),
    c(1, 1),
    c(0, 1),
    c(0, 0)
  )))
  geometry <- sf::st_sfc(shape, crs = 4326)

  expect_null(check_mask(NULL))
  expect_identical(check_mask(geometry), geometry)
  expect_identical(check_mask(sf::st_sf(id = 1, geometry = geometry)), geometry)
})

test_that("check_mask() rejects masks that it cannot use", {
  shape <- sf::st_polygon(list(rbind(
    c(0, 0),
    c(1, 0),
    c(1, 1),
    c(0, 1),
    c(0, 0)
  )))

  no_crs <- sf::st_sfc(shape)
  points <- sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)

  expect_snapshot(error = TRUE, {
    check_mask(1:3, arg = "mask")
    check_mask(no_crs, arg = "mask")
    check_mask(points, arg = "mask")
  })
})
