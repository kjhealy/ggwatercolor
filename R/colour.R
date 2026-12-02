#' Convert colours to greys of the same lightness
#'
#' @param colour A character vector of colours.
#'
#' @returns A character vector of opaque grey colours, as hex strings. Each
#'   grey has the same CIE L* lightness as the colour it replaces.
#' @noRd
to_grey <- function(colour) {
  if (length(colour) == 0) {
    return(character())
  }
  srgb <- t(grDevices::col2rgb(colour)) / 255
  lab <- grDevices::convertColor(srgb, from = "sRGB", to = "Lab")
  lab[, c("a", "b")] <- 0
  grey <- clamp(grDevices::convertColor(lab, from = "Lab", to = "sRGB"))
  grDevices::rgb(grey[, 1], grey[, 2], grey[, 3])
}

# The colour to paint with, given the layer's `monochrome` setting.
layer_colour <- function(colour, monochrome) {
  if (isTRUE(monochrome)) to_grey(colour) else colour
}

#' Legend key for washes
#'
#' A flat rectangle in the colour of the wash, in grey if the layer is
#' monochrome.
#'
#' @inheritParams ggplot2::draw_key
#'
#' @returns A grob.
#' @noRd
draw_key_wash <- function(data, params, size) {
  if (isTRUE(params$monochrome)) {
    data$fill <- to_grey(data$fill %||% "#4E9DB5")
  }
  ggplot2::draw_key_rect(data, params, size)
}
