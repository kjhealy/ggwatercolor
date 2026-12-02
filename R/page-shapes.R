#' Shapes with sizes on the page
#'
#' Points and lines have a position in the panel and a size on the page, so
#' their outlines can only be made when the size of the panel is known.
#' These functions describe such shapes, and `page_outlines()` makes the
#' outlines.
#'
#' @param x,y Positions in the npc coordinates of the panel.
#' @param radius Radius of each disc, in millimetres.
#' @param paths A list of two-column matrices of positions along each line,
#'   in the npc coordinates of the panel.
#' @param width Width of each stroke, in millimetres.
#'
#' @returns A list that describes the shapes, for `paint_grob()`.
#' @noRd
page_discs <- function(x, y, radius) {
  list(kind = "discs", x = x, y = y, radius = radius)
}

page_strokes <- function(paths, width) {
  list(kind = "strokes", paths = paths, width = width)
}

#' Make the outlines of page shapes
#'
#' @param shapes Shapes from `page_discs()` or `page_strokes()`.
#' @param panel_mm Width and height of the panel, in millimetres.
#'
#' @returns An `sfc` of polygons, in millimetres from the bottom left of the
#'   panel, with one polygon per disc or stroke.
#' @noRd
page_outlines <- function(shapes, panel_mm) {
  if (shapes$kind == "discs") {
    centres <- lapply(seq_along(shapes$x), \(i) {
      sf::st_point(c(shapes$x[[i]], shapes$y[[i]]) * panel_mm)
    })
    return(sf::st_buffer(sf::st_sfc(centres), shapes$radius))
  }

  lines <- lapply(shapes$paths, \(path) {
    sf::st_linestring(cbind(
      path[, 1] * panel_mm[[1]],
      path[, 2] * panel_mm[[2]]
    ))
  })
  sf::st_buffer(
    sf::st_sfc(lines),
    shapes$width / 2,
    endCapStyle = "ROUND",
    joinStyle = "ROUND"
  )
}
