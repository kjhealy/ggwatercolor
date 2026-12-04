#' A grob that draws hachures when it is drawn
#'
#' The lines are traced in `makeContent()`, once the size of the viewport is
#' known, so that their spacing is a length on the page.
#'
#' @param elevation A packed `SpatRaster` of heights in metres.
#' @param crs The coordinate reference system of the panel.
#' @param x_range,y_range The limits of the panel, in the units of `crs`.
#' @param settings A list of hachure settings, with lengths in millimetres.
#'   See `geom_hachure()`.
#' @param mask An `sfc` of areas that get no lines, in the npc coordinates of
#'   the viewport, or `NULL`.
#' @param clip An `sfc` of the only areas that get lines, in the npc
#'   coordinates of the viewport, or `NULL`.
#'
#' @returns A gTree of class `hachure_grob`.
#' @noRd
hachure_grob <- function(
  elevation,
  crs,
  x_range,
  y_range,
  settings,
  mask = NULL,
  clip = NULL
) {
  grid::gTree(
    elevation = elevation,
    mask = mask,
    clip = clip,
    crs = crs,
    x_range = x_range,
    y_range = y_range,
    settings = settings,
    cl = "hachure_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.hachure_grob <- function(x) {
  settings <- x$settings
  panel_mm <- c(
    grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  )
  # Two cells for each gap between lines.
  cell <- settings$separation / 2

  heights <- panel_heights(
    terra::unwrap(x$elevation),
    crs = x$crs,
    x_range = x$x_range,
    y_range = x$y_range,
    dims = pmax(2, ceiling(rev(panel_mm) / cell))
  ) |>
    mask_heights(x$mask) |>
    clip_heights(x$clip) |>
    smooth_matrix(settings$smoothing / cell)

  cell_size <- cell * map_scale(x$crs, x$x_range, x$y_range, panel_mm[[1]])
  exaggeration <- settings$exaggeration %||% 1
  if (identical(exaggeration, "auto")) {
    exaggeration <- auto_exaggeration(
      heights,
      cell_size,
      settings$steep_slope
    )
  }

  lines <- hachure_lines(
    heights * exaggeration,
    cell_size = cell_size,
    separation = 2,
    min_slope = settings$min_slope,
    min_length = settings$min_length / cell,
    seed = settings$seed
  )
  if (nrow(lines) == 0) {
    return(grid::setChildren(x, grid::gList()))
  }

  # Positions are in cells of a grid that covers the panel exactly.
  to_npc <- 1 / rev(dim(heights))
  weight <- settings$linewidth[[1]] +
    diff(settings$linewidth) * pmin(lines$slope / settings$steep_slope, 1)
  if (!is.null(settings$light)) {
    # Lines on lit slopes stay visible at half the lightest width.
    weight <- pmax(
      weight * light_weight(lines, settings$light, settings$light_strength),
      settings$linewidth[[1]] / 2
    )
  }

  strokes <- grid::segmentsGrob(
    x0 = lines$x * to_npc[[1]],
    y0 = lines$y * to_npc[[2]],
    x1 = lines$xend * to_npc[[1]],
    y1 = lines$yend * to_npc[[2]],
    default.units = "npc",
    gp = grid::gpar(
      col = ggplot2::alpha(
        layer_colour(settings$colour, settings$monochrome),
        settings$alpha
      ),
      lwd = weight * ggplot2::.pt,
      lineend = "round"
    )
  )
  grid::setChildren(x, grid::gList(strokes))
}

#' Remove the heights under a mask
#'
#' @param heights A numeric matrix of heights that covers the panel. The
#'   first row is the top.
#' @param mask An `sfc` in the npc coordinates of the panel, or `NULL`.
#'
#' @returns `heights`, with missing values in the cells that the mask covers.
#' @noRd
mask_heights <- function(heights, mask) {
  if (is.null(mask) || length(mask) == 0) {
    return(heights)
  }
  heights[covered_cells(heights, mask)] <- NA
  heights
}

#' Remove the heights outside a clipping area
#'
#' @param heights A numeric matrix of heights that covers the panel. The
#'   first row is the top.
#' @param clip An `sfc` in the npc coordinates of the panel, or `NULL`.
#'
#' @returns `heights`, with missing values in the cells that `clip` does not
#'   cover.
#' @noRd
clip_heights <- function(heights, clip) {
  if (is.null(clip)) {
    return(heights)
  }
  if (length(clip) == 0) {
    heights[] <- NA
    return(heights)
  }
  heights[!covered_cells(heights, clip)] <- NA
  heights
}

# The cells of `heights` that `shapes`, in npc coordinates, cover.
covered_cells <- function(heights, shapes) {
  frame <- list(
    dims = dim(heights),
    xmin = 0,
    xmax = ncol(heights),
    ymin = 0,
    ymax = nrow(heights)
  )
  rasterise_shapes(shapes * diag(rev(dim(heights))), frame)
}

#' Resample an elevation raster onto a grid that covers the panel
#'
#' @param elevation A `SpatRaster`.
#' @param crs,x_range,y_range The coordinate reference system and limits of
#'   the panel.
#' @param dims Dimensions of the grid, as `c(rows, columns)`.
#'
#' @returns A numeric matrix of heights. The first row is the top of the
#'   panel.
#' @noRd
panel_heights <- function(elevation, crs, x_range, y_range, dims) {
  target <- terra::rast(
    nrows = dims[[1]],
    ncols = dims[[2]],
    xmin = min(x_range),
    xmax = max(x_range),
    ymin = min(y_range),
    ymax = max(y_range),
    crs = sf::st_crs(crs)$wkt
  )
  terra::project(elevation[[1]], target, method = "bilinear") |>
    terra::as.matrix(wide = TRUE) |>
    unname()
}

#' Ground distance covered by one millimetre of the panel
#'
#' Measured across the middle of the panel.
#'
#' @param crs,x_range,y_range The coordinate reference system and limits of
#'   the panel.
#' @param width_mm Width of the panel, in millimetres.
#'
#' @returns A number of metres.
#' @noRd
map_scale <- function(crs, x_range, y_range, width_mm) {
  y <- mean(y_range)
  span <- diff(range(x_range)) / 100
  ends <- sf::st_sfc(
    sf::st_point(c(mean(x_range) - span / 2, y)),
    sf::st_point(c(mean(x_range) + span / 2, y)),
    crs = sf::st_crs(crs)
  )
  if (is.na(sf::st_crs(ends))) {
    return(span / (width_mm / 100))
  }
  ground <- sf::st_distance(sf::st_transform(ends, 4326))[1, 2]
  as.numeric(ground) / (width_mm / 100)
}
