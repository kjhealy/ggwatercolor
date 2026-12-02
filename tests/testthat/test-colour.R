test_that("to_grey() gives neutral greys of the same lightness", {
  colours <- c("#4E9DB5", "#B9794F", "#D9B25A")
  greys <- to_grey(colours)
  channels <- grDevices::col2rgb(greys)

  expect_equal(channels["red", ], channels["green", ])
  expect_equal(channels["green", ], channels["blue", ])

  lightness <- function(x) {
    grDevices::convertColor(t(grDevices::col2rgb(x)) / 255, "sRGB", "Lab")[, 1]
  }
  expect_equal(lightness(greys), lightness(colours), tolerance = 0.01)
})

test_that("to_grey() leaves greys alone and handles named colours", {
  expect_equal(
    to_grey(c("#808080", "white", "black")),
    c(
      "#808080",
      "#FFFFFF",
      "#000000"
    )
  )
  expect_equal(to_grey(character()), character())
})

test_that("layer_colour() only converts for monochrome layers", {
  expect_equal(layer_colour("#4E9DB5", FALSE), "#4E9DB5")
  expect_equal(layer_colour("#4E9DB5", TRUE), to_grey("#4E9DB5"))
})
