#' Watercolor points
#'
#' `geom_point_watercolor()` draws each point as a small disc of paint, with
#' a darker rim, a slightly uneven edge, and pigment grain. It is the
#' watercolor counterpart of [ggplot2::geom_point()].
#'
#' @details
#' ggwatercolor computes the paint when the device draws the plot. For this
#' reason, `pooling_size`, `rim_width`, `wobble`, `wobble_size`, and
#' `grain_size` are lengths on the page in millimetres. The points have the
#' same size as those of [ggplot2::geom_point()] for the same `size`.
#'
#' With `by = "feature"`, the layer paints every point separately. This
#' takes about a hundredth of a second for each point, so a plot of
#' thousands of points is slow to draw. With `by = "fill"`, the layer paints
#' all points of one colour together. This is fast, but points of one colour
#' that touch merge into one shape.
#'
#' `blend = "multiply"` darkens the paint where points overlap, which shows
#' where points lie on top of one another. A lower `alpha` keeps crowded
#' areas easy to read.
#'
#' @section Aesthetics:
#' `geom_point_watercolor()` understands the following aesthetics:
#'
#' * `x` and `y`. The layer requires both.
#' * `colour`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#' * `size`, the size of the point.
#'
#' @inheritParams ggplot2::geom_point
#' @inheritParams geom_polygon_watercolor
#' @param by What to paint in one go: `"feature"` for each point on its own,
#'   or `"fill"` for points that share a `colour` and `alpha` together.
#'
#' @returns A ggplot2 layer.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy, colour = drv)) +
#'   geom_point_watercolor(seed = 1) +
#'   theme_paper()
#'
#' # Darken the paint where points overlap
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point_watercolor(blend = "multiply", alpha = 0.3, seed = 1) +
#'   theme_paper()
geom_point_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  by = c("feature", "fill"),
  blend = c("over", "multiply"),
  monochrome = FALSE,
  pooling = 0.2,
  pooling_size = 3,
  rim = 0.35,
  rim_width = 0.3,
  wobble = 0.15,
  wobble_size = 1.2,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  paint <- point_paint_settings(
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
    geom = GeomPointWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(paint = paint, na.rm = na.rm, ...)
  )
}

#' @rdname geom_point_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomPointWatercolor <- ggplot2::ggproto(
  "GeomPointWatercolor",
  ggplot2::Geom,
  required_aes = c("x", "y"),
  non_missing_aes = c("size", "colour"),
  default_aes = ggplot2::aes(colour = "#B9794F", alpha = 0.55, size = 3.5),
  draw_key = draw_key_point_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = point_paint_settings(),
    na.rm = FALSE
  ) {
    points <- coord$transform(data, panel_params)
    points <- points[stats::complete.cases(points[c("x", "y", "size")]), ]
    if (nrow(points) == 0) {
      return(ggplot2::zeroGrob())
    }

    paint_grob(
      geometry = NULL,
      fill = points$colour,
      alpha = points$alpha,
      settings = paint,
      page_shapes = page_discs(points$x, points$y, point_radius(points$size))
    )
  }
)

# Paint settings at the scale of a point.
point_paint_settings <- function(
  ...,
  pooling = 0.2,
  pooling_size = 3,
  rim = 0.35,
  rim_width = 0.3,
  wobble = 0.15,
  wobble_size = 1.2,
  call = rlang::caller_env()
) {
  paint_settings(
    ...,
    pooling = pooling,
    pooling_size = pooling_size,
    rim = rim,
    rim_width = rim_width,
    wobble = wobble,
    wobble_size = wobble_size,
    call = call
  )
}

# Radius in millimetres of a ggplot2 point of a given `size`. A point is a
# circle with a diameter of three quarters of its font size.
point_radius <- function(size) {
  size * ggplot2::.pt * 0.75 / 2 * 25.4 / 72.27
}
