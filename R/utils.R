check_number <- function(
  x,
  min = -Inf,
  max = Inf,
  exclusive = FALSE,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bare_numeric(x, n = 1) || is.na(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a single number, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  too_small <- if (exclusive) x <= min else x < min
  if (too_small || x > max) {
    cli::cli_abort(
      "{.arg {arg}} must be {describe_range(min, max, exclusive)}, not {x}.",
      call = call
    )
  }
  invisible(x)
}

check_numeric_matrix <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!is.matrix(x) || !is.numeric(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be a numeric matrix, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  invisible(x)
}

describe_range <- function(min, max, exclusive) {
  lower <- if (exclusive) "greater than" else "at least"
  if (is.finite(max)) {
    return(paste0("between ", min, " and ", max))
  }
  paste(lower, min)
}

# Checks a mask and returns its geometry, or `NULL` if there is no mask.
check_mask <- function(
  mask,
  arg = rlang::caller_arg(mask),
  call = rlang::caller_env()
) {
  if (is.null(mask)) {
    return(NULL)
  }
  if (!inherits(mask, c("sf", "sfc"))) {
    cli::cli_abort(
      "{.arg {arg}} must be an {.cls sf} or {.cls sfc} object, not
      {.obj_type_friendly {mask}}.",
      call = call
    )
  }
  mask <- sf::st_geometry(mask)
  if (is.na(sf::st_crs(mask))) {
    cli::cli_abort(
      "{.arg {arg}} must have a coordinate reference system.",
      call = call
    )
  }
  areas <- sf::st_dimension(mask) == 2
  if (!all(areas, na.rm = TRUE)) {
    cli::cli_abort(
      "{.arg {arg}} must hold only polygons.",
      call = call
    )
  }
  mask
}

check_bool <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be `TRUE` or `FALSE`, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  invisible(x)
}
