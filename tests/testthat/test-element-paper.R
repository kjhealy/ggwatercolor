test_that("element_paper() is a rectangle element with texture settings", {
  element <- element_paper(fill = "#F4F1E4", texture = 0.1, linewidth = 2)

  expect_true(S7::S7_inherits(element, ggplot2::element_rect))
  expect_equal(element@fill, "#F4F1E4")
  expect_equal(element@linewidth, 2)
  expect_equal(element@texture, 0.1)
  expect_equal(element@grain_size, 0.35)
})

test_that("element_paper() validates its arguments", {
  expect_snapshot(error = TRUE, {
    element_paper(texture = -1)
    element_paper(grain_size = 0)
    element_paper(seed = "a")
  })
})

test_that("paper_raster() varies around the paper colour", {
  sheet <- paper_raster(
    c(30, 40),
    colour = "#808080",
    texture = 0.1,
    grain_size = 3,
    seed = 1
  )
  brightness <- grDevices::col2rgb(as.matrix(sheet))["red", ]

  expect_s3_class(sheet, "raster")
  expect_equal(dim(sheet), c(30, 40))
  expect_gte(min(brightness), floor(128 * 0.9))
  expect_lte(max(brightness), ceiling(128 * 1.1))
  expect_gt(length(unique(brightness)), 1)
})

test_that("paper_raster() is flat without texture and stable with a seed", {
  flat <- paper_raster(c(5, 5), "#F4F1E4", texture = 0, grain_size = 3)

  expect_true(all(as.matrix(flat) == "#F4F1E4"))
  expect_equal(
    paper_raster(c(20, 20), "#F4F1E4", 0.05, 3, seed = 4),
    paper_raster(c(20, 20), "#F4F1E4", 0.05, 3, seed = 4)
  )
})

test_that("a paper element draws a raster sized to the viewport", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(2, "in"),
    height = grid::unit(1, "in")
  ))
  grob <- ggplot2::element_grob(
    element_paper(fill = "#F4F1E4", colour = NA, dpi = 50)
  )

  content <- grid::makeContent(grob)

  expect_s3_class(grob, "paper_grob")
  expect_s3_class(content$children[[1]], "rastergrob")
  expect_equal(dim(content$children[[1]]$raster), c(50, 100))
})

test_that("a paper element without a fill draws no texture", {
  grob <- ggplot2::element_grob(element_paper(fill = NA, colour = "black"))

  expect_false(inherits(grob, "paper_grob"))
})

test_that("a plot with a paper theme renders to a device", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point() +
    theme_paper(texture = 0.05)
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})
