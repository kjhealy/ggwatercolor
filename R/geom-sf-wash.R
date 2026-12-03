#' Watercolor wash around simple features
#'
#' `geom_sf_wash()` paints a soft band of colour along the edges of simple
#' features, in the manner of the coastal tints on archival maps. The wash is
#' strongest at the edge of each shape and fades to nothing, with an uneven
#' reach and a slight pigment grain. It draws only the wash, so it is usually
#' paired with [ggplot2::geom_sf()] for the shapes themselves.
#'
#' @details
#' ggwatercolor computes the wash when the device draws the plot. For this
#' reason, `width`, `reach_size`, and `grain_size` are lengths on the page in
#' millimetres. The wash keeps the same appearance in any map projection, for
#' any area shown, and in a panel of any size.
#'
#' The layer treats shapes that share a `fill` and `alpha` as one shape, so
#' the borders between them receive no wash. With `direction = "out"`, the
#' wash never covers any shape in the layer.
#'
#' The result is a raster image. Raise `dpi` for print-quality output, or lower
#' it to draw faster. For a very large panel, ggwatercolor lowers the
#' resolution and gives a warning. The `ggwatercolor.max_cells` option sets
#' the limit, which is 25 million cells by default.
#'
#' @section Coasts and land borders:
#' The layer cannot tell a coast from a land border, so it paints along
#' every edge of a shape. There are two ways to keep the wash on the coast.
#'
#' * To tint every coast, give the layer all the land in view, with one
#'   `fill`. The borders between the pieces of land then receive no wash.
#' * To tint the coast of some shapes only, give the other land as `mask`.
#'   The wash is not painted on the mask. With `direction = "in"` or
#'   `"both"`, the inside of a shape also gets no wash along an edge that it
#'   shares with the mask.
#'
#' Borders from different sources seldom match exactly, and wash can show
#' in the narrow gaps between a shape and the mask. For this reason the mask
#' grows by `mask_tolerance` on every side before it is used. Use
#' `mask_tolerance = 0` when the borders match exactly. The mask does not
#' change the limits of the plot.
#'
#' @section Aesthetics:
#' `geom_sf_wash()` understands the following aesthetics:
#'
#' * `geometry`. The layer requires this aesthetic and finds it
#'   automatically in `sf` data.
#' * `fill`, the colour of the wash.
#' * `alpha`, the opacity of the wash at the edge of the shape.
#'
#' @inheritParams ggplot2::geom_sf
#' @param width Nominal reach of the wash, in millimetres.
#' @param direction Where to paint the wash: `"out"` for outside the shapes,
#'   `"in"` for inside them, or `"both"`.
#' @param mask An `sf` or `sfc` object of polygons that must get no wash,
#'   such as the land next to the shapes. If `NULL`, the default, the wash
#'   is painted along every edge. See the section on coasts and land borders.
#' @param mask_tolerance Distance to grow the mask on every side, in
#'   millimetres. This closes narrow gaps between the mask and the shapes.
#' @param monochrome If `TRUE`, paint in greys instead of colours. Each colour
#'   becomes the grey of the same lightness, so mapped fills keep their
#'   order from light to dark.
#' @param fade Exponent of the fade. Values above 1 concentrate pigment near
#'   the edge of the shape.
#' @param roughness Variation in how far the wash reaches, between 0 (an even
#'   band) and 1.
#' @param reach_size Approximate size of the variations in reach, in
#'   millimetres.
#' @param granulation Strength of the pigment grain, where 0 is none.
#' @param grain_size Approximate size of the grain, in millimetres.
#' @param dpi Resolution of the wash, in cells per inch.
#' @param seed A single integer that fixes the noise in the wash. If `NULL`,
#'   the layer chooses a seed at random when you create the layer.
#'
#' @returns A list holding a ggplot2 layer and a default [ggplot2::coord_sf()],
#'   to be added to a plot.
#' @export
#' @examplesIf rlang::is_installed("sf")
#' library(ggplot2)
#'
#' nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
#' coast <- sf::st_union(nc)
#'
#' ggplot() +
#'   geom_sf_wash(data = coast, seed = 1) +
#'   geom_sf(data = coast, fill = "#F8F5EA") +
#'   theme_void()
#'
#' # Paint in greys
#' ggplot() +
#'   geom_sf_wash(data = coast, monochrome = TRUE, seed = 1) +
#'   geom_sf(data = coast, fill = NA) +
#'   theme_void()
#'
#' # Keep the wash on the coast of some counties. The other counties are
#' # the mask.
#' sounds <- nc$NAME %in% c("Dare", "Hyde", "Carteret", "Pamlico", "Beaufort")
#'
#' ggplot() +
#'   geom_sf_wash(data = nc[sounds, ], mask = nc[!sounds, ], seed = 1) +
#'   geom_sf(data = nc, fill = NA, colour = "grey70") +
#'   geom_sf(data = nc[sounds, ], fill = NA) +
#'   theme_void()
#'
#' # Tint the inside of each shape instead
#' ggplot(nc[1:12, ]) +
#'   geom_sf_wash(aes(fill = NAME), direction = "in", width = 2, seed = 1) +
#'   geom_sf(fill = NA) +
#'   theme_void() +
#'   theme(legend.position = "none")
geom_sf_wash <- function(
  mapping = aes(),
  data = NULL,
  stat = "sf",
  position = "identity",
  ...,
  width = 4,
  direction = c("out", "in", "both"),
  mask = NULL,
  mask_tolerance = 0.5,
  monochrome = FALSE,
  fade = 1.6,
  roughness = 0.6,
  reach_size = 1.75 * width,
  granulation = 0.5,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
) {
  direction <- rlang::arg_match(direction)
  mask <- check_mask(mask)
  check_number(mask_tolerance, min = 0)
  check_bool(monochrome)
  check_number(width, min = 0, exclusive = TRUE)
  check_number(fade, min = 0, exclusive = TRUE)
  check_number(roughness, min = 0, max = 1)
  check_number(reach_size, min = 0, exclusive = TRUE)
  check_number(granulation, min = 0)
  check_number(grain_size, min = 0, exclusive = TRUE)
  check_number(dpi, min = 0, exclusive = TRUE)
  if (is.null(seed)) {
    seed <- sample.int(.Machine$integer.max, 1)
  }
  check_number(seed)

  c(
    ggplot2::layer_sf(
      geom = GeomSfWash,
      data = data,
      mapping = mapping,
      stat = stat,
      position = position,
      show.legend = show.legend,
      inherit.aes = inherit.aes,
      params = rlang::list2(
        width = width,
        direction = direction,
        mask = mask,
        mask_tolerance = mask_tolerance,
        monochrome = monochrome,
        fade = fade,
        roughness = roughness,
        reach_size = reach_size,
        granulation = granulation,
        grain_size = grain_size,
        dpi = dpi,
        seed = seed,
        na.rm = na.rm,
        ...
      )
    ),
    ggplot2::coord_sf(default = TRUE)
  )
}

#' @rdname geom_sf_wash
#' @format NULL
#' @usage NULL
#' @export
GeomSfWash <- ggplot2::ggproto(
  "GeomSfWash",
  ggplot2::Geom,
  required_aes = "geometry",
  default_aes = ggplot2::aes(fill = "#4E9DB5", alpha = 0.75),
  draw_key = draw_key_wash,

  draw_panel = function(
    self,
    data,
    panel_params,
    coord,
    width = 4,
    direction = "out",
    mask = NULL,
    mask_tolerance = 0.5,
    monochrome = FALSE,
    fade = 1.6,
    roughness = 0.6,
    reach_size = 1.75 * width,
    granulation = 0.5,
    grain_size = 0.25,
    dpi = 300,
    seed = NULL,
    na.rm = TRUE
  ) {
    if (!inherits(coord, "CoordSf")) {
      cli::cli_abort(
        "{.fn geom_sf_wash} can only be used with {.fn coord_sf}."
      )
    }
    data <- coord$transform(data, panel_params)
    data <- data[!sf::st_is_empty(data$geometry), , drop = FALSE]
    if (nrow(data) == 0) {
      return(ggplot2::zeroGrob())
    }

    wash_grob(
      geometry = data$geometry,
      fill = data$fill,
      alpha = data$alpha,
      mask = panel_mask(mask, coord, panel_params),
      settings = list(
        width = width,
        direction = direction,
        mask_tolerance = mask_tolerance,
        monochrome = monochrome,
        fade = fade,
        roughness = roughness,
        reach_size = reach_size,
        granulation = granulation,
        grain_size = grain_size,
        dpi = dpi,
        seed = seed
      )
    )
  }
)
