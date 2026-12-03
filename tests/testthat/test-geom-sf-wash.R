two_squares <- function() {
  corners <- rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 1), c(0, 0))
  sf::st_sf(
    name = c("a", "b"),
    geometry = sf::st_sfc(
      sf::st_polygon(list(corners)),
      sf::st_polygon(list(corners + 3)),
      crs = 3857
    )
  )
}

test_that("geom_sf_wash() adds a wash layer and coord_sf()", {
  p <- ggplot2::ggplot(two_squares()) + geom_sf_wash(seed = 1)

  expect_s3_class(p$layers[[1]]$geom, "GeomSfWash")
  expect_s3_class(p$coordinates, "CoordSf")
  expect_s3_class(ggplot2::layer_grob(p)[[1]], "wash_grob")
})

test_that("geom_sf_wash() renders to a device", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_wash(ggplot2::aes(fill = name), direction = "both", dpi = 72)
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_sf_wash() fixes a seed when none is given", {
  layer <- geom_sf_wash()[[1]]

  expect_true(rlang::is_integerish(layer$geom_params$seed, n = 1))
})

test_that("geom_sf_wash() passes a mask to the grob without changing the limits", {
  mask <- sf::st_sfc(
    sf::st_polygon(list(rbind(c(4, 0), c(9, 0), c(9, 4), c(4, 4), c(4, 0)))),
    crs = 3857
  )
  plain <- ggplot2::ggplot(two_squares()) + geom_sf_wash(seed = 1)
  masked <- ggplot2::ggplot(two_squares()) +
    geom_sf_wash(mask = sf::st_transform(mask, 4326), seed = 1)

  grob <- ggplot2::layer_grob(masked)[[1]]
  limits <- sf::st_bbox(grob$mask)

  expect_null(ggplot2::layer_grob(plain)[[1]]$mask)
  expect_s3_class(grob$mask, "sfc")
  expect_true(is.na(sf::st_crs(grob$mask)))
  # The mask starts at the right edge of the data and runs off the panel.
  expect_gt(limits[["xmin"]], 0.9)
  expect_lt(limits[["xmin"]], 1)
  expect_gt(limits[["xmax"]], 1)
  expect_equal(grob$settings$mask_tolerance, 0.5)
  expect_equal(
    ggplot2::ggplot_build(masked)$layout$panel_params[[1]]$x_range,
    ggplot2::ggplot_build(plain)$layout$panel_params[[1]]$x_range
  )
})

test_that("geom_sf_wash() renders with a mask", {
  squares <- two_squares()
  p <- ggplot2::ggplot(squares[1, ]) +
    geom_sf_wash(mask = squares[2, ], direction = "both", dpi = 72)
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_sf_wash() draws nothing for empty data", {
  p <- ggplot2::ggplot(two_squares()[0, ]) + geom_sf_wash(seed = 1)

  expect_s3_class(ggplot2::layer_grob(p)[[1]], "zeroGrob")
})

test_that("geom_sf_wash() needs coord_sf()", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_wash(seed = 1) +
    ggplot2::coord_cartesian()

  expect_snapshot(ggplot2::layer_grob(p), error = TRUE)
})

test_that("geom_sf_wash() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_sf_wash(direction = "sideways")
    geom_sf_wash(width = -1)
    geom_sf_wash(monochrome = 1)
    geom_sf_wash(roughness = 2)
    geom_sf_wash(seed = "a")
    geom_sf_wash(mask = "land")
    geom_sf_wash(mask_tolerance = -1)
  })
})

test_that("geom_sf_wash() passes monochrome to the grob and the key", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_wash(monochrome = TRUE, seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]
  key <- GeomSfWash$draw_key(
    data.frame(fill = "#4E9DB5", alpha = 0.75),
    params = list(monochrome = TRUE),
    size = 5
  )

  expect_true(grob$settings$monochrome)
  expect_equal(key$gp$fill, ggplot2::alpha(to_grey("#4E9DB5"), 0.75))
})
