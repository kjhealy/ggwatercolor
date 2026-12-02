#' A grob that paints brush strokes when it is drawn
#'
#' The strokes are computed in `makeContent()`, once the size of the viewport
#' is known, so that their dimensions are lengths on the page.
#'
#' @param paths A list of two-column matrices of positions along each line,
#'   in the npc coordinates of the viewport.
#' @param colour,alpha,width Colour, typical opacity, and width in
#'   millimetres of each stroke.
#' @param settings A list of brush settings, with lengths in millimetres,
#'   from `brush_settings()`.
#'
#' @returns A gTree of class `brush_grob`.
#' @noRd
brush_grob <- function(paths, colour, alpha, width, settings) {
  grid::gTree(
    paths = paths,
    colour = colour,
    alpha = alpha,
    width = width,
    settings = settings,
    cl = "brush_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.brush_grob <- function(x) {
  settings <- x$settings
  panel_mm <- c(
    grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  )
  cell <- 25.4 / capped_dpi(panel_mm, settings$dpi)

  strokes <- lapply(seq_along(x$paths), \(i) {
    path <- x$paths[[i]]
    stroke <- brush_alpha(
      cbind(path[, 1] * panel_mm[[1]], path[, 2] * panel_mm[[2]]) / cell,
      width = x$width[[i]] / cell,
      alpha = x$alpha[[i]],
      width_variation = settings$width_variation,
      variation_size = settings$variation_size / cell,
      taper = settings$taper / cell,
      pigment_variation = settings$pigment_variation,
      dry_brush = settings$dry_brush,
      streak_length = 12 / cell,
      streak_width = 0.16 / cell,
      rim = settings$rim,
      rim_width = settings$rim_width / cell,
      wobble = settings$wobble / cell,
      wobble_size = settings$wobble_size / cell,
      granulation = settings$granulation,
      grain_size = settings$grain_size / cell,
      seed = unit_seed(settings$seed, i)
    )
    if (is.null(stroke)) {
      return(NULL)
    }
    grid::rasterGrob(
      wash_raster(
        stroke$alpha,
        layer_colour(x$colour[[i]], settings$monochrome)
      ),
      x = grid::unit(stroke$xmin * cell, "mm"),
      y = grid::unit(stroke$ymin * cell, "mm"),
      width = grid::unit(ncol(stroke$alpha) * cell, "mm"),
      height = grid::unit(nrow(stroke$alpha) * cell, "mm"),
      just = c("left", "bottom"),
      interpolate = TRUE
    )
  })

  strokes <- strokes[!vapply(strokes, is.null, logical(1))]
  grid::setChildren(x, do.call(grid::gList, strokes))
}

#' Collect and check the settings of a brush stroke
#'
#' Lengths are in millimetres.
#'
#' @inheritParams geom_line_watercolor
#' @param call The environment to report errors from.
#'
#' @returns A named list of settings, with `seed` filled in.
#' @noRd
brush_settings <- function(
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
  call = rlang::caller_env()
) {
  check_number(width_variation, min = 0, max = 1, call = call)
  check_number(variation_size, min = 0, exclusive = TRUE, call = call)
  check_number(taper, min = 0, call = call)
  check_number(pigment_variation, min = 0, max = 1, call = call)
  check_number(dry_brush, min = 0, max = 1, call = call)
  check_bool(monochrome, call = call)
  check_number(rim, min = 0, call = call)
  check_number(rim_width, min = 0, exclusive = TRUE, call = call)
  check_number(wobble, min = 0, call = call)
  check_number(wobble_size, min = 0, exclusive = TRUE, call = call)
  check_number(granulation, min = 0, call = call)
  check_number(grain_size, min = 0, exclusive = TRUE, call = call)
  check_number(dpi, min = 0, exclusive = TRUE, call = call)
  if (is.null(seed)) {
    seed <- sample.int(.Machine$integer.max, 1)
  }
  check_number(seed, call = call)

  list(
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
}
