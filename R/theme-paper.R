#' Paper themes
#'
#' Themes with an off-white paper background and dark brown ink, as a ground
#' for watercolor layers. `theme_paper()` keeps axes and a light grid.
#' `theme_paper_void()` removes everything but the paper, which suits maps.
#'
#' By default the paper is flat. Set `texture` above 0, for example to 0.05,
#' to give it a fine tooth, drawn by [element_paper()].
#'
#' @details
#' A map has a fixed shape, so the paper does not always fill the image.
#' [ggplot2::ggsave()] fills the remaining space with the colour of the
#' paper. In an R Markdown or Quarto document, set the background colour of
#' the graphics device to the colour of the paper. The built-in papers are
#' `"#F4F3ED"` (neutral) and `"#F4F1E4"` (warm).
#'
#' @inheritParams ggplot2::theme_minimal
#' @param paper Colour of the paper. Either the name of a built-in paper,
#'   `"neutral"` (an off-white, the default) or `"warm"` (a yellower
#'   off-white), or any other colour.
#' @param ink Colour of text and lines.
#' @param texture Strength of the paper texture, between 0 (flat paper, the
#'   default) and 1. A value of 0.05 gives a subtle tooth.
#'
#' @returns A ggplot2 theme.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   theme_paper()
#'
#' # Warmer, yellower paper
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   theme_paper(paper = "warm")
#'
#' # Paper with a fine tooth
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   theme_paper(texture = 0.05)
#'
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   theme_paper_void()
theme_paper <- function(
  base_size = 11,
  base_family = "",
  paper = "neutral",
  ink = "#4A3B2E",
  texture = 0
) {
  check_number(texture, min = 0, max = 1)
  paper <- paper_colour(paper)
  ggplot2::theme_minimal(
    base_size = base_size,
    base_family = base_family,
    paper = paper,
    ink = ink
  ) +
    paper_background(paper, texture)
}

#' @rdname theme_paper
#' @export
theme_paper_void <- function(
  base_size = 11,
  base_family = "",
  paper = "neutral",
  ink = "#4A3B2E",
  texture = 0
) {
  check_number(texture, min = 0, max = 1)
  paper <- paper_colour(paper)
  ggplot2::theme_void(
    base_size = base_size,
    base_family = base_family,
    paper = paper,
    ink = ink
  ) +
    paper_background(paper, texture)
}

paper_background <- function(paper, texture) {
  background <- if (texture == 0) {
    ggplot2::element_rect(fill = paper, colour = NA)
  } else {
    element_paper(fill = paper, colour = NA, texture = texture)
  }
  ggplot2::theme(plot.background = background)
}

paper_colour <- function(paper, call = rlang::caller_env()) {
  if (!rlang::is_string(paper)) {
    cli::cli_abort(
      "{.arg paper} must be a single colour or the name of a paper, not
      {.obj_type_friendly {paper}}.",
      call = call
    )
  }
  papers <- c(neutral = "#F4F3ED", warm = "#F4F1E4")
  if (paper %in% names(papers)) {
    return(papers[[paper]])
  }
  paper
}
