#' Distance from every cell to the nearest cell of a shape
#'
#' @param mask A logical matrix that is `TRUE` inside the shape.
#'
#' @returns A numeric matrix with the dimensions of `mask`. Values are
#'   Euclidean distances in cells, measured between cell centres. They are 0
#'   inside the shape and `Inf` everywhere if the shape is empty.
#' @noRd
distance_field <- function(mask) {
  if (!is.matrix(mask) || !is.logical(mask) || anyNA(mask)) {
    cli::cli_abort(
      "{.arg mask} must be a logical matrix with no missing values."
    )
  }
  if (!any(mask)) {
    return(matrix(Inf, nrow = nrow(mask), ncol = ncol(mask)))
  }
  if (all(mask)) {
    return(matrix(0, nrow = nrow(mask), ncol = ncol(mask)))
  }

  # terra measures from `NA` cells to the nearest non-`NA` cell. A "local" CRS
  # keeps the calculation planar, with one unit per cell.
  shape <- matrix(NA_real_, nrow = nrow(mask), ncol = ncol(mask))
  shape[mask] <- 1
  terra::rast(shape, crs = "local") |>
    terra::distance() |>
    terra::as.matrix(wide = TRUE) |>
    unname()
}
