#' Collect and check the settings of a watercolor fill
#'
#' The watercolor geoms pass their settings to the paint grob as one list.
#' Lengths are in millimetres.
#'
#' @inheritParams geom_sf_watercolor
#' @param call The environment to report errors from.
#'
#' @returns A named list of settings, with `seed` filled in.
#' @noRd
paint_settings <- function(
  by = "feature",
  blend = "over",
  monochrome = FALSE,
  pooling = 0.25,
  pooling_size = 12,
  rim = 0.25,
  rim_width = 0.5,
  wobble = 0.4,
  wobble_size = 2.5,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  call = rlang::caller_env()
) {
  by <- rlang::arg_match(by, c("feature", "fill"), error_call = call)
  blend <- rlang::arg_match(blend, c("over", "multiply"), error_call = call)
  check_bool(monochrome, call = call)
  check_number(pooling, min = 0, call = call)
  check_number(pooling_size, min = 0, exclusive = TRUE, call = call)
  check_number(rim, min = 0, call = call)
  check_number(rim_width, min = 0, exclusive = TRUE, call = call)
  check_number(wobble, min = 0, call = call)
  check_number(wobble_size, min = 0, exclusive = TRUE, call = call)
  check_number(granulation, min = 0, call = call)
  check_number(grain_size, min = 0, exclusive = TRUE, call = call)
  check_number(dpi, min = 0, exclusive = TRUE, call = call)
  if (is.null(seed)) {
    seed <- sample.int(.Machine$integer.max, 1)
  }
  check_number(seed, call = call)

  list(
    by = by,
    blend = blend,
    monochrome = monochrome,
    pooling = pooling,
    pooling_size = pooling_size,
    rim = rim,
    rim_width = rim_width,
    wobble = wobble,
    wobble_size = wobble_size,
    granulation = granulation,
    grain_size = grain_size,
    dpi = dpi,
    seed = seed
  )
}

#' Settings for a brush stroke that goes with a fill
#'
#' A stroke is narrow, so its pooling, rim and wobble work at a smaller
#' scale than those of a fill. The stroke keeps the grain, resolution, and
#' colour mode of the fill, and uses a different seed.
#'
#' @param paint Settings from `paint_settings()`.
#'
#' @returns A named list of settings.
#' @noRd
stroke_settings <- function(paint) {
  utils::modifyList(
    paint,
    list(
      by = "feature",
      pooling = 0.2,
      pooling_size = 3,
      rim = 0.35,
      rim_width = 0.3,
      wobble = 0.15,
      wobble_size = 1.2,
      seed = unit_seed(paint$seed, 1000)
    )
  )
}
