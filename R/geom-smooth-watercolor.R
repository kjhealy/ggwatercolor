#' Watercolor smooths
#'
#' `geom_smooth_watercolor()` adds a smoothed line to a plot, as
#' [ggplot2::geom_smooth()] does. It paints the confidence band as a pale
#' wash and the fitted line as a brush stroke over the band.
#'
#' @details
#' ggwatercolor computes the paint when the device draws the plot. For this
#' reason, `pooling_size`, `rim_width`, `wobble`, `wobble_size`, and
#' `grain_size` are lengths on the page in millimetres.
#'
#' The paint settings apply to the band. The stroke uses settings at a
#' smaller scale that suit a narrow line, with the same grain as the band.
#'
#' @section Aesthetics:
#' `geom_smooth_watercolor()` understands the following aesthetics:
#'
#' * `x` and `y`. The layer requires both.
#' * `group`, which separates the lines.
#' * `colour`, the colour of the stroke.
#' * `fill`, the colour of the band. By default the band has the colour of
#'   the stroke.
#' * `alpha`, the typical opacity of the band.
#' * `linewidth`, the width of the stroke in millimetres.
#'
#' @inheritParams ggplot2::geom_smooth
#' @inheritParams geom_polygon_watercolor
#' @param stroke_alpha Typical opacity of the stroke.
#'
#' @returns A ggplot2 layer.
#' @seealso [geom_point_watercolor()] for the points.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point_watercolor(alpha = 0.3, seed = 1) +
#'   geom_smooth_watercolor(method = "loess", formula = y ~ x, seed = 1) +
#'   theme_paper()
#'
#' # A straight line for each group, without a band
#' ggplot(mpg, aes(displ, hwy, colour = drv)) +
#'   geom_smooth_watercolor(method = "lm", formula = y ~ x, se = FALSE, seed = 1) +
#'   theme_paper()
geom_smooth_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "smooth",
  position = "identity",
  ...,
  method = NULL,
  formula = NULL,
  se = TRUE,
  stroke_alpha = 0.7,
  blend = c("over", "multiply"),
  monochrome = FALSE,
  pooling = 0.25,
  pooling_size = 12,
  rim = 0.1,
  rim_width = 0.5,
  wobble = 0.25,
  wobble_size = 2.5,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  orientation = NA,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  check_number(stroke_alpha, min = 0, max = 1)
  paint <- paint_settings(
    by = "feature",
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

  params <- rlang::list2(
    paint = paint,
    stroke_alpha = stroke_alpha,
    se = se,
    orientation = orientation,
    na.rm = na.rm,
    ...
  )
  if (identical(stat, "smooth")) {
    params$method <- method
    params$formula <- formula
  }

  ggplot2::layer(
    geom = GeomSmoothWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = params
  )
}

#' @rdname geom_smooth_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomSmoothWatercolor <- ggplot2::ggproto(
  "GeomSmoothWatercolor",
  ggplot2::GeomSmooth,
  # The parent renames `size` to `linewidth`, which this geom does itself.
  rename_size = FALSE,
  default_aes = ggplot2::aes(
    colour = "#4E9DB5",
    fill = NA,
    alpha = 0.3,
    linewidth = 1.2
  ),
  draw_key = draw_key_smooth_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = paint_settings(),
    stroke_alpha = 0.7,
    se = FALSE,
    flipped_aes = FALSE,
    na.rm = FALSE
  ) {
    has_band <- se &&
      all(c("ymin", "ymax") %in% names(data)) ||
      se && all(c("xmin", "xmax") %in% names(data))
    band <- if (has_band) {
      band_data <- data
      band_data$fill <- ifelse(is.na(data$fill), data$colour, data$fill)
      polygon_paint_grob(
        ribbon_vertices(band_data, flipped_aes),
        panel_params,
        coord,
        paint
      )
    }

    grid::grobTree(
      band,
      stroke_paint_grob(data, panel_params, coord, paint, stroke_alpha)
    )
  }
)

#' Paint lines as brush strokes
#'
#' @param data A data frame with columns `x`, `y`, `group`, `colour`, and
#'   `linewidth`, in data coordinates. Each group is one line.
#' @param panel_params,coord The panel parameters and coord of the plot.
#' @param paint Settings from `paint_settings()`, for the fill that the
#'   strokes go with.
#' @param alpha Typical opacity of the strokes.
#'
#' @returns A paint grob, or a zero grob if there is nothing to paint.
#' @noRd
stroke_paint_grob <- function(data, panel_params, coord, paint, alpha) {
  vertices <- ggplot2::coord_munch(coord, data, panel_params)
  vertices <- vertices[stats::complete.cases(vertices[c("x", "y")]), ]

  lines <- split(seq_len(nrow(vertices)), vertices$group)
  lines <- lines[lengths(lines) >= 2]
  if (length(lines) == 0) {
    return(ggplot2::zeroGrob())
  }
  first <- vapply(lines, \(rows) rows[[1]], integer(1))

  paint_grob(
    geometry = NULL,
    fill = vertices$colour[first],
    alpha = rep(alpha, length(lines)),
    settings = stroke_settings(paint),
    page_shapes = page_strokes(
      paths = lapply(unname(lines), \(rows) {
        cbind(vertices$x[rows], vertices$y[rows])
      }),
      width = vertices$linewidth[first]
    )
  )
}
