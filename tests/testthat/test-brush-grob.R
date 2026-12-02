test_that("brush_settings() returns every setting with a seed", {
  settings <- brush_settings()

  expect_equal(settings$width_variation, 0.35)
  expect_equal(settings$pigment_variation, 0)
  expect_equal(settings$dry_brush, 0)
  expect_true(rlang::is_integerish(settings$seed, n = 1))
  expect_equal(brush_settings(seed = 4)$seed, 4)
})

test_that("brush_settings() reports errors from the calling function", {
  painter <- function(...) brush_settings(...)

  expect_snapshot(error = TRUE, {
    painter(width_variation = 2)
    painter(taper = -1)
    painter(dry_brush = "lots")
    painter(monochrome = 1)
  })
})

test_that("a brush grob draws one raster per stroke at its place", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(40, "mm")
  ))
  grob <- brush_grob(
    paths = list(
      cbind(c(0.1, 0.9), c(0.25, 0.25)),
      cbind(c(0.1, 0.9), c(0.75, 0.75)),
      cbind(c(0.5, 0.5), c(0.5, 0.5))
    ),
    colour = c("#B9794F", "#4E9DB5", "#000000"),
    alpha = c(0.7, 0.7, 0.7),
    width = c(1.5, 1.5, 1.5),
    settings = brush_settings(dpi = 127, seed = 1)
  )

  content <- grid::makeContent(grob)
  lower <- content$children[[1]]
  upper <- content$children[[2]]
  y_mm <- function(child) {
    as.numeric(child$y) + as.numeric(child$height) / 2
  }

  # The stroke with no length is dropped.
  expect_length(content$children, 2)
  expect_s3_class(lower, "rastergrob")
  expect_equal(y_mm(lower), 10, tolerance = 0.05)
  expect_equal(y_mm(upper), 30, tolerance = 0.05)
  expect_equal(as.numeric(lower$width), 48 + 2 * 2.6, tolerance = 0.2)
  expect_match(as.matrix(upper$raster)[1, 1], "^#4E9DB5")
})

test_that("a monochrome brush grob paints in grey", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(40, "mm"),
    height = grid::unit(20, "mm")
  ))
  grob <- brush_grob(
    paths = list(cbind(c(0.1, 0.9), c(0.5, 0.5))),
    colour = "#4E9DB5",
    alpha = 0.7,
    width = 1.5,
    settings = brush_settings(monochrome = TRUE, dpi = 100, seed = 1)
  )

  painted <- as.matrix(grid::makeContent(grob)$children[[1]]$raster)
  channels <- grDevices::col2rgb(painted)

  expect_true(all(channels["red", ] == channels["green", ]))
  expect_true(all(channels["green", ] == channels["blue", ]))
})
