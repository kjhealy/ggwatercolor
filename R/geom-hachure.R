#' Hachures for land relief
#'
#' `geom_hachure()` shows the shape of the land with hachures: fine ink lines
#' that run down each slope, as on engraved maps. The lines are heavier where
#' the ground is steeper, and level ground stays bare. The lines start on the
#' highest ground and stay an even distance apart.
#'
#' @details
#' ggwatercolor traces the lines when the device draws the plot. For this
#' reason, `separation`, `smoothing`, and `min_length` are lengths on the
#' page in millimetres. The lines keep the same spacing at any map scale.
#'
#' `elevation` must hold heights in metres. Cells with missing values get no
#' lines, so set the sea to `NA` to keep lines on the land, or give the land
#' as `clip`. ggwatercolor does
#' not download elevation data. The elevatr and geodata packages can get
#' elevation data for most places.
#'
#' The layer extends the plot to the extent of `elevation`. To show a
#' smaller area, set limits with [ggplot2::coord_sf()].
#'
#' @section Illumination:
#' By default the weight of a line depends only on the steepness of the
#' ground, as if the light came from directly above. Set `light` to a compass
#' bearing to light the land from that side. Lines are then thinner on slopes
#' that face the light and heavier on slopes that face away. Mapmakers
#' usually put the light in the north-west, `light = 315`. The bearing
#' assumes that north is at the top of the map.
#'
#' @section Map scale:
#' `min_slope` and `steep_slope` are slopes of the ground, and the layer
#' measures them at the resolution of the page. On a map of a large area,
#' one millimetre covers many kilometres, and slopes measured across that
#' distance are gentle. With the default settings, such a map gets few
#' lines.
#'
#' `exaggeration` corrects this. It multiplies the heights before the layer
#' measures the slopes, as on a relief model. With `exaggeration = "auto"`,
#' the layer chooses the value from the land in view, so that the steepest
#' ground reaches `steep_slope`. A map of a large area also needs more
#' `smoothing`, about 1 millimetre, to keep the lines long.
#'
#' @section Masks:
#' The layer draws lines on every cell of `elevation` that has a height. To
#' show the relief of some land only, give the other land as `mask`. The
#' cells under the mask get no lines. For example, a map of Alaska can mask
#' Canada and Russia. The mask does not change the limits of the plot.
#'
#' `clip` is the opposite of `mask`. Give the land that can get lines, and
#' the cells outside it get none. Use `clip` when the sea in `elevation` has
#' heights and not missing values. Such a sea gets lines along the coast,
#' most of all with `smoothing` and `exaggeration`, because the smoothing
#' spreads the heights of the coast into the sea. `mask` and `clip` can be
#' used together.
#'
#' The work grows with the size of the panel and shrinks as `separation`
#' grows. A full-page map can take a few seconds to draw.
#'
#' @param elevation A single-layer `SpatRaster` of heights in metres, from
#'   the terra package.
#' @param colour Colour of the lines.
#' @param alpha Opacity of the lines.
#' @param linewidth The widths of the lightest and heaviest lines, as a
#'   vector of two numbers.
#' @param separation Distance between neighbouring lines, in millimetres.
#' @param min_slope The gentlest slope that gets lines, in degrees.
#' @param steep_slope The slope at which lines reach their full weight, in
#'   degrees.
#' @param exaggeration A number that multiplies the heights before the
#'   slopes are measured, or `"auto"` to choose the number from the land in
#'   view. The default, 1, uses the true slopes. See the section on map
#'   scale.
#' @param light The compass bearing that the light comes from, in degrees
#'   clockwise from north: 0 is north, 90 is east, and 315 is north-west. If
#'   `NULL`, the default, the light comes from above and the direction of a
#'   slope has no effect. See the section on illumination.
#' @param light_strength How much the light changes the weight of the lines,
#'   between 0 (no change) and 1. Only used when `light` is set.
#' @param mask An `sf` or `sfc` object of polygons that must get no lines. If
#'   `NULL`, the default, every cell with a height can get lines. See the
#'   section on masks.
#' @param clip An `sf` or `sfc` object of polygons. Only the cells inside
#'   them can get lines. If `NULL`, the default, the layer does not clip the
#'   lines. See the section on masks.
#' @param smoothing How much to smooth the terrain before tracing, as a
#'   distance in millimetres. Use 0 for no smoothing.
#' @param min_length The shortest line to keep, in millimetres.
#' @param monochrome If `TRUE`, draw in the grey of the same lightness as
#'   `colour`.
#' @param seed A single integer that fixes where the lines start. If `NULL`,
#'   the layer chooses a seed at random when you create the layer.
#'
#' @returns A list holding a ggplot2 layer and a default [ggplot2::coord_sf()],
#'   to be added to a plot.
#' @seealso [hawaii_elevation()] and [alaska_elevation()] for example data.
#' @export
#' @examplesIf rlang::is_installed("sf")
#' library(ggplot2)
#'
#' maui <- hawaii[hawaii$island == "Maui", ]
#' elevation <- terra::crop(hawaii_elevation(), terra::vect(maui))
#'
#' ggplot() +
#'   geom_hachure(elevation, seed = 1) +
#'   geom_sf_wash(data = maui, seed = 1) +
#'   geom_sf(data = maui, fill = NA) +
#'   theme_paper_void()
#'
#' # Light the land from the north-west
#' ggplot() +
#'   geom_hachure(elevation, light = 315, seed = 1) +
#'   geom_sf_wash(data = maui, seed = 1) +
#'   geom_sf(data = maui, fill = NA) +
#'   theme_paper_void()
#'
#' # Show the relief of one island only. The other islands are the mask.
#' ggplot(hawaii) +
#'   geom_hachure(
#'     hawaii_elevation(),
#'     mask = hawaii[hawaii$island != "Hawaii", ],
#'     seed = 1
#'   ) +
#'   geom_sf(fill = NA) +
#'   theme_paper_void()
#'
#' # Keep the lines inside the land when the sea has heights
#' sea_level <- terra::subst(elevation, NA, 0)
#' ggplot() +
#'   geom_hachure(sea_level, clip = maui, smoothing = 1, seed = 1) +
#'   geom_sf(data = maui, fill = NA) +
#'   theme_paper_void()
geom_hachure <- function(
  elevation,
  colour = "#7A4A2A",
  alpha = 0.85,
  linewidth = c(0.12, 0.6),
  separation = 0.5,
  min_slope = 3,
  steep_slope = 35,
  exaggeration = 1,
  light = NULL,
  light_strength = 0.6,
  mask = NULL,
  clip = NULL,
  smoothing = 0.4,
  min_length = 1,
  monochrome = FALSE,
  seed = NULL
) {
  if (!inherits(elevation, "SpatRaster")) {
    cli::cli_abort(c(
      "{.arg elevation} must be a {.cls SpatRaster}, not
      {.obj_type_friendly {elevation}}.",
      i = "Use {.fn terra::rast} to read or convert elevation data."
    ))
  }
  if (is.na(sf::st_crs(terra::crs(elevation)))) {
    cli::cli_abort(
      "{.arg elevation} must have a coordinate reference system."
    )
  }
  if (!rlang::is_string(colour)) {
    cli::cli_abort(
      "{.arg colour} must be a single colour, not {.obj_type_friendly {colour}}."
    )
  }
  check_number(alpha, min = 0, max = 1)
  if (!rlang::is_bare_numeric(linewidth, n = 2) || anyNA(linewidth)) {
    cli::cli_abort(
      "{.arg linewidth} must be a vector of two numbers, not
      {.obj_type_friendly {linewidth}}."
    )
  }
  check_number(separation, min = 0, exclusive = TRUE)
  check_number(min_slope, min = 0, max = 90)
  check_number(steep_slope, min = 0, max = 90, exclusive = TRUE)
  if (!identical(exaggeration, "auto")) {
    if (!rlang::is_bare_numeric(exaggeration, n = 1) || is.na(exaggeration)) {
      cli::cli_abort(
        "{.arg exaggeration} must be a single number or {.val auto}, not
        {.obj_type_friendly {exaggeration}}."
      )
    }
    check_number(exaggeration, min = 0, exclusive = TRUE)
  }
  if (!is.null(light)) {
    check_number(light)
  }
  check_number(light_strength, min = 0, max = 1)
  mask <- check_mask(mask)
  clip <- check_mask(clip)
  check_number(smoothing, min = 0)
  check_number(min_length, min = 0)
  check_bool(monochrome)
  if (is.null(seed)) {
    seed <- sample.int(.Machine$integer.max, 1)
  }
  check_number(seed)

  relief <- list(
    elevation = terra::wrap(elevation[[1]]),
    colour = colour,
    alpha = alpha,
    linewidth = sort(linewidth),
    separation = separation,
    min_slope = min_slope,
    steep_slope = steep_slope,
    exaggeration = exaggeration,
    light = light,
    light_strength = light_strength,
    mask = mask,
    clip = clip,
    smoothing = smoothing,
    min_length = min_length,
    monochrome = monochrome,
    seed = seed
  )

  c(
    ggplot2::layer_sf(
      geom = GeomHachure,
      data = raster_outline(elevation),
      mapping = aes(),
      stat = "sf",
      position = "identity",
      show.legend = FALSE,
      inherit.aes = FALSE,
      params = list(relief = relief)
    ),
    ggplot2::coord_sf(default = TRUE)
  )
}

#' @rdname geom_hachure
#' @format NULL
#' @usage NULL
#' @export
GeomHachure <- ggplot2::ggproto(
  "GeomHachure",
  ggplot2::Geom,
  required_aes = "geometry",
  draw_key = ggplot2::draw_key_blank,

  draw_panel = function(data, panel_params, coord, relief = NULL) {
    if (!inherits(coord, "CoordSf")) {
      cli::cli_abort(
        "{.fn geom_hachure} can only be used with {.fn coord_sf}."
      )
    }
    if (is.null(relief)) {
      return(ggplot2::zeroGrob())
    }

    settings <- relief
    settings$elevation <- NULL
    settings$mask <- NULL
    settings$clip <- NULL
    hachure_grob(
      elevation = relief$elevation,
      crs = panel_params$crs,
      x_range = panel_params$x_range,
      y_range = panel_params$y_range,
      settings = settings,
      mask = panel_mask(relief$mask, coord, panel_params),
      clip = panel_mask(relief$clip, coord, panel_params)
    )
  }
)

# The extent of a raster as a one-row sf, so that the plot covers it.
raster_outline <- function(elevation) {
  bounds <- as.vector(terra::ext(elevation))
  outline <- sf::st_bbox(
    c(
      xmin = bounds[["xmin"]],
      ymin = bounds[["ymin"]],
      xmax = bounds[["xmax"]],
      ymax = bounds[["ymax"]]
    ),
    crs = sf::st_crs(terra::crs(elevation))
  )
  sf::st_sf(geometry = sf::st_as_sfc(outline))
}
