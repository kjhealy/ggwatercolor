#' Watercolor columns
#'
#' `geom_col_watercolor()` draws columns filled as if with a brush. It is the
#' watercolor counterpart of [ggplot2::geom_col()], so the heights of the
#' columns are values in the data. Use `stat = "count"` to count cases
#' instead, as [ggplot2::geom_bar()] does.
#'
#' @inherit geom_sf_watercolor details
#'
#' @section Aesthetics:
#' `geom_col_watercolor()` understands the following aesthetics:
#'
#' * `x` and `y`. The layer requires both.
#' * `width`, the width of the columns.
#' * `fill`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#'
#' @inheritParams ggplot2::geom_col
#' @inheritParams geom_polygon_watercolor
#' @param by What to paint in one go: `"feature"` for each column on its
#'   own, or `"fill"` for columns that share a `fill` and `alpha` together.
#'
#' @returns A ggplot2 layer.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(class)) +
#'   geom_col_watercolor(stat = "count", seed = 1) +
#'   theme_paper()
#'
#' ggplot(mpg, aes(y = class, fill = drv)) +
#'   geom_col_watercolor(stat = "count", seed = 1) +
#'   theme_paper()
geom_col_watercolor <- function(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "stack",
  ...,
  just = 0.5,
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
    geom = GeomColWatercolor,
    data = data,
    mapping = mapping,
    stat = stat,
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = rlang::list2(
      paint = paint,
      just = just,
      orientation = orientation,
      na.rm = na.rm,
      ...
    )
  )
}

#' @rdname geom_col_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomColWatercolor <- ggplot2::ggproto(
  "GeomColWatercolor",
  ggplot2::GeomCol,
  # The parent renames `size` to `linewidth`, which these geoms do not use.
  rename_size = FALSE,
  default_aes = ggplot2::aes(fill = "#B9794F", alpha = 0.5, width = 0.9),
  draw_key = draw_key_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = paint_settings(),
    na.rm = FALSE
  ) {
    polygon_paint_grob(rect_vertices(data), panel_params, coord, paint)
  }
)

#' Turn rectangles into rows of vertices
#'
#' @param data A data frame with columns `xmin`, `xmax`, `ymin`, `ymax`,
#'   `fill`, and `alpha`, with one rectangle per row.
#'
#' @returns A data frame with four rows per rectangle and columns `x`, `y`,
#'   `group`, `fill`, and `alpha`. Each rectangle is its own group.
#' @noRd
rect_vertices <- function(data) {
  rows <- rep(seq_len(nrow(data)), each = 4)
  data.frame(
    x = as.vector(rbind(data$xmin, data$xmax, data$xmax, data$xmin)),
    y = as.vector(rbind(data$ymin, data$ymin, data$ymax, data$ymax)),
    group = rows,
    fill = data$fill[rows],
    alpha = data$alpha[rows]
  )
}
