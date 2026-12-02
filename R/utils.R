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
