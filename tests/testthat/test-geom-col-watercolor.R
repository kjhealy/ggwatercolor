sales <- function() {
  data.frame(
    shop = c("a", "b", "c", "a", "b", "c"),
    kind = rep(c("x", "y"), each = 3),
    value = c(3, 5, 2, 1, 2, 4)
  )
}

test_that("rect_vertices() gives four corners per rectangle", {
  rects <- data.frame(
    xmin = c(0, 2),
    xmax = c(1, 3),
    ymin = c(0, 0),
    ymax = c(5, 7),
    fill = c("red", "blue"),
    alpha = c(0.5, 0.4)
  )

  vertices <- rect_vertices(rects)

  expect_equal(vertices$x, c(0, 1, 1, 0, 2, 3, 3, 2))
  expect_equal(vertices$y, c(0, 0, 5, 5, 0, 0, 7, 7))
  expect_equal(vertices$group, rep(1:2, each = 4))
  expect_equal(vertices$fill, rep(c("red", "blue"), each = 4))
  expect_equal(vertices$alpha, rep(c(0.5, 0.4), each = 4))
})

test_that("geom_col_watercolor() paints one unit per column", {
  p <- ggplot2::ggplot(sales()[1:3, ], ggplot2::aes(shop, value)) +
    geom_col_watercolor(seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomColWatercolor")
  expect_s3_class(grob, "paint_grob")
  expect_length(grob$geometry, 3)
})

test_that("geom_col_watercolor() stacks columns by default", {
  p <- ggplot2::ggplot(sales(), ggplot2::aes(shop, value, fill = kind)) +
    geom_col_watercolor(seed = 1)
  built <- ggplot2::layer_data(p)

  expect_length(ggplot2::layer_grob(p)[[1]]$geometry, 6)
  expect_equal(max(built$ymax), 7)
})

test_that("geom_col_watercolor() counts cases with stat = \"count\"", {
  p <- ggplot2::ggplot(sales(), ggplot2::aes(y = shop)) +
    geom_col_watercolor(stat = "count", seed = 1)
  built <- ggplot2::layer_data(p)

  expect_equal(built$xmax, c(2, 2, 2))
  expect_length(ggplot2::layer_grob(p)[[1]]$geometry, 3)
})

test_that("geom_col_watercolor() renders to a device", {
  p <- ggplot2::ggplot(sales(), ggplot2::aes(shop, value, fill = kind)) +
    geom_col_watercolor(dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_col_watercolor() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_col_watercolor(by = "bar")
    geom_col_watercolor(rim = -1)
  })
})
