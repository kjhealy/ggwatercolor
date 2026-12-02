#' Watercolor lines
#'
#' `geom_line_watercolor()` and `geom_path_watercolor()` paint each line as
#' one stroke of a brush. The stroke gets wider and narrower along the line,
#' and narrows at each end. They are the watercolor counterparts of
#' [ggplot2::geom_line()] and [ggplot2::geom_path()]:
#' `geom_line_watercolor()` connects the points in order of `x`, and
#' `geom_path_watercolor()` connects them in the order of the data.
#'
#' @details
#' ggwatercolor computes the strokes when the device draws the plot. For
#' this reason, `variation_size`, `taper`, `rim_width`, `wobble`,
#' `wobble_size`, and `grain_size` are lengths on the page in millimetres.
#'
#' By default only the width of a stroke changes along the line.
#' `pigment_variation` also makes the paint thicker and thinner along the
#' line, as when a brush runs low on paint. `dry_brush` breaks the thin
#' passages into fine streaks. Use these two settings with care on a chart.
#' The changes are random, so a pale passage does not reflect the data.
#'
#' Each stroke takes about half a second to draw across a full panel, so a
#' plot with many lines is slow.
#'
#' @section Aesthetics:
#' Both geoms understand the following aesthetics:
#'
#' * `x` and `y`. The layer requires both.
#' * `group`, which separates the lines.
#' * `colour`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#' * `linewidth`, the typical width of the stroke in millimetres.
#'
#' @inheritParams ggplot2::geom_line
#' @inheritParams geom_sf_watercolor
#' @param width_variation How much the width of the stroke changes along the
#'   line, as a proportion of `linewidth` between 0 and 1. Use 0 for a
#'   constant width.
#' @param variation_size Approximate distance along the line over which the
#'   stroke changes, in millimetres.
#' @param taper Distance from each end over which the stroke narrows, in
#'   millimetres. Use 0 for no taper.
#' @param pigment_variation How much the opacity of the paint changes along
#'   the line, as a proportion of `alpha` between 0 and 1.
#' @param dry_brush Strength of the streaks where the paint is thin, between
#'   0 and 1. It has an effect only if `pigment_variation` is above 0.
#' @param rim Extra opacity where pigment collects at the edge of the
#'   stroke, where 0 is none.
#' @param wobble How far the edge of the stroke strays from a smooth
#'   outline, in millimetres.
#' @param seed A single integer that fixes the noise in the strokes. If
#'   `NULL`, the layer chooses a seed at random when you create the layer.
#'
#' @returns A ggplot2 layer.
#' @seealso [geom_smooth_watercolor()] for a smoothed line with a band.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics, aes(date, unemploy)) +
#'   geom_line_watercolor(seed = 1) +
#'   theme_paper()
#'
#' # Paint that thins out along the line, with dry-brush streaks
#' ggplot(economics, aes(date, unemploy)) +
#'   geom_line_watercolor(
#'     linewidth = 2,
#'     pigment_variation = 0.45,
#'     dry_brush = 0.8,
#'     seed = 1
#'   ) +
#'   theme_paper()
geom_line_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  width_variation = 0.35,
  variation_size = 18,
  taper = 4,
  pigment_variation = 0,
  dry_brush = 0,
  monochrome = FALSE,
  rim = 0.3,
  rim_width = 0.3,
  wobble = 0.15,
  wobble_size = 1.2,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  orientation = NA,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  brush <- brush_settings(
    width_variation = width_variation,
    variation_size = variation_size,
    taper = taper,
    pigment_variation = pigment_variation,
    dry_brush = dry_brush,
    monochrome = monochrome,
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
    geom = GeomLineWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(
      brush = brush,
      orientation = orientation,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_line_watercolor
#' @export
geom_path_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  width_variation = 0.35,
  variation_size = 18,
  taper = 4,
  pigment_variation = 0,
  dry_brush = 0,
  monochrome = FALSE,
  rim = 0.3,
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
  brush <- brush_settings(
    width_variation = width_variation,
    variation_size = variation_size,
    taper = taper,
    pigment_variation = pigment_variation,
    dry_brush = dry_brush,
    monochrome = monochrome,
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
    geom = GeomPathWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(brush = brush, na.rm = na.rm, ...)
  )
}

#' @rdname geom_line_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomPathWatercolor <- ggplot2::ggproto(
  "GeomPathWatercolor",
  ggplot2::Geom,
  required_aes = c("x", "y"),
  non_missing_aes = c("linewidth", "colour"),
  default_aes = ggplot2::aes(colour = "#4E9DB5", alpha = 0.7, linewidth = 1.2),
  draw_key = draw_key_line_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    brush = brush_settings(),
    na.rm = FALSE
  ) {
    vertices <- ggplot2::coord_munch(coord, data, panel_params)
    vertices <- vertices[stats::complete.cases(vertices[c("x", "y")]), ]

    lines <- split(seq_len(nrow(vertices)), vertices$group)
    lines <- lines[lengths(lines) >= 2]
    if (length(lines) == 0) {
      return(ggplot2::zeroGrob())
    }
    first <- vapply(lines, \(rows) rows[[1]], integer(1))

    brush_grob(
      paths = lapply(unname(lines), \(rows) {
        cbind(vertices$x[rows], vertices$y[rows])
      }),
      colour = vertices$colour[first],
      alpha = vertices$alpha[first],
      width = vertices$linewidth[first],
      settings = brush
    )
  }
)

#' @rdname geom_line_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomLineWatercolor <- ggplot2::ggproto(
  "GeomLineWatercolor",
  GeomPathWatercolor,
  extra_params = c("na.rm", "orientation"),

  setup_params = function(data, params) {
    params$flipped_aes <- ggplot2::has_flipped_aes(
      data,
      params,
      ambiguous = TRUE
    )
    params
  },

  # Connect the points in order along the main axis, as geom_line() does.
  setup_data = function(data, params) {
    data$flipped_aes <- params$flipped_aes
    data <- ggplot2::flip_data(data, params$flipped_aes)
    data <- data[order(data$PANEL, data$group, data$x), ]
    ggplot2::flip_data(data, params$flipped_aes)
  }
)
