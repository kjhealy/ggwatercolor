test_that("page_outlines() makes discs with radii in millimetres", {
  shapes <- page_discs(x = c(0.5, 0.25), y = c(0.5, 0.75), radius = c(2, 1))
  outlines <- page_outlines(shapes, panel_mm = c(100, 40))
  boxes <- lapply(outlines, sf::st_bbox)

  expect_length(outlines, 2)
  expect_equal(unname(boxes[[1]]), c(48, 18, 52, 22), tolerance = 0.01)
  expect_equal(unname(boxes[[2]]), c(24, 29, 26, 31), tolerance = 0.01)
})

test_that("page_outlines() makes strokes with widths in millimetres", {
  path <- cbind(c(0.1, 0.9), c(0.5, 0.5))
  shapes <- page_strokes(list(path, path), width = c(2, 4))
  outlines <- page_outlines(shapes, panel_mm = c(100, 40))
  boxes <- lapply(outlines, sf::st_bbox)

  expect_length(outlines, 2)
  expect_equal(unname(boxes[[1]]), c(9, 19, 91, 21), tolerance = 0.01)
  expect_equal(unname(boxes[[2]]), c(8, 18, 92, 22), tolerance = 0.01)
})

test_that("a paint grob paints page shapes at their size on the page", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(40, "mm")
  ))
  settings <- point_paint_settings(wobble = 0, dpi = 127, seed = 1)
  grob <- paint_grob(
    geometry = NULL,
    fill = c("#B9794F", "#4E9DB5"),
    alpha = c(0.5, 0.5),
    settings = settings,
    page_shapes = page_discs(c(0.25, 0.75), c(0.5, 0.5), radius = c(2, 4))
  )

  content <- grid::makeContent(grob)
  painted_width <- function(child) {
    opacity <- substr(as.matrix(child$raster), 8, 9)
    sum(colSums(opacity != "00") > 0)
  }

  # Five cells to a millimetre at 127 dpi.
  expect_length(content$children, 2)
  expect_equal(painted_width(content$children[[1]]), 20, tolerance = 0.15)
  expect_equal(painted_width(content$children[[2]]), 40, tolerance = 0.1)
})

test_that("stroke_settings() keeps the grain and changes the scale and seed", {
  paint <- paint_settings(
    granulation = 0.8,
    grain_size = 0.4,
    dpi = 150,
    monochrome = TRUE,
    blend = "multiply",
    seed = 5
  )
  stroke <- stroke_settings(paint)

  expect_equal(stroke$granulation, 0.8)
  expect_equal(stroke$grain_size, 0.4)
  expect_equal(stroke$dpi, 150)
  expect_true(stroke$monochrome)
  expect_equal(stroke$blend, "multiply")
  expect_lt(stroke$wobble, paint$wobble)
  expect_false(stroke$seed == paint$seed)
})
