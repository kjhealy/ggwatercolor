square <- function(xmin, xmax, ymin, ymax) {
  sf::st_polygon(list(rbind(
    c(xmin, ymin),
    c(xmax, ymin),
    c(xmax, ymax),
    c(xmin, ymax),
    c(xmin, ymin)
  )))
}

wash_settings <- function(...) {
  utils::modifyList(
    list(
      width = 4,
      direction = "out",
      monochrome = FALSE,
      fade = 1.6,
      roughness = 0,
      reach_size = 7,
      granulation = 0.5,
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

test_that("wash_frame() pads the panel and uses the requested resolution", {
  frame <- wash_frame(c(60, 40), pad = 5, dpi = 25.4)

  expect_equal(frame$cell, 1)
  expect_equal(frame$dims, c(50, 70))
  expect_equal(
    frame[c("xmin", "xmax", "ymin", "ymax")],
    list(
      xmin = -5,
      xmax = 65,
      ymin = -5,
      ymax = 45
    )
  )
})

test_that("rasterise_shapes() puts the first row at the top of the frame", {
  frame <- wash_frame(c(10, 10), pad = 0, dpi = 25.4)
  top_left <- sf::st_sfc(square(0, 5, 5, 10))

  mask <- rasterise_shapes(top_left, frame)

  expect_equal(dim(mask), c(10, 10))
  expect_true(all(mask[1:5, 1:5]))
  expect_false(any(mask[6:10, ]))
  expect_false(any(mask[, 6:10]))
})

test_that("a wash grob draws one raster per wash, sized to the frame", {
  local_panel()
  shapes <- sf::st_sfc(square(0.2, 0.4, 0.3, 0.7), square(0.6, 0.8, 0.3, 0.7))
  grob <- wash_grob(
    shapes,
    fill = c("#4E9DB5", "#B5564E"),
    alpha = c(0.75, 0.75),
    settings = wash_settings()
  )

  content <- grid::makeContent(grob)
  frame <- wash_frame(c(60, 40), pad = 4, dpi = 72)

  expect_length(content$children, 2)
  expect_s3_class(content$children[[1]], "rastergrob")
  expect_equal(dim(content$children[[1]]$raster), frame$dims)
})

test_that("an outward wash is transparent inside every shape in the layer", {
  local_panel()
  shapes <- sf::st_sfc(square(0.2, 0.5, 0.3, 0.7), square(0.5, 0.8, 0.3, 0.7))
  grob <- wash_grob(
    shapes,
    fill = c("#4E9DB5", "#B5564E"),
    alpha = c(0.75, 0.75),
    settings = wash_settings()
  )

  content <- grid::makeContent(grob)
  frame <- wash_frame(c(60, 40), pad = 4, dpi = 72)
  inside <- rasterise_shapes(shapes * diag(c(60, 40)), frame)

  for (child in content$children) {
    opacity <- substr(as.matrix(child$raster), 8, 9)
    expect_true(all(opacity[inside] == "00"))
    expect_false(all(opacity[!inside] == "00"))
  }
})

test_that("a wash grob with a seed draws the same wash each time", {
  local_panel()
  grob <- wash_grob(
    sf::st_sfc(square(0.3, 0.7, 0.3, 0.7)),
    fill = "#4E9DB5",
    alpha = 0.75,
    settings = wash_settings(roughness = 0.6)
  )

  expect_equal(
    grid::makeContent(grob)$children[[1]]$raster,
    grid::makeContent(grob)$children[[1]]$raster
  )
})

test_that("capped_dpi() only lowers resolutions that need too many cells", {
  expect_equal(capped_dpi(c(254, 254), dpi = 100, max_cells = 1e6), 100)

  rlang::reset_warning_verbosity("ggwatercolor_capped_dpi")
  expect_snapshot(capped <- capped_dpi(c(254, 254), dpi = 200, max_cells = 1e6))
  expect_equal(capped, 100)
})

test_that("wash_frame() keeps within the cell limit", {
  rlang::reset_warning_verbosity("ggwatercolor_capped_dpi")

  expect_warning(
    frame <- wash_frame(c(254, 127), pad = 0, dpi = 200, max_cells = 5e5),
    "instead of 200 dpi"
  )
  expect_lte(prod(frame$dims), 5e5 * 1.01)
  expect_equal(frame$cell, 25.4 / 100)
})

test_that("the cell limit can be set with an option", {
  withr::local_options(ggwatercolor.max_cells = 123)

  expect_equal(max_wash_cells(), 123)
})

test_that("a monochrome wash grob paints in grey", {
  local_panel()
  grob <- wash_grob(
    sf::st_sfc(square(0.3, 0.7, 0.3, 0.7)),
    fill = "#4E9DB5",
    alpha = 0.75,
    settings = wash_settings(monochrome = TRUE)
  )

  painted <- as.matrix(grid::makeContent(grob)$children[[1]]$raster)
  channels <- grDevices::col2rgb(painted)

  expect_true(all(channels["red", ] == channels["green", ]))
  expect_true(all(channels["green", ] == channels["blue", ]))
})

test_that("dry_cells() rasterises a mask and grows it by the tolerance", {
  frame <- wash_frame(c(60, 40), pad = 0, dpi = 25.4)
  mask <- sf::st_sfc(square(0.5, 1, 0, 1))

  exact <- dry_cells(mask, c(60, 40), frame, tolerance = 0)
  grown <- dry_cells(mask, c(60, 40), frame, tolerance = 5)

  expect_null(dry_cells(NULL, c(60, 40), frame))
  expect_null(dry_cells(sf::st_sfc(), c(60, 40), frame))
  expect_equal(dim(exact), frame$dims)
  expect_equal(which(exact[1, ]), 31:60)
  expect_equal(which(grown[1, ]), 26:60)
})

test_that("a wash grob paints no wash on its mask", {
  local_panel()
  shape <- sf::st_sfc(square(0.3, 0.5, 0.3, 0.7))
  mask <- sf::st_sfc(square(0.5, 0.9, 0, 1))
  masked_grob <- function(mask) {
    wash_grob(
      shape,
      fill = "#4E9DB5",
      alpha = 0.75,
      settings = wash_settings(mask_tolerance = 0),
      mask = mask
    )
  }
  frame <- wash_frame(c(60, 40), pad = 4, dpi = 72)
  dry <- rasterise_shapes(mask * diag(c(60, 40)), frame)

  plain <- grid::makeContent(masked_grob(NULL))$children[[1]]
  masked <- grid::makeContent(masked_grob(mask))$children[[1]]
  plain_opacity <- substr(as.matrix(plain$raster), 8, 9)
  masked_opacity <- substr(as.matrix(masked$raster), 8, 9)

  expect_false(all(plain_opacity[dry] == "00"))
  expect_true(all(masked_opacity[dry] == "00"))
  expect_equal(masked_opacity[!dry], plain_opacity[!dry])
})
