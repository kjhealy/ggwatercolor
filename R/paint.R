#' Compute the opacity of a watercolor fill
#'
#' Turns a rasterised shape into a matrix of opacities for a painted fill.
#' Low-frequency noise shifts the edge of the paint away from the edge of the
#' shape and varies how much pigment pools across it. Extra pigment collects
#' in a rim along the edge, and high-frequency noise adds grain.
#'
#' All lengths are in cells of `mask`.
#'
#' @param mask A logical matrix that is `TRUE` inside the shape.
#' @param alpha Typical opacity of the fill.
#' @param pooling Variation in opacity across the fill, where 0 is flat.
#' @param pooling_size Feature size of the variation in opacity.
#' @param rim Extra opacity at the edge of the fill.
#' @param rim_width Distance over which the rim fades into the fill.
#' @param wobble How far the edge of the paint strays from the edge of the
#'   shape, where 0 follows it exactly.
#' @param wobble_size Feature size of the strays in the edge.
#' @param granulation Strength of the grain, where 0 is none.
#' @param grain_size Feature size of the grain.
#' @param seed A single integer to make the noise reproducible, or `NULL`.
#'
#' @returns A numeric matrix with the dimensions of `mask` and values between
#'   0 and 1.
#' @noRd
paint_alpha <- function(
  mask,
  alpha = 0.5,
  pooling = 0.25,
  pooling_size = 120,
  rim = 0.25,
  rim_width = 5,
  wobble = 4,
  wobble_size = 25,
  granulation = 0.35,
  grain_size = 3,
  seed = NULL
) {
  if (!is.matrix(mask) || !is.logical(mask) || anyNA(mask)) {
    cli::cli_abort(
      "{.arg mask} must be a logical matrix with no missing values."
    )
  }
  check_number(alpha, min = 0, max = 1)
  check_number(pooling, min = 0)
  check_number(pooling_size, min = 0, exclusive = TRUE)
  check_number(rim, min = 0)
  check_number(rim_width, min = 0, exclusive = TRUE)
  check_number(wobble, min = 0)
  check_number(wobble_size, min = 0, exclusive = TRUE)
  check_number(granulation, min = 0)
  check_number(grain_size, min = 0, exclusive = TRUE)

  dims <- dim(mask)
  noise <- with_optional_seed(
    seed,
    list(
      edge = reach_field(dims, wobble_size),
      pool = reach_field(dims, pooling_size),
      grain = grain_field(dims, grain_size)
    )
  )

  # Negative inside the paint and positive outside it.
  signed <- distance_field(mask) - distance_field(!mask) + wobble * noise$edge
  depth <- pmax(-signed, 0)

  # The edge is softened over about two cells.
  coverage <- clamp(0.5 - signed / 2)
  body <- alpha * (1 + pooling * noise$pool)
  edge <- rim * exp(-depth / rim_width)

  clamp(coverage * (body + edge) * (1 + granulation * noise$grain))
}
