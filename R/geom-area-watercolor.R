#' Watercolor areas and densities
#'
#' `geom_area_watercolor()` draws areas filled as if with a brush, as the
#' watercolor counterpart of [ggplot2::geom_area()].
#' `geom_density_watercolor()` does the same for kernel density estimates,
#' as the counterpart of [ggplot2::geom_density()].
#'
#' @inherit geom_sf_watercolor details
#'
#' @details
#' Overlapping densities are a good use of `blend = "multiply"`, which
#' darkens the paint where areas overlap instead of covering one with
#' another. A lower `alpha` keeps the overlaps legible.
#'
#' @section Aesthetics:
#' Both geoms understand the following aesthetics:
#'
#' * `x` and `y`. `geom_area_watercolor()` requires both.
#'   `geom_density_watercolor()` requires one, and computes the other.
#' * `group`, which separates the areas.
#' * `fill`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#'
#' @inheritParams ggplot2::geom_area
#' @inheritParams geom_polygon_watercolor
#' @param ... Other arguments passed on to [ggplot2::layer()]'s `params`
#'   argument. For `geom_density_watercolor()` these include the arguments of
#'   [ggplot2::stat_density()], such as `bw` and `adjust`.
#' @param by What to paint in one go: `"feature"` for each area on its own,
#'   or `"fill"` for areas that share a `fill` and `alpha` together.
#'
#' @returns A ggplot2 layer.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(economics, aes(date, unemploy)) +
#'   geom_area_watercolor(seed = 1) +
#'   theme_paper()
#'
#' ggplot(mpg, aes(hwy, fill = drv)) +
#'   geom_density_watercolor(blend = "multiply", alpha = 0.35, seed = 1) +
#'   theme_paper()
geom_area_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "align",
  position = "stack",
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
  orientation = NA,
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
    geom = GeomAreaWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(
      paint = paint,
      orientation = orientation,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_area_watercolor
#' @export
geom_density_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "density",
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
  orientation = NA,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  geom_area_watercolor(
    mapping = mapping,
    data = data,
    stat = stat,
    position = position,
    ...,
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
    seed = seed,
    orientation = orientation,
    na.rm = na.rm,
    show.legend = show.legend,
    inherit.aes = inherit.aes
  )
}

#' @rdname geom_area_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomAreaWatercolor <- ggplot2::ggproto(
  "GeomAreaWatercolor",
  ggplot2::GeomArea,
  # The parent renames `size` to `linewidth`, which these geoms do not use.
  rename_size = FALSE,
  default_aes = ggplot2::aes(fill = "#B9794F", alpha = 0.5),
  draw_key = draw_key_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = paint_settings(),
    flipped_aes = FALSE,
    na.rm = FALSE
  ) {
    vertices <- ribbon_vertices(data, flipped_aes)
    polygon_paint_grob(vertices, panel_params, coord, paint)
  }
)

#' Turn ribbons into rows of vertices
#'
#' @param data A data frame with columns `x`, `ymin`, `ymax`, `group`,
#'   `fill`, and `alpha`, or their flipped equivalents.
#' @param flipped_aes Whether the ribbons run along the y axis.
#'
#' @returns A data frame with columns `x`, `y`, `group`, `fill`, and `alpha`.
#'   Each group is the outline of one ribbon. Rows with missing positions are
#'   dropped.
#' @noRd
ribbon_vertices <- function(data, flipped_aes = FALSE) {
  data <- ggplot2::flip_data(data, flipped_aes)
  data <- data[stats::complete.cases(data[c("x", "ymin", "ymax")]), ]
  data <- data[order(data$group, data$x), ]

  outlines <- lapply(split(data, data$group), \(ribbon) {
    n <- nrow(ribbon)
    data.frame(
      x = c(ribbon$x, rev(ribbon$x)),
      y = c(ribbon$ymax, rev(ribbon$ymin)),
      group = ribbon$group[[1]],
      fill = ribbon$fill[[1]],
      alpha = ribbon$alpha[[1]],
      flipped_aes = rep(flipped_aes, 2 * n)
    )
  })
  vertices <- do.call(rbind, unname(outlines))
  if (is.null(vertices)) {
    return(data.frame(
      x = numeric(),
      y = numeric(),
      group = integer(),
      fill = character(),
      alpha = numeric()
    ))
  }

  vertices <- ggplot2::flip_data(vertices, flipped_aes)
  vertices$flipped_aes <- NULL
  vertices
}
