#' A grob that paints watercolor fills when it is drawn
#'
#' The fills are computed in `makeContent()`, once the size of the viewport is
#' known, so that their dimensions are lengths on the page. Each unit of paint
#' is computed on a window of cells around it, not on the whole panel.
#'
#' @param geometry An `sfc` of shapes in the npc coordinates of the viewport,
#'   or `NULL` if `page_shapes` is given.
#' @param fill,alpha Colour and typical opacity of the paint for each shape.
#' @param page_shapes Shapes with sizes on the page, from `page_discs()` or
#'   `page_strokes()`, to use instead of `geometry`.
#' @param settings A list of paint settings, with lengths in millimetres. See
#'   `geom_sf_watercolor()`.
#'
#' @returns A gTree of class `paint_grob`.
#' @noRd
paint_grob <- function(geometry, fill, alpha, settings, page_shapes = NULL) {
  if (!is.null(geometry)) {
    geometry <- sf::st_set_crs(geometry, NA)
  }
  grid::gTree(
    geometry = geometry,
    page_shapes = page_shapes,
    fill = fill,
    alpha = alpha,
    settings = settings,
    cl = "paint_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.paint_grob <- function(x) {
  settings <- x$settings
  panel_mm <- c(
    grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  )
  pad <- settings$wobble + 1
  frame <- wash_frame(panel_mm, pad = pad, dpi = settings$dpi)
  shapes <- if (is.null(x$page_shapes)) {
    x$geometry * diag(panel_mm)
  } else {
    page_outlines(x$page_shapes, panel_mm)
  }

  units <- paint_units(x$fill, x$alpha, settings$by)
  layers <- lapply(seq_along(units), \(i) {
    members <- units[[i]]
    window <- window_frame(frame, sf::st_bbox(shapes[members]), pad = pad)
    if (is.null(window)) {
      return(NULL)
    }
    alpha <- rasterise_shapes(shapes[members], window) |>
      paint_alpha(
        alpha = x$alpha[[members[[1]]]],
        pooling = settings$pooling,
        pooling_size = settings$pooling_size / frame$cell,
        rim = settings$rim,
        rim_width = settings$rim_width / frame$cell,
        wobble = settings$wobble / frame$cell,
        wobble_size = settings$wobble_size / frame$cell,
        granulation = settings$granulation,
        grain_size = settings$grain_size / frame$cell,
        seed = unit_seed(settings$seed, i)
      )
    list(
      alpha = alpha,
      colour = layer_colour(x$fill[[members[[1]]]], settings$monochrome),
      window = window
    )
  })
  layers <- layers[!vapply(layers, is.null, logical(1))]

  if (settings$blend == "multiply" && length(layers) > 1) {
    blended <- multiply_layers(layers)
    window <- sub_frame(frame, blended$rows, blended$cols)
    return(grid::setChildren(
      x,
      grid::gList(frame_raster_grob(blended$raster, window))
    ))
  }

  rasters <- lapply(layers, \(layer) {
    frame_raster_grob(wash_raster(layer$alpha, layer$colour), layer$window)
  })
  grid::setChildren(x, do.call(grid::gList, rasters))
}

#' Combine layers of paint by multiplication
#'
#' Each layer of paint is a filter that lets through a share of the light in
#' each colour channel. Where layers overlap, the shares multiply, as with
#' layers of transparent pigment. The result is one image.
#'
#' The image reproduces the multiplied paint exactly on white paper. On
#' other paper it is slightly too dark where the paint is thin and strongly
#' coloured, by less than the paper differs from white.
#'
#' @param layers A list of layers. Each is a list with an opacity matrix
#'   (`alpha`), a colour (`colour`), and a window from `window_frame()`
#'   (`window`).
#'
#' @returns A list with the combined image as a `raster` object (`raster`),
#'   and the rows and columns of the frame that it covers (`rows`, `cols`),
#'   each as `c(first, last)`.
#' @noRd
multiply_layers <- function(layers) {
  rows <- range(unlist(lapply(layers, \(layer) layer$window$rows)))
  cols <- range(unlist(lapply(layers, \(layer) layer$window$cols)))
  dims <- c(diff(rows) + 1, diff(cols) + 1)

  # Share of light that passes through the paint, for each channel.
  through <- array(1, dim = c(dims, 3))
  for (layer in layers) {
    at_rows <- seq(layer$window$rows[[1]], layer$window$rows[[2]]) -
      rows[[1]] +
      1
    at_cols <- seq(layer$window$cols[[1]], layer$window$cols[[2]]) -
      cols[[1]] +
      1
    channels <- grDevices::col2rgb(layer$colour)[, 1] / 255
    for (channel in 1:3) {
      through[at_rows, at_cols, channel] <- through[at_rows, at_cols, channel] *
        (1 - layer$alpha * (1 - channels[[channel]]))
    }
  }

  # One opacity for all channels: the paint is as opaque as its darkest
  # channel needs. The colour is what gives the right result on white.
  clear <- pmin(through[,, 1], through[,, 2], through[,, 3])
  opacity <- 1 - clear
  painted <- opacity > 0
  colour <- array(0, dim = c(dims, 3))
  for (channel in 1:3) {
    values <- through[,, channel]
    colour[,, channel][painted] <- (values[painted] - clear[painted]) /
      opacity[painted]
  }

  raster <- grDevices::rgb(
    clamp(colour[,, 1]),
    clamp(colour[,, 2]),
    clamp(colour[,, 3]),
    clamp(opacity)
  ) |>
    matrix(nrow = dims[[1]]) |>
    grDevices::as.raster()

  list(raster = raster, rows = rows, cols = cols)
}

#' Group shapes into units that are painted in one go
#'
#' @param fill,alpha Colour and opacity of each shape.
#' @param by `"feature"` to paint every shape on its own, or `"fill"` to
#'   paint shapes that share a colour and opacity together.
#'
#' @returns A list of integer vectors of shape indices, in drawing order.
#' @noRd
paint_units <- function(fill, alpha, by) {
  if (by == "feature") {
    return(as.list(seq_along(fill)))
  }
  key <- paste(fill, alpha)
  unname(split(seq_along(fill), factor(key, levels = unique(key))))
}

#' Cut a window out of a frame
#'
#' The window is aligned to the cells of the frame and clipped to it.
#'
#' @param frame A frame from `wash_frame()`.
#' @param bbox Bounds of the area of interest, in the millimetres of the
#'   frame, with elements `xmin`, `ymin`, `xmax`, and `ymax`.
#' @param pad Margin added around `bbox`, in millimetres.
#'
#' @returns A frame that also records the rows and columns of `frame` that it
#'   covers, or `NULL` if the padded area lies outside `frame`.
#' @noRd
window_frame <- function(frame, bbox, pad) {
  cell <- frame$cell
  cols <- c(
    max(1, floor((bbox[["xmin"]] - pad - frame$xmin) / cell) + 1),
    min(frame$dims[[2]], ceiling((bbox[["xmax"]] + pad - frame$xmin) / cell))
  )
  rows <- c(
    max(1, floor((frame$ymax - bbox[["ymax"]] - pad) / cell) + 1),
    min(frame$dims[[1]], ceiling((frame$ymax - bbox[["ymin"]] + pad) / cell))
  )
  if (cols[[1]] > cols[[2]] || rows[[1]] > rows[[2]]) {
    return(NULL)
  }
  sub_frame(frame, rows, cols)
}

#' The part of a frame that covers a range of its rows and columns
#'
#' @param frame A frame from `wash_frame()`.
#' @param rows,cols The first and last row and column to keep.
#'
#' @returns A frame, which also records `rows` and `cols`.
#' @noRd
sub_frame <- function(frame, rows, cols) {
  cell <- frame$cell
  list(
    cell = cell,
    dims = c(rows[[2]] - rows[[1]] + 1, cols[[2]] - cols[[1]] + 1),
    xmin = frame$xmin + (cols[[1]] - 1) * cell,
    xmax = frame$xmin + cols[[2]] * cell,
    ymin = frame$ymax - rows[[2]] * cell,
    ymax = frame$ymax - (rows[[1]] - 1) * cell,
    rows = rows,
    cols = cols
  )
}

# A different seed for every unit, so that units do not share a noise pattern.
unit_seed <- function(seed, i) {
  (seed + i - 1) %% .Machine$integer.max
}
