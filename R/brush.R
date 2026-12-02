#' Compute the opacity of a brush stroke
#'
#' Paints a line as one stroke of a brush. The width of the stroke changes
#' along the line and narrows at the ends. The pigment can also thin out
#' along the line, and thin passages can break into the streaks of a dry
#' brush.
#'
#' All lengths are in cells. Positions are measured from an arbitrary origin,
#' with `x` to the right and `y` up.
#'
#' @param path A two-column numeric matrix of positions along the line.
#' @param width Typical width of the stroke.
#' @param alpha Typical opacity of the stroke.
#' @param width_variation How much the width changes along the stroke, as a
#'   proportion of `width`. Use 0 for a constant width.
#' @param variation_size Distance along the stroke over which the width and
#'   the pigment change.
#' @param taper Distance from each end over which the stroke narrows. Use 0
#'   for no taper.
#' @param pigment_variation How much the opacity changes along the stroke, as
#'   a proportion of `alpha`.
#' @param dry_brush Strength of the streaks where the pigment is thin,
#'   between 0 and 1. It has an effect only if `pigment_variation` is above
#'   0.
#' @param streak_length,streak_width Size of the streaks, along and across
#'   the stroke.
#' @param rim Extra opacity at the edge of the stroke.
#' @param rim_width Distance over which the rim fades into the stroke.
#' @param wobble How far the edge strays from a smooth outline.
#' @param wobble_size Feature size of the strays in the edge.
#' @param granulation Strength of the grain, where 0 is none.
#' @param grain_size Feature size of the grain.
#' @param seed A single integer to make the stroke reproducible, or `NULL`.
#'
#' @returns A list with the opacity as a numeric matrix (`alpha`), whose
#'   first row is the top, and the position of the bottom left corner of the
#'   matrix (`xmin`, `ymin`). Returns `NULL` if `path` has no length.
#' @noRd
brush_alpha <- function(
  path,
  width,
  alpha = 0.7,
  width_variation = 0.35,
  variation_size = 200,
  taper = 50,
  pigment_variation = 0,
  dry_brush = 0,
  streak_length = 140,
  streak_width = 2,
  rim = 0.3,
  rim_width = 3.5,
  wobble = 1.8,
  wobble_size = 14,
  granulation = 0.35,
  grain_size = 3,
  seed = NULL
) {
  check_numeric_matrix(path)
  check_number(width, min = 0, exclusive = TRUE)
  check_number(alpha, min = 0, max = 1)

  line <- densify_path(path, spacing = 0.5)
  if (is.null(line)) {
    return(NULL)
  }

  with_optional_seed(seed, {
    width_at <- width *
      (1 + width_variation * wander(line$s, variation_size)) *
      end_taper(line$s, taper)
    load_at <- 1 + pigment_variation * wander(line$s, 1.6 * variation_size)

    field <- stroke_field(line, reach = max(width_at) / 2 + wobble + 2)
    dims <- dim(field$d)
    near <- !is.na(field$d)
    edge_noise <- reach_field(dims, wobble_size)[near]
    grain <- grain_field(dims, grain_size)[near]
    streak_seed <- sample.int(.Machine$integer.max, 1)
  })

  s <- field$s[near]
  half_width <- stats::approx(line$s, width_at, s)$y / 2
  load <- stats::approx(line$s, load_at, s)$y

  # Negative inside the stroke.
  signed <- field$d[near] - half_width + wobble * edge_noise
  coverage <- clamp(0.5 - signed / 2)
  edge <- rim * exp(-pmax(-signed, 0) / rim_width)

  gaps <- 0
  if (dry_brush > 0 && pigment_variation > 0) {
    # Bristle streaks run along the stroke: long in `s` and narrow in `u`.
    streaks <- ambient::gen_simplex(
      s / streak_length,
      field$u[near] / streak_width,
      seed = streak_seed
    )
    dryness <- clamp((1 - load) / pigment_variation)
    gaps <- dry_brush * dryness * clamp(0.5 + 1.6 * streaks)
  }

  opacity <- matrix(0, nrow = dims[[1]], ncol = dims[[2]])
  opacity[near] <- clamp(
    coverage * (alpha * load + edge) * (1 + granulation * grain) * (1 - gaps)
  )
  list(alpha = opacity, xmin = field$xmin, ymin = field$ymin)
}

#' Resample a path to evenly spaced points
#'
#' @param path A two-column numeric matrix of positions.
#' @param spacing Distance between the points.
#'
#' @returns A data frame with the distance along the path (`s`), the
#'   position (`x`, `y`), and the unit tangent (`tx`, `ty`) at each point, or
#'   `NULL` if the path has no length.
#' @noRd
densify_path <- function(path, spacing) {
  path <- path[stats::complete.cases(path), , drop = FALSE]
  if (nrow(path) < 2) {
    return(NULL)
  }
  steps <- sqrt(rowSums(diff(path)^2))
  path <- path[c(TRUE, steps > 0), , drop = FALSE]
  if (nrow(path) < 2) {
    return(NULL)
  }

  along <- c(0, cumsum(sqrt(rowSums(diff(path)^2))))
  s <- seq(0, max(along), by = spacing)
  if (length(s) < 2) {
    s <- c(0, max(along))
  }
  x <- stats::approx(along, path[, 1], s)$y
  y <- stats::approx(along, path[, 2], s)$y

  n <- length(s)
  tx <- c(diff(x), x[[n]] - x[[n - 1]])
  ty <- c(diff(y), y[[n]] - y[[n - 1]])
  size <- sqrt(tx^2 + ty^2)
  size[size == 0] <- 1
  data.frame(s = s, x = x, y = y, tx = tx / size, ty = ty / size)
}

#' Smooth random values along a line
#'
#' @param s Distances along the line.
#' @param size Distance over which the values change.
#'
#' @returns A numeric vector between -1 and 1, one value for each of `s`.
#' @noRd
wander <- function(s, size) {
  knots <- seq(min(s) - size, max(s) + 2 * size, by = size)
  values <- stats::spline(
    knots,
    stats::runif(length(knots), -1, 1),
    xout = s
  )$y
  clamp(values, -1, 1)
}

#' Narrowing of a stroke towards its ends
#'
#' @param s Distances along the stroke, starting at 0.
#' @param taper Distance from each end over which the stroke narrows.
#'
#' @returns A numeric vector of proportions of the full width, between 0.35
#'   at the ends and 1.
#' @noRd
end_taper <- function(s, taper) {
  if (taper <= 0) {
    return(rep(1, length(s)))
  }
  from_end <- pmin(s, max(s) - s)
  0.35 + 0.65 * pmin(from_end / taper, 1)^0.6
}

#' Distances from the cells around a line to the line
#'
#' @param line A line from `densify_path()`.
#' @param reach How far from the line to look.
#'
#' @returns A list of numeric matrices, whose first row is the top, with one
#'   cell per unit of distance. For each cell within `reach` of the line they
#'   hold the distance to the nearest point of the line (`d`), that point's
#'   distance along the line (`s`), and the offset across the line (`u`),
#'   which is positive to the left of the direction of travel. Other cells
#'   are `NA`. `xmin` and `ymin` give the bottom left corner of the matrices.
#' @noRd
stroke_field <- function(line, reach) {
  pad <- ceiling(reach) + 1
  xmin <- floor(min(line$x)) - pad
  ymin <- floor(min(line$y)) - pad
  n_col <- ceiling(max(line$x)) - xmin + pad
  n_row <- ceiling(max(line$y)) - ymin + pad
  ymax <- ymin + n_row

  col <- floor(line$x - xmin)
  row <- floor(ymax - line$y)
  d <- matrix(Inf, nrow = n_row, ncol = n_col)
  s <- matrix(NA_real_, nrow = n_row, ncol = n_col)
  u <- matrix(NA_real_, nrow = n_row, ncol = n_col)

  offsets <- expand.grid(col = -pad:pad, row = -pad:pad)
  offsets <- offsets[offsets$col^2 + offsets$row^2 <= (pad + 1)^2, ]
  for (k in seq_len(nrow(offsets))) {
    at_col <- col + offsets$col[[k]]
    at_row <- row + offsets$row[[k]]
    index <- at_row + 1 + at_col * n_row
    dx <- xmin + at_col + 0.5 - line$x
    dy <- ymax - at_row - 0.5 - line$y
    distance <- sqrt(dx^2 + dy^2)

    closer <- at_col >= 0 &
      at_col < n_col &
      at_row >= 0 &
      at_row < n_row &
      distance <= reach
    closer[closer] <- distance[closer] < d[index[closer]]
    if (!any(closer)) {
      next
    }
    # Where several points of the line reach one cell, keep the nearest.
    pick <- which(closer)
    pick <- pick[order(distance[pick])]
    pick <- pick[!duplicated(index[pick])]
    d[index[pick]] <- distance[pick]
    s[index[pick]] <- line$s[pick]
    u[index[pick]] <- line$tx[pick] * dy[pick] - line$ty[pick] * dx[pick]
  }

  d[is.infinite(d)] <- NA
  list(d = d, s = s, u = u, xmin = xmin, ymin = ymin)
}
