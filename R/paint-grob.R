#' A grob that paints watercolor fills when it is drawn
#'
#' The fills are computed in `makeContent()`, once the size of the viewport is
#' known, so that their dimensions are lengths on the page. Each unit of paint
#' is computed on a window of cells around it, not on the whole panel.
#'
#' @param geometry An `sfc` of shapes in the npc coordinates of the viewport.
#' @param fill,alpha Colour and typical opacity of the paint for each shape.
#' @param settings A list of paint settings, with lengths in millimetres. See
#'   `geom_sf_watercolor()`.
#'
#' @returns A gTree of class `paint_grob`.
#' @noRd
paint_grob <- function(geometry, fill, alpha, settings) {
  grid::gTree(
    geometry = sf::st_set_crs(geometry, NA),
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
  shapes <- x$geometry * diag(panel_mm)

  units <- paint_units(x$fill, x$alpha, settings$by)
  rasters <- lapply(seq_along(units), \(i) {
    members <- units[[i]]
    window <- window_frame(frame, sf::st_bbox(shapes[members]), pad = pad)
    if (is.null(window)) {
      return(NULL)
    }
    rasterise_shapes(shapes[members], window) |>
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
      ) |>
      wash_raster(layer_colour(x$fill[[members[[1]]]], settings$monochrome)) |>
      frame_raster_grob(window)
  })

  rasters <- rasters[!vapply(rasters, is.null, logical(1))]
  grid::setChildren(x, blend_grobs(rasters, settings$blend))
}

#' Combine grobs with a blend mode
#'
#' With `"multiply"`, the grobs are composited onto one another inside an
#' isolated group, which is then drawn onto the page as usual. Devices that
#' cannot do this get the grobs drawn over one another, with a warning.
#'
#' @param grobs A list of grobs, in drawing order.
#' @param blend `"over"` or `"multiply"`.
#'
#' @returns A gList.
#' @noRd
blend_grobs <- function(grobs, blend) {
  if (blend == "over" || length(grobs) < 2) {
    return(do.call(grid::gList, grobs))
  }
  if (!device_supports_blend(blend)) {
    cli::cli_warn(
      c(
        "The graphics device does not support {.code blend = \"{blend}\"}.",
        i = "Falling back to {.code blend = \"over\"}.",
        i = "Use a device from ragg or a Cairo device for blending."
      ),
      .frequency = "regularly",
      .frequency_id = "ggwatercolor_blend_unsupported"
    )
    return(do.call(grid::gList, grobs))
  }

  blended <- Reduce(
    \(below, above) grid::groupGrob(above, op = blend, dst = below),
    grobs
  )
  grid::gList(blended)
}

device_supports_blend <- function(blend) {
  blend %in% grDevices::dev.capabilities()$compositing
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
#' @returns A frame, or `NULL` if the padded area lies outside `frame`.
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

  list(
    cell = cell,
    dims = c(rows[[2]] - rows[[1]] + 1, cols[[2]] - cols[[1]] + 1),
    xmin = frame$xmin + (cols[[1]] - 1) * cell,
    xmax = frame$xmin + cols[[2]] * cell,
    ymin = frame$ymax - rows[[2]] * cell,
    ymax = frame$ymax - (rows[[1]] - 1) * cell
  )
}

# A different seed for every unit, so that units do not share a noise pattern.
unit_seed <- function(seed, i) {
  (seed + i - 1) %% .Machine$integer.max
}
