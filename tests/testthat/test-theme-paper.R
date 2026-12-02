test_that("paper themes set the paper and ink colours", {
  for (theme in list(theme_paper(), theme_paper_void())) {
    expect_s3_class(theme, "theme")
    expect_equal(theme$plot.background@fill, "#F4F3ED")
    expect_equal(theme$geom@ink, "#4A3B2E")
  }
})

test_that("paper themes are flat by default", {
  for (theme in list(theme_paper(), theme_paper_void())) {
    expect_false(S7::S7_inherits(theme$plot.background, element_paper))
  }
})

test_that("paper themes are textured when texture is above 0", {
  themes <- list(
    theme_paper(texture = 0.05),
    theme_paper_void(texture = 0.05)
  )
  for (theme in themes) {
    expect_true(S7::S7_inherits(theme$plot.background, element_paper))
    expect_equal(theme$plot.background@texture, 0.05)
  }
})

test_that("paper themes accept other colours and textures", {
  theme <- theme_paper(paper = "white", ink = "navy", texture = 0.2)

  expect_equal(theme$plot.background@fill, "white")
  expect_equal(theme$plot.background@texture, 0.2)
  expect_equal(theme$geom@paper, "white")
  expect_equal(theme$geom@ink, "navy")
})

test_that("paper themes accept named papers", {
  expect_equal(theme_paper(paper = "warm")$plot.background@fill, "#F4F1E4")
  expect_equal(theme_paper(paper = "neutral")$plot.background@fill, "#F4F3ED")
  expect_equal(
    theme_paper_void(paper = "neutral")$plot.background@fill,
    "#F4F3ED"
  )
})

test_that("theme_paper_void() has no axes", {
  expect_s3_class(theme_paper_void()$axis.text, "ggplot2::element_blank")
})

test_that("paper themes validate the texture", {
  expect_snapshot(error = TRUE, {
    theme_paper(texture = 2)
    theme_paper(paper = 1)
    theme_paper_void(texture = "rough")
  })
})
