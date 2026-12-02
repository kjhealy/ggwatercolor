#' Watercolor polygons
#'
#' `geom_polygon_watercolor()` fills polygons as if with a brush, in the same
#' way as [geom_sf_watercolor()] does for simple features. Each group of
#' points is one polygon. It is the basis of [geom_col_watercolor()] and
#' [geom_area_watercolor()].
#'
#' @inherit geom_sf_watercolor details
#'
#' @section Aesthetics:
#' `geom_polygon_watercolor()` understands the following aesthetics:
#'
#' * `x` and `y`. The layer requires both.
#' * `group`, which separates the polygons.
#' * `fill`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#'
#' @inheritParams ggplot2::geom_polygon
#' @inheritParams geom_sf_watercolor
#' @param by What to paint in one go: `"feature"` for each polygon on its
#'   own, or `"fill"` for polygons that share a `fill` and `alpha` together.
#'
#' @returns A ggplot2 layer.
#' @seealso [geom_sf_watercolor()] for simple features.
#' @export
#' @examples
#' library(ggplot2)
#'
#' triangles <- data.frame(
#'   x = c(0, 4, 2, 2, 6, 4),
#'   y = c(0, 0, 3, 1, 1, 4),
#'   shape = rep(c("a", "b"), each = 3)
#' )
#'
#' ggplot(triangles, aes(x, y, fill = shape)) +
#'   geom_polygon_watercolor(seed = 1) +
#'   theme_paper()
#'
#' # Darken the paint where polygons overlap
#' ggplot(triangles, aes(x, y, fill = shape)) +
#'   geom_polygon_watercolor(blend = "multiply", seed = 1) +
#'   theme_paper()
geom_polygon_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  by = c("feature", "fill"),
  blend = c("over", "multiply"),
  monochrome = FALSE,
  pooling = 0.25,
  pooling_size = 12,
  rim = 0.25,
  rim_width = 0.5,
  wobble = 0.4,
  wobble_size = 2.5,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  paint <- paint_settings(
    by = by,
    blend = blend,
    monochrome = monochrome,
    pooling = pooling,
    pooling_size = pooling_size,
    rim = rim,
    rim_width = rim_width,
    wobble = wobble,
    wobble_size = wobble_size,
    granulation = granulation,
    grain_size = grain_size,
    dpi = dpi,
    seed = seed
  )

  ggplot2::layer(
    geom = GeomPolygonWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(paint = paint, na.rm = na.rm, ...)
  )
}

#' @rdname geom_polygon_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomPolygonWatercolor <- ggplot2::ggproto(
  "GeomPolygonWatercolor",
  ggplot2::Geom,
  required_aes = c("x", "y"),
  default_aes = ggplot2::aes(fill = "#B9794F", alpha = 0.5),
  draw_key = draw_key_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = paint_settings(),
    na.rm = FALSE
  ) {
    polygon_paint_grob(data, panel_params, coord, paint)
  }
)

#' Paint polygons given as rows of vertices
#'
#' @param data A data frame of vertices with columns `x`, `y`, `group`,
#'   `fill`, and `alpha`, in data coordinates. Each group is one polygon.
#' @param panel_params,coord The panel parameters and coord of the plot.
#' @param paint Settings from `paint_settings()`.
#'
#' @returns A paint grob, or a zero grob if there is nothing to paint.
#' @noRd
polygon_paint_grob <- function(data, panel_params, coord, paint) {
  vertices <- ggplot2::coord_munch(coord, data, panel_params, is_closed = TRUE)
  vertices <- vertices[stats::complete.cases(vertices[c("x", "y")]), ]

  polygons <- split(seq_len(nrow(vertices)), vertices$group)
  polygons <- polygons[lengths(polygons) >= 3]
  if (length(polygons) == 0) {
    return(ggplot2::zeroGrob())
  }

  outlines <- lapply(polygons, \(rows) {
    ring <- cbind(vertices$x[rows], vertices$y[rows])
    sf::st_polygon(list(rbind(ring, ring[1, ])))
  })
  first <- vapply(polygons, \(rows) rows[[1]], integer(1))

  paint_grob(
    geometry = sf::st_sfc(outlines),
    fill = vertices$fill[first],
    alpha = vertices$alpha[first],
    settings = paint
  )
}
