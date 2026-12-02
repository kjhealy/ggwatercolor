square <- function(xmin, xmax, ymin, ymax) {
  sf::st_polygon(list(rbind(
    c(xmin, ymin),
    c(xmax, ymin),
    c(xmax, ymax),
    c(xmin, ymax),
    c(xmin, ymin)
  )))
}

test_settings <- function(...) {
  utils::modifyList(
    list(
      by = "feature",
      blend = "over",
      monochrome = FALSE,
      pooling = 0.25,
      pooling_size = 12,
      rim = 0.25,
      rim_width = 0.5,
      wobble = 0.4,
      wobble_size = 2.5,
      granulation = 0.35,
      grain_size = 0.25,
      dpi = 72,
      seed = 1
    ),
    list(...)
  )
}

# Draws into a 60 mm by 40 mm viewport on a null device.
local_panel <- function(env = parent.frame()) {
  withr::local_pdf(NULL, .local_envir = env)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(40, "mm")
  ))
}

test_that("paint_units() groups shapes by feature or by fill", {
  fill <- c("red", "blue", "red")
  alpha <- c(0.5, 0.5, 0.5)

  expect_equal(paint_units(fill, alpha, "feature"), list(1L, 2L, 3L))
  expect_equal(paint_units(fill, alpha, "fill"), list(c(1L, 3L), 2L))
  expect_equal(
    paint_units(fill, c(0.5, 0.5, 0.2), "fill"),
    list(1L, 2L, 3L)
  )
})

test_that("window_frame() is aligned to the frame and clipped to it", {
  frame <- wash_frame(c(60, 40), pad = 0, dpi = 25.4)

  window <- window_frame(
    frame,
    c(xmin = 10.5, ymin = 5.5, xmax = 20.5, ymax = 15.5),
    pad = 2
  )
  expect_equal(window$dims, c(15, 15))
  expect_equal(
    window[c("xmin", "xmax", "ymin", "ymax")],
    list(
      xmin = 8,
      xmax = 23,
      ymin = 3,
      ymax = 18
    )
  )

  clipped <- window_frame(
    frame,
    c(xmin = -20, ymin = 30, xmax = 5, ymax = 90),
    pad = 2
  )
  expect_equal(
    clipped[c("xmin", "xmax", "ymin", "ymax")],
    list(
      xmin = 0,
      xmax = 7,
      ymin = 28,
      ymax = 40
    )
  )
})

test_that("window_frame() returns NULL outside the frame", {
  frame <- wash_frame(c(60, 40), pad = 0, dpi = 25.4)

  expect_null(window_frame(
    frame,
    c(xmin = 100, ymin = 5, xmax = 120, ymax = 15),
    pad = 2
  ))
})

test_that("a paint grob draws one windowed raster per feature", {
  local_panel()
  shapes <- sf::st_sfc(
    square(0.1, 0.4, 0.3, 0.7),
    square(0.4, 0.7, 0.3, 0.7),
    square(0.7, 0.9, 0.3, 0.7)
  )
  grob <- paint_grob(
    shapes,
    fill = c("#B9794F", "#B9794F", "#7FA07A"),
    alpha = rep(0.5, 3),
    settings = test_settings()
  )

  content <- grid::makeContent(grob)
  frame <- wash_frame(c(60, 40), pad = 1.4, dpi = 72)

  expect_length(content$children, 3)
  expect_lt(ncol(content$children[[1]]$raster), frame$dims[[2]] / 2)
  expect_match(as.matrix(content$children[[3]]$raster)[1, 1], "^#7FA07A")
})

test_that("a paint grob draws one raster per fill with by = \"fill\"", {
  local_panel()
  shapes <- sf::st_sfc(
    square(0.1, 0.4, 0.3, 0.7),
    square(0.4, 0.7, 0.3, 0.7),
    square(0.7, 0.9, 0.3, 0.7)
  )
  grob <- paint_grob(
    shapes,
    fill = c("#B9794F", "#B9794F", "#7FA07A"),
    alpha = rep(0.5, 3),
    settings = test_settings(by = "fill")
  )

  expect_length(grid::makeContent(grob)$children, 2)
})

test_that("a paint grob skips shapes outside the panel", {
  local_panel()
  grob <- paint_grob(
    sf::st_sfc(square(0.2, 0.4, 0.3, 0.7), square(3, 4, 3, 4)),
    fill = c("#B9794F", "#B9794F"),
    alpha = c(0.5, 0.5),
    settings = test_settings()
  )

  expect_length(grid::makeContent(grob)$children, 1)
})

test_that("a paint grob with a seed draws the same paint each time", {
  local_panel()
  grob <- paint_grob(
    sf::st_sfc(square(0.3, 0.7, 0.3, 0.7)),
    fill = "#B9794F",
    alpha = 0.5,
    settings = test_settings()
  )

  expect_equal(
    grid::makeContent(grob)$children[[1]]$raster,
    grid::makeContent(grob)$children[[1]]$raster
  )
})

test_that("unit_seed() gives each unit a valid, distinct seed", {
  expect_equal(unit_seed(10, 1:3), c(10, 11, 12))
  expect_lt(unit_seed(.Machine$integer.max, 2), .Machine$integer.max)
})

test_that("blend_grobs() nests grobs in multiply groups", {
  withr::local_pdf(NULL)
  grobs <- list(grid::rectGrob(), grid::circleGrob(), grid::nullGrob())

  over <- blend_grobs(grobs, "over")
  multiplied <- blend_grobs(grobs, "multiply")

  expect_length(over, 3)
  expect_length(multiplied, 1)
  expect_s3_class(multiplied[[1]], "GridGroup")
  expect_length(blend_grobs(grobs[1], "multiply"), 1)
  expect_s3_class(blend_grobs(grobs[1], "multiply")[[1]], "rect")
})

test_that("blend_grobs() falls back with a warning on other devices", {
  local_mocked_bindings(device_supports_blend = function(blend) FALSE)
  rlang::reset_warning_verbosity("ggwatercolor_blend_unsupported")
  grobs <- list(grid::rectGrob(), grid::circleGrob())

  expect_snapshot(blended <- blend_grobs(grobs, "multiply"))
  expect_length(blended, 2)
})

test_that("a paint grob blends its units with blend = \"multiply\"", {
  local_panel()
  grob <- paint_grob(
    sf::st_sfc(square(0.1, 0.5, 0.3, 0.7), square(0.3, 0.7, 0.3, 0.7)),
    fill = c("#B9794F", "#4E9DB5"),
    alpha = c(0.5, 0.5),
    settings = test_settings(blend = "multiply")
  )

  content <- grid::makeContent(grob)

  expect_length(content$children, 1)
  expect_s3_class(content$children[[1]], "GridGroup")
})

test_that("a monochrome paint grob paints in grey", {
  local_panel()
  grob <- paint_grob(
    sf::st_sfc(square(0.3, 0.7, 0.3, 0.7)),
    fill = "#B9794F",
    alpha = 0.5,
    settings = test_settings(monochrome = TRUE)
  )

  painted <- as.matrix(grid::makeContent(grob)$children[[1]]$raster)
  channels <- grDevices::col2rgb(painted)

  expect_true(all(channels["red", ] == channels["green", ]))
  expect_true(all(channels["green", ] == channels["blue", ]))
})
