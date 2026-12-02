#' A grob that paints washes around shapes when it is drawn
#'
#' The wash is computed in `makeContent()`, once the size of the viewport is
#' known, so that its dimensions are lengths on the page.
#'
#' @param geometry An `sfc` of shapes in the npc coordinates of the viewport.
#' @param fill,alpha Colour and peak opacity of the wash for each shape.
#' @param settings A list of wash settings, with lengths in millimetres. See
#'   `geom_sf_wash()`.
#'
#' @returns A gTree of class `wash_grob`.
#' @noRd
wash_grob <- function(geometry, fill, alpha, settings) {
  grid::gTree(
    geometry = sf::st_set_crs(geometry, NA),
    fill = fill,
    alpha = alpha,
    settings = settings,
    cl = "wash_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.wash_grob <- function(x) {
  settings <- x$settings
  panel_mm <- c(
    grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  )
  frame <- wash_frame(
    panel_mm,
    pad = settings$width * (1 + settings$roughness),
    dpi = settings$dpi
  )

  shapes <- x$geometry * diag(panel_mm)
  washes <- unique(data.frame(fill = x$fill, alpha = x$alpha))
  masks <- lapply(seq_len(nrow(washes)), \(i) {
    in_wash <- x$fill == washes$fill[[i]] & x$alpha == washes$alpha[[i]]
    rasterise_shapes(shapes[in_wash], frame)
  })
  blocked <- Reduce(`|`, masks)

  rasters <- lapply(seq_along(masks), \(i) {
    shape_wash_alpha(
      masks[[i]],
      blocked = blocked,
      direction = settings$direction,
      width = settings$width / frame$cell,
      alpha = washes$alpha[[i]],
      fade = settings$fade,
      roughness = settings$roughness,
      reach_size = settings$reach_size / frame$cell,
      granulation = settings$granulation,
      grain_size = settings$grain_size / frame$cell,
      seed = settings$seed
    ) |>
      wash_raster(layer_colour(washes$fill[[i]], settings$monochrome)) |>
      frame_raster_grob(frame)
  })

  grid::setChildren(x, do.call(grid::gList, rasters))
}

#' Lay out the grid of cells that a wash is computed on
#'
#' The grid covers the panel plus a margin of `pad` on every side, so that
#' shapes just outside the panel still cast a wash into it.
#'
#' @param panel_mm Width and height of the panel, in millimetres.
#' @param pad Margin around the panel, in millimetres.
#' @param dpi Cells per inch. Lowered, with a warning, if the grid would have
#'   more than `max_cells` cells.
#' @param max_cells The largest number of cells allowed in the grid.
#'
#' @returns A list with the cell size in millimetres (`cell`), the dimensions
#'   of the grid as `c(rows, columns)` (`dims`), and its bounds in millimetres
#'   from the bottom left of the panel (`xmin`, `xmax`, `ymin`, `ymax`).
#' @noRd
wash_frame <- function(panel_mm, pad, dpi, max_cells = max_wash_cells()) {
  dpi <- capped_dpi(panel_mm + 2 * pad, dpi, max_cells)
  cell <- 25.4 / dpi
  n_col <- max(1, ceiling((panel_mm[[1]] + 2 * pad) / cell))
  n_row <- max(1, ceiling((panel_mm[[2]] + 2 * pad) / cell))

  list(
    cell = cell,
    dims = c(n_row, n_col),
    xmin = -pad,
    xmax = -pad + n_col * cell,
    ymin = -pad,
    ymax = -pad + n_row * cell
  )
}

#' Lower a resolution that would need too many cells
#'
#' @param size_mm Width and height of the area to cover, in millimetres.
#' @param dpi Requested cells per inch.
#' @param max_cells The largest number of cells allowed.
#'
#' @returns `dpi`, or a lower value that keeps the grid within `max_cells`.
#' @noRd
capped_dpi <- function(size_mm, dpi, max_cells = max_wash_cells()) {
  cells <- prod(size_mm / 25.4 * dpi)
  if (cells <= max_cells) {
    return(dpi)
  }

  capped <- dpi * sqrt(max_cells / cells)
  cli::cli_warn(
    c(
      "Drawing at {round(capped)} dpi instead of {round(dpi)} dpi to keep
      the image to a manageable size.",
      i = "Lower {.arg dpi}, or raise the limit with
      {.code options(ggwatercolor.max_cells = )}."
    ),
    .frequency = "regularly",
    .frequency_id = "ggwatercolor_capped_dpi"
  )
  capped
}

max_wash_cells <- function() {
  getOption("ggwatercolor.max_cells", 2.5e7)
}

#' Rasterise shapes onto a wash frame
#'
#' @param shapes An `sfc` in millimetres from the bottom left of the panel.
#' @param frame A frame from `wash_frame()`.
#'
#' @returns A logical matrix that is `TRUE` where a cell centre is covered by
#'   a shape. The first row is the top of the frame.
#' @noRd
rasterise_shapes <- function(shapes, frame) {
  # terra assumes longitude and latitude for small extents unless told
  # otherwise, so both objects get an explicit planar CRS.
  grid <- terra::rast(
    nrows = frame$dims[[1]],
    ncols = frame$dims[[2]],
    xmin = frame$xmin,
    xmax = frame$xmax,
    ymin = frame$ymin,
    ymax = frame$ymax,
    crs = "local"
  )
  outlines <- terra::vect(shapes)
  terra::crs(outlines) <- "local"

  covered <- terra::rasterize(outlines, grid, background = 0) |>
    terra::as.matrix(wide = TRUE) |>
    unname()
  covered == 1
}

frame_raster_grob <- function(raster, frame) {
  grid::rasterGrob(
    raster,
    x = grid::unit(frame$xmin, "mm"),
    y = grid::unit(frame$ymin, "mm"),
    width = grid::unit(frame$xmax - frame$xmin, "mm"),
    height = grid::unit(frame$ymax - frame$ymin, "mm"),
    just = c("left", "bottom"),
    interpolate = TRUE
  )
}
