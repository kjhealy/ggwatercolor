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

test_that("geom_sf_watercolor() adds a paint layer and coord_sf()", {
  p <- ggplot2::ggplot(two_squares()) + geom_sf_watercolor(seed = 1)

  expect_s3_class(p$layers[[1]]$geom, "GeomSfWatercolor")
  expect_s3_class(p$coordinates, "CoordSf")
  expect_s3_class(ggplot2::layer_grob(p)[[1]], "paint_grob")
})

test_that("geom_sf_watercolor() paints by feature unless told otherwise", {
  by_feature <- geom_sf_watercolor()[[1]]
  by_fill <- geom_sf_watercolor(by = "fill")[[1]]

  expect_equal(by_feature$geom_params$paint$by, "feature")
  expect_equal(by_fill$geom_params$paint$by, "fill")
})

test_that("geom_sf_watercolor() renders to a device", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_watercolor(ggplot2::aes(fill = name), dpi = 72) +
    theme_paper_void()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_sf_watercolor() fixes a seed when none is given", {
  layer <- geom_sf_watercolor()[[1]]

  expect_true(rlang::is_integerish(layer$geom_params$paint$seed, n = 1))
})

test_that("geom_sf_watercolor() draws nothing for empty data", {
  p <- ggplot2::ggplot(two_squares()[0, ]) + geom_sf_watercolor(seed = 1)

  expect_s3_class(ggplot2::layer_grob(p)[[1]], "zeroGrob")
})

test_that("geom_sf_watercolor() needs coord_sf()", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_watercolor(seed = 1) +
    ggplot2::coord_cartesian()

  expect_snapshot(ggplot2::layer_grob(p), error = TRUE)
})

test_that("geom_sf_watercolor() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_sf_watercolor(by = "group")
    geom_sf_watercolor(blend = "screen")
    geom_sf_watercolor(wobble = -1)
    geom_sf_watercolor(rim_width = 0)
    geom_sf_watercolor(seed = "a")
  })
})

test_that("geom_sf_watercolor() passes monochrome to the grob", {
  p <- ggplot2::ggplot(two_squares()) +
    geom_sf_watercolor(monochrome = TRUE, seed = 1)

  expect_true(ggplot2::layer_grob(p)[[1]]$settings$monochrome)
  expect_false(geom_sf_watercolor()[[1]]$geom_params$paint$monochrome)
})
