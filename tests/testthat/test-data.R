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
