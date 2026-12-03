#' Trace hachure lines down the slopes of a surface
#'
#' Lines start on the highest ground first and run down the slope. A line
#' stops on flat ground, at the edge of the surface, or when it comes within
#' `separation` of a line that is already placed. This keeps the lines evenly
#' spaced.
#'
#' Positions are in cells of `z`, measured from the bottom left corner of the
#' matrix, with `x` to the right and `y` up.
#'
#' @param z A numeric matrix of heights. The first row is the top. Cells
#'   with missing values are off the surface.
#' @param cell_size Width of a cell, in the units of `z`.
#' @param separation Smallest distance between lines, in cells.
#' @param min_slope Lines are not drawn on ground flatter than this, in
#'   degrees.
#' @param min_length Lines shorter than this are dropped, in cells.
#' @param step Length of each step along a line, in cells.
#' @param max_steps The largest number of steps in one line.
#' @param seed A single integer to make the placement reproducible, or
#'   `NULL`.
#'
#' @returns A data frame with one row per line segment and columns `x`, `y`,
#'   `xend`, `yend`, `slope` (in degrees), and `line`.
#' @noRd
hachure_lines <- function(
  z,
  cell_size,
  separation = 2,
  min_slope = 3,
  min_length = 3,
  step = 0.5,
  max_steps = 2000,
  seed = NULL
) {
  check_numeric_matrix(z)
  check_number(cell_size, min = 0, exclusive = TRUE)
  check_number(separation, min = 0, exclusive = TRUE)
  check_number(min_slope, min = 0, max = 90)
  check_number(min_length, min = 0)
  check_number(step, min = 0, exclusive = TRUE)

  field <- slope_field(z, cell_size)
  field$slope[!is.na(field$slope) & field$slope < min_slope] <- NA
  seeds <- with_optional_seed(seed, hachure_seeds(z, field, separation))

  n_row <- nrow(z)
  n_col <- ncol(z)
  taken <- matrix(
    FALSE,
    nrow = ceiling(n_row / separation),
    ncol = ceiling(n_col / separation)
  )
  min_steps <- max(1, ceiling(min_length / step))

  lines <- vector("list", nrow(seeds))
  for (s in seq_len(nrow(seeds))) {
    if (taken[[block_index(seeds$x[[s]], seeds$y[[s]], separation, taken)]]) {
      next
    }
    path <- trace_line(
      field,
      seeds$x[[s]],
      seeds$y[[s]],
      taken = taken,
      separation = separation,
      step = step,
      max_steps = max_steps
    )
    n <- length(path$slope)
    if (n < min_steps) {
      next
    }
    taken[block_index(path$x, path$y, separation, taken)] <- TRUE
    lines[[s]] <- data.frame(
      x = path$x[seq_len(n)],
      y = path$y[seq_len(n)],
      xend = path$x[seq_len(n) + 1],
      yend = path$y[seq_len(n) + 1],
      slope = path$slope,
      line = s
    )
  }

  lines <- do.call(rbind, lines)
  if (is.null(lines)) {
    return(data.frame(
      x = numeric(),
      y = numeric(),
      xend = numeric(),
      yend = numeric(),
      slope = numeric(),
      line = integer()
    ))
  }
  lines
}

#' Follow the slope down from a starting point
#'
#' @param field A slope field from `slope_field()`.
#' @param x,y Starting position, in cells.
#' @param taken A logical matrix of blocks that other lines occupy.
#' @param separation Width of a block of `taken`, in cells.
#' @param step,max_steps Length and largest number of steps.
#'
#' @returns A list with the positions along the line (`x`, `y`) and the
#'   slope at the start of each step (`slope`). `x` and `y` are one longer
#'   than `slope`.
#' @noRd
trace_line <- function(field, x, y, taken, separation, step, max_steps) {
  n_row <- nrow(field$slope)
  n_col <- ncol(field$slope)
  xs <- numeric(max_steps + 1)
  ys <- numeric(max_steps + 1)
  slopes <- numeric(max_steps)
  xs[[1]] <- x
  ys[[1]] <- y
  n <- 0

  for (i in seq_len(max_steps)) {
    cell <- (n_row - floor(y)) + floor(x) * n_row
    slope <- field$slope[[cell]]
    if (is.na(slope)) {
      break
    }
    x <- x + field$dx[[cell]] * step
    y <- y + field$dy[[cell]] * step
    if (x < 0 || x >= n_col || y < 0 || y >= n_row) {
      break
    }
    if (taken[[block_index(x, y, separation, taken)]]) {
      break
    }
    n <- i
    xs[[i + 1]] <- x
    ys[[i + 1]] <- y
    slopes[[i]] <- slope
  }

  list(
    x = xs[seq_len(n + 1)],
    y = ys[seq_len(n + 1)],
    slope = slopes[seq_len(n)]
  )
}

#' Slope and downhill direction of a surface
#'
#' @param z A numeric matrix of heights. The first row is the top.
#' @param cell_size Width of a cell, in the units of `z`.
#'
#' @returns A list of matrices with the dimensions of `z`: `slope` in
#'   degrees, and `dx` and `dy`, a unit vector that points down the slope
#'   with `y` up. All are missing where the slope cannot be found, and the
#'   direction is missing on level ground.
#' @noRd
slope_field <- function(z, cell_size) {
  n_row <- nrow(z)
  n_col <- ncol(z)
  east <- z[, c(seq_len(n_col)[-1], n_col), drop = FALSE]
  west <- z[, c(1, seq_len(n_col - 1)), drop = FALSE]
  north <- z[c(1, seq_len(n_row - 1)), , drop = FALSE]
  south <- z[c(seq_len(n_row)[-1], n_row), , drop = FALSE]

  gx <- (east - west) / (2 * cell_size)
  gy <- (north - south) / (2 * cell_size)
  steepness <- sqrt(gx^2 + gy^2)
  level <- !is.na(steepness) & steepness == 0

  dx <- -gx / steepness
  dy <- -gy / steepness
  dx[level] <- NA
  dy[level] <- NA
  slope <- atan(steepness) * 180 / pi
  slope[level] <- NA

  list(slope = slope, dx = dx, dy = dy)
}

#' Choose a vertical exaggeration from the slopes of a surface
#'
#' The exaggeration brings the slope at the `prob` quantile of the surface
#' to `steep_slope`, so that the steepest ground gets the heaviest lines.
#'
#' @param z A numeric matrix of heights. The first row is the top.
#' @param cell_size Width of a cell, in the units of `z`.
#' @param steep_slope The slope that the steep ground must reach, in degrees.
#' @param prob The quantile of the slopes that counts as steep ground.
#'
#' @returns A single positive number. It is 1 if the surface has no slopes.
#' @noRd
auto_exaggeration <- function(z, cell_size, steep_slope, prob = 0.995) {
  slope <- slope_field(z, cell_size)$slope
  slope <- slope[!is.na(slope)]
  if (length(slope) == 0) {
    return(1)
  }
  steep <- stats::quantile(tan(slope * pi / 180), prob, names = FALSE)
  if (steep <= 0) {
    return(1)
  }
  tan(steep_slope * pi / 180) / steep
}

#' How much the light changes the weight of each line segment
#'
#' A segment runs down its slope. The weight falls where the slope faces the
#' light and rises where the slope faces away.
#'
#' @param lines A data frame of line segments from `hachure_lines()`.
#' @param bearing The compass bearing that the light comes from, in degrees
#'   clockwise from the top of the grid.
#' @param strength The largest proportional change in weight.
#'
#' @returns A numeric vector with one multiplier per segment, between
#'   `1 - strength` and `1 + strength`.
#' @noRd
light_weight <- function(lines, bearing, strength) {
  run_x <- lines$xend - lines$x
  run_y <- lines$yend - lines$y
  angle <- bearing * pi / 180
  facing <- (run_x * sin(angle) + run_y * cos(angle)) /
    sqrt(run_x^2 + run_y^2)
  facing[!is.finite(facing)] <- 0

  1 - strength * facing
}

#' Starting points for hachure lines
#'
#' One point in each block of `separation` cells, at a random place in the
#' block, kept if it is on sloping ground. The highest points come first.
#'
#' @param z A numeric matrix of heights.
#' @param field The slope field of `z`, from `slope_field()`.
#' @param separation Width of a block, in cells.
#'
#' @returns A data frame with columns `x` and `y`, in cells.
#' @noRd
hachure_seeds <- function(z, field, separation) {
  n_row <- nrow(field$slope)
  n_col <- ncol(field$slope)
  seeds <- expand.grid(
    x = seq(0, n_col - separation, by = separation),
    y = seq(0, n_row - separation, by = separation)
  )
  if (nrow(seeds) == 0) {
    return(data.frame(x = numeric(), y = numeric()))
  }
  seeds$x <- seeds$x + stats::runif(nrow(seeds)) * separation
  seeds$y <- seeds$y + stats::runif(nrow(seeds)) * separation

  cell <- (n_row - floor(seeds$y)) + floor(seeds$x) * n_row
  seeds$height <- z[cell]
  seeds <- seeds[!is.na(field$slope[cell]), , drop = FALSE]
  seeds[order(-seeds$height), c("x", "y"), drop = FALSE]
}

block_index <- function(x, y, separation, taken) {
  row <- pmin(nrow(taken), nrow(taken) - floor(y / separation))
  col <- pmin(ncol(taken), floor(x / separation) + 1)
  pmax(row, 1) + (col - 1) * nrow(taken)
}

#' Smooth a matrix with a Gaussian blur
#'
#' Missing cells are ignored and stay missing.
#'
#' @param z A numeric matrix.
#' @param sigma Standard deviation of the blur, in cells. Use 0 for no blur.
#'
#' @returns A numeric matrix with the dimensions of `z`.
#' @noRd
smooth_matrix <- function(z, sigma) {
  if (sigma <= 0 || all(is.na(z))) {
    return(z)
  }
  radius <- max(1, ceiling(3 * sigma))
  offsets <- seq(-radius, radius)
  weights <- outer(offsets, offsets, \(i, j) exp(-(i^2 + j^2) / (2 * sigma^2)))

  known <- !is.na(z)
  filled <- z
  filled[!known] <- 0
  total <- focal_sum(filled, weights) / focal_sum(known + 0, weights)
  total[!known] <- NA
  total
}

focal_sum <- function(z, weights) {
  terra::rast(z, crs = "local") |>
    terra::focal(w = weights, fun = "sum", na.rm = TRUE) |>
    terra::as.matrix(wide = TRUE) |>
    unname()
}
