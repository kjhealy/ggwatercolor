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
