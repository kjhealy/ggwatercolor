#' Watercolor fills for simple features
#'
#' `geom_sf_watercolor()` fills simple features as if with a brush. The paint
#' strays slightly from the edge of each shape, pools unevenly across it,
#' collects in a darker rim along the edge, and shows a slight pigment grain.
#' It draws only the paint, so it is usually paired with [ggplot2::geom_sf()]
#' with `fill = NA` for the outlines.
#'
#' @details
#' ggwatercolor computes the paint when the device draws the plot. For this
#' reason, `pooling_size`, `rim_width`, `wobble`, `wobble_size`, and
#' `grain_size` are lengths on the page in millimetres. The paint keeps the
#' same appearance in any map projection, for any area shown, and in a panel
#' of any size.
#'
#' With `by = "feature"`, the layer paints every feature separately. Each
#' feature has its own rim and pooling. Neighbouring features may overlap
#' slightly or leave slivers of paper between them. With `by = "fill"`, the
#' layer paints features that share a `fill` and `alpha` as one area, with no
#' rim along the borders between them.
#'
#' The result is a raster image. Raise `dpi` for print-quality output, or lower
#' it to draw faster. For a very large panel, ggwatercolor lowers the
#' resolution and gives a warning. The `ggwatercolor.max_cells` option sets
#' the limit, which is 25 million cells by default.
#'
#' @section Blending:
#' `blend = "multiply"` applies to painted areas within one layer. It needs a
#' graphics device that supports compositing, such as those in ragg or the
#' Cairo devices. On other devices the layer falls back to `"over"` with a
#' warning. To blend a watercolor layer with the layers beneath it, use the
#' ggblend package.
#'
#' @section Aesthetics:
#' `geom_sf_watercolor()` understands the following aesthetics:
#'
#' * `geometry`. The layer requires this aesthetic and finds it
#'   automatically in `sf` data.
#' * `fill`, the colour of the paint.
#' * `alpha`, the typical opacity of the paint.
#'
#' @inheritParams geom_sf_wash
#' @param by What to paint in one go: `"feature"` for each feature on its
#'   own, or `"fill"` for features that share a `fill` and `alpha` together.
#' @param blend How to combine paint where painted areas in the layer
#'   overlap: `"over"` lets later paint cover earlier paint, and `"multiply"`
#'   darkens the overlap as layered pigment would. See the section on
#'   blending.
#' @param monochrome If `TRUE`, paint in greys instead of colours. Each colour
#'   becomes the grey of the same lightness, so mapped fills keep their
#'   order from light to dark.
#' @param pooling Variation in the opacity of the paint across a shape, where
#'   0 is a flat fill.
#' @param pooling_size Approximate size of the variations in opacity, in
#'   millimetres.
#' @param rim Extra opacity where pigment collects at the edge of the paint,
#'   where 0 is none.
#' @param rim_width Distance over which the rim fades into the fill, in
#'   millimetres.
#' @param wobble How far the edge of the paint strays from the edge of the
#'   shape, in millimetres. Use 0 to follow the shape exactly.
#' @param wobble_size Approximate size of the strays in the edge, in
#'   millimetres.
#' @param dpi Resolution of the paint, in cells per inch.
#' @param seed A single integer that fixes the noise in the paint. If `NULL`,
#'   the layer chooses a seed at random when you create the layer.
#'
#' @returns A list holding a ggplot2 layer and a default [ggplot2::coord_sf()],
#'   to be added to a plot.
#' @seealso [geom_sf_wash()] for a wash along the edges of shapes, and
#'   [geom_polygon_watercolor()], [geom_col_watercolor()], and
#'   [geom_area_watercolor()] for other kinds of plot.
#' @export
#' @examplesIf rlang::is_installed("sf")
#' library(ggplot2)
#'
#' nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
#' nc <- nc[1:20, ]
#'
#' ggplot(nc) +
#'   geom_sf_watercolor(aes(fill = AREA > 0.12), seed = 1) +
#'   geom_sf(fill = NA) +
#'   theme_paper_void()
#'
#' # Paint features that share a fill as one area
#' ggplot(nc) +
#'   geom_sf_watercolor(aes(fill = AREA > 0.12), by = "fill", seed = 1) +
#'   geom_sf(fill = NA) +
#'   theme_paper_void()
geom_sf_watercolor <- function(
  mapping = aes(),
  data = NULL,
  stat = "sf",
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

  c(
    ggplot2::layer_sf(
      geom = GeomSfWatercolor,
      data = data,
      mapping = mapping,
      stat = stat,
      position = position,
      show.legend = show.legend,
      inherit.aes = inherit.aes,
      params = rlang::list2(paint = paint, na.rm = na.rm, ...)
    ),
    ggplot2::coord_sf(default = TRUE)
  )
}

#' @rdname geom_sf_watercolor
#' @format NULL
#' @usage NULL
#' @export
GeomSfWatercolor <- ggplot2::ggproto(
  "GeomSfWatercolor",
  ggplot2::Geom,
  required_aes = "geometry",
  default_aes = ggplot2::aes(fill = "#B9794F", alpha = 0.5),
  draw_key = draw_key_watercolor,

  draw_panel = function(
    data,
    panel_params,
    coord,
    paint = paint_settings(),
    na.rm = TRUE
  ) {
    if (!inherits(coord, "CoordSf")) {
      cli::cli_abort(
        "{.fn geom_sf_watercolor} can only be used with {.fn coord_sf}."
      )
    }
    data <- coord$transform(data, panel_params)
    data <- data[!sf::st_is_empty(data$geometry), , drop = FALSE]
    if (nrow(data) == 0) {
      return(ggplot2::zeroGrob())
    }

    paint_grob(
      geometry = data$geometry,
      fill = data$fill,
      alpha = data$alpha,
      settings = paint
    )
  }
)
