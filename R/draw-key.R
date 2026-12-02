#' Legend key for watercolor fills
#'
#' `draw_key_watercolor()` draws a legend key as a small painted swatch, with
#' the same settings as the layer it describes. It is the default key of the
#' watercolor fill geoms, such as [geom_sf_watercolor()] and
#' [geom_col_watercolor()].
#'
#' @inheritParams ggplot2::draw_key
#'
#' @returns A grob.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_col_watercolor(stat = "count", seed = 1) +
#'   theme_paper()
#'
#' # Use a flat key instead
#' ggplot(mpg, aes(class, fill = drv)) +
#'   geom_col_watercolor(stat = "count", seed = 1, key_glyph = "rect") +
#'   theme_paper()
draw_key_watercolor <- function(data, params, size) {
  paint <- params$paint %||% paint_settings(seed = 1)
  paint$blend <- "over"

  inset <- 0.08
  corners <- rbind(
    c(inset, inset),
    c(1 - inset, inset),
    c(1 - inset, 1 - inset),
    c(inset, 1 - inset),
    c(inset, inset)
  )

  paint_grob(
    geometry = sf::st_sfc(sf::st_polygon(list(corners))),
    fill = data$fill %||% "#B9794F",
    alpha = data$alpha %||% 0.5,
    settings = paint
  )
}

#' Legend keys for watercolor points and smooths
#'
#' `draw_key_point_watercolor()` paints a disc of the size of the points.
#' `draw_key_smooth_watercolor()` paints a stroke, over a swatch of the band
#' if the layer shows one.
#'
#' @inheritParams ggplot2::draw_key
#'
#' @returns A grob.
#' @noRd
draw_key_point_watercolor <- function(data, params, size) {
  paint <- params$paint %||% point_paint_settings(seed = 1)
  paint$blend <- "over"

  paint_grob(
    geometry = NULL,
    fill = data$colour %||% "#B9794F",
    alpha = data$alpha %||% 0.55,
    settings = paint,
    page_shapes = page_discs(0.5, 0.5, point_radius(data$size %||% 3.5))
  )
}

draw_key_smooth_watercolor <- function(data, params, size) {
  paint <- params$paint %||% paint_settings(seed = 1)
  paint$blend <- "over"

  stroke <- paint_grob(
    geometry = NULL,
    fill = data$colour %||% "#4E9DB5",
    alpha = params$stroke_alpha %||% 0.7,
    settings = stroke_settings(paint),
    page_shapes = page_strokes(
      list(cbind(c(0.1, 0.9), c(0.5, 0.5))),
      width = data$linewidth %||% 1.2
    )
  )
  if (!isTRUE(params$se)) {
    return(stroke)
  }

  band <- data
  if (is.null(data$fill) || is.na(data$fill)) {
    band$fill <- data$colour %||% "#4E9DB5"
  }
  grid::grobTree(draw_key_watercolor(band, list(paint = paint), size), stroke)
}

#' Legend key for watercolor lines
#'
#' A short brush stroke across the key.
#'
#' @inheritParams ggplot2::draw_key
#'
#' @returns A grob.
#' @noRd
draw_key_line_watercolor <- function(data, params, size) {
  brush <- params$brush %||% brush_settings(seed = 1)
  # A key is too short for a long taper.
  brush$taper <- min(brush$taper, 1)

  brush_grob(
    paths = list(cbind(c(0.1, 0.9), c(0.5, 0.5))),
    colour = data$colour %||% "#4E9DB5",
    alpha = data$alpha %||% 0.7,
    width = data$linewidth %||% 1.2,
    settings = brush
  )
}
