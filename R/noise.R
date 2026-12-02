#' Noise fields for a wash
#'
#' `reach_field()` gives smooth, low-frequency noise that varies how far a
#' wash spreads. `grain_field()` gives fine noise that imitates pigment
#' settling into paper.
#'
#' @param dims Dimensions of the field, as `c(rows, columns)`.
#' @param size Approximate feature size, in cells.
#'
#' @returns A numeric matrix with values between -1 and 1.
#' @noRd
reach_field <- function(dims, size) {
  ambient::noise_simplex(
    dims,
    frequency = 1 / size,
    fractal = "fbm",
    octaves = 4
  ) |>
    normalise_noise()
}

grain_field <- function(dims, size) {
  # Simplex noise cannot resolve features of a cell or smaller.
  if (size <= 1) {
    return(matrix(stats::runif(prod(dims), -1, 1), nrow = dims[[1]]))
  }
  ambient::noise_simplex(dims, frequency = 1 / size, fractal = "none") |>
    normalise_noise()
}

normalise_noise <- function(x) {
  peak <- max(abs(x))
  if (peak == 0) {
    return(x)
  }
  x / peak
}

with_optional_seed <- function(seed, code) {
  if (is.null(seed)) {
    return(code)
  }
  check_number(seed)
  withr::with_seed(seed, code)
}
