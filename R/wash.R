#' Compute the opacity of a watercolor wash
#'
#' Turns a distance field into a matrix of opacities. The wash is strongest
#' where `distance` is zero and fades to nothing over roughly `width` cells.
#' Low-frequency noise varies how far the wash reaches, and high-frequency
#' noise adds pigment grain.
#'
#' All lengths are in cells of `distance`.
#'
#' @param distance A numeric matrix of distances from the shape, as returned
#'   by `distance_field()`.
#' @param width Nominal reach of the wash.
#' @param alpha Peak opacity, reached at the edge of the shape.
#' @param fade Exponent of the fade. Values above 1 concentrate pigment near
#'   the shape.
#' @param roughness Variation in reach, between 0 (an even band) and 1.
#' @param reach_size Feature size of the variation in reach.
#' @param granulation Strength of the grain, where 0 is none.
#' @param grain_size Feature size of the grain.
#' @param seed A single integer to make the noise reproducible, or `NULL`.
#'
#' @returns A numeric matrix with the dimensions of `distance` and values
#'   between 0 and 1.
#' @noRd
wash_alpha <- function(
  distance,
  width,
  alpha = 0.75,
  fade = 1.6,
  roughness = 0.6,
  reach_size = 1.75 * width,
  granulation = 0.5,
  grain_size = 3,
  seed = NULL
) {
  check_numeric_matrix(distance)
  check_number(width, min = 0, exclusive = TRUE)
  check_number(alpha, min = 0, max = 1)
  check_number(fade, min = 0, exclusive = TRUE)
  check_number(roughness, min = 0, max = 1)
  check_number(reach_size, min = 0, exclusive = TRUE)
  check_number(granulation, min = 0)
  check_number(grain_size, min = 0, exclusive = TRUE)

  dims <- dim(distance)
  noise <- with_optional_seed(
    seed,
    list(
      reach = reach_field(dims, reach_size),
      grain = grain_field(dims, grain_size)
    )
  )

  local_width <- pmax(
    width * (1 + roughness * noise$reach),
    .Machine$double.eps
  )
  strength <- pmax(1 - distance / local_width, 0)^fade
  clamp(alpha * strength * (1 + granulation * noise$grain))
}

#' Compute the opacity of a wash around a rasterised shape
#'
#' @param mask A logical matrix that is `TRUE` inside the shape.
#' @param blocked A logical matrix that is `TRUE` where an outward wash must
#'   not be painted. Defaults to the shape itself.
#' @param dry A logical matrix that is `TRUE` on land outside the shape, or
#'   `NULL`. An inward wash is not painted along an edge that the shape
#'   shares with this land.
#' @param direction Paint the wash outside the shape (`"out"`), inside it
#'   (`"in"`), or on both sides of its edge (`"both"`).
#' @param ... Arguments passed on to `wash_alpha()`.
#'
#' @returns A numeric matrix with the dimensions of `mask` and values between
#'   0 and 1.
#' @noRd
shape_wash_alpha <- function(
  mask,
  blocked = mask,
  dry = NULL,
  direction = c("out", "in", "both"),
  ...
) {
  direction <- rlang::arg_match(direction)
  land <- if (is.null(dry)) mask else mask | dry
  switch(
    direction,
    out = outer_wash_alpha(mask, blocked, ...),
    `in` = inner_wash_alpha(mask, land, ...),
    both = pmax(
      outer_wash_alpha(mask, blocked, ...),
      inner_wash_alpha(mask, land, ...)
    )
  )
}

outer_wash_alpha <- function(mask, blocked, ...) {
  alpha <- wash_alpha(distance_field(mask), ...)
  alpha[blocked] <- 0
  alpha
}

# The wash fades with the distance from the nearest cell that is not land.
inner_wash_alpha <- function(mask, land, ...) {
  alpha <- wash_alpha(distance_field(!land), ...)
  alpha[!mask] <- 0
  alpha
}

#' Colour an opacity matrix
#'
#' @param alpha A numeric matrix of opacities between 0 and 1, as returned by
#'   `wash_alpha()`.
#' @param colour A single colour.
#'
#' @returns A `raster` object with the dimensions of `alpha`.
#' @noRd
wash_raster <- function(alpha, colour) {
  check_numeric_matrix(alpha)
  if (!rlang::is_string(colour)) {
    cli::cli_abort(
      "{.arg colour} must be a single colour, not {.obj_type_friendly {colour}}."
    )
  }

  channels <- grDevices::col2rgb(colour)[, 1] / 255
  grDevices::rgb(channels[[1]], channels[[2]], channels[[3]], clamp(alpha)) |>
    matrix(nrow = nrow(alpha)) |>
    grDevices::as.raster()
}

clamp <- function(x, lower = 0, upper = 1) {
  # The matrix comes first so that its dimensions are kept.
  pmax(pmin(x, upper), lower)
}
