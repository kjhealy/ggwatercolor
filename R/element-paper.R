#' Theme element for textured paper
#'
#' `element_paper()` is a rectangle with the fine tooth of watercolor paper.
#' It can be used wherever a theme takes [ggplot2::element_rect()], and is
#' meant for `plot.background`, where it covers the whole page.
#' [theme_paper()] uses it when its `texture` argument is above 0.
#'
#' @details
#' ggwatercolor computes the texture when the device draws the plot, so
#' `grain_size` is a length on the page. The result is a raster image.
#'
#' @param fill Colour of the paper.
#' @param colour Colour of the border. Use `NA` for no border.
#' @param texture Strength of the texture, as the largest proportional change
#'   in the brightness of the paper.
#' @param grain_size Approximate size of the tooth, in millimetres.
#' @param dpi Resolution of the texture, in cells per inch.
#' @param seed A single integer that fixes the pattern of the texture.
#' @param ... Other arguments passed on to [ggplot2::element_rect()].
#'
#' @returns A theme element.
#' @seealso [theme_paper()]
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(displ, hwy)) +
#'   geom_point() +
#'   theme(
#'     plot.background = element_paper(fill = "#E8E2D0", texture = 0.1),
#'     panel.background = element_blank()
#'   )
element_paper <- S7::new_class(
  "element_paper",
  parent = ggplot2::element_rect,
  properties = list(
    texture = S7::class_numeric,
    grain_size = S7::class_numeric,
    dpi = S7::class_numeric,
    seed = S7::class_numeric
  ),
  constructor = function(
    fill = NULL,
    colour = NULL,
    texture = 0.05,
    grain_size = 0.35,
    dpi = 200,
    seed = 1,
    ...
  ) {
    check_number(texture, min = 0, max = 1)
    check_number(grain_size, min = 0, exclusive = TRUE)
    check_number(dpi, min = 0, exclusive = TRUE)
    check_number(seed)

    S7::new_object(
      ggplot2::element_rect(fill = fill, colour = colour, ...),
      texture = texture,
      grain_size = grain_size,
      dpi = dpi,
      seed = seed
    )
  }
)

S7::method(element_grob, element_paper) <- function(element, ...) {
  border <- ggplot2::element_grob(
    ggplot2::element_rect(
      fill = NA,
      colour = element@colour,
      linewidth = element@linewidth,
      linetype = element@linetype
    ),
    ...
  )
  if (is.null(element@fill) || is.na(element@fill)) {
    return(border)
  }

  grid::gTree(
    fill = element@fill,
    texture = element@texture,
    grain_size = element@grain_size,
    dpi = element@dpi,
    seed = element@seed,
    border = border,
    cl = "paper_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.paper_grob <- function(x) {
  size_in <- c(
    grid::convertWidth(grid::unit(1, "npc"), "in", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "in", valueOnly = TRUE)
  )
  dpi <- capped_dpi(size_in * 25.4, x$dpi)
  dims <- pmax(1, ceiling(rev(size_in) * dpi))

  sheet <- paper_raster(
    dims,
    colour = x$fill,
    texture = x$texture,
    grain_size = x$grain_size * dpi / 25.4,
    seed = x$seed
  )

  grid::setChildren(
    x,
    grid::gList(
      grid::rasterGrob(
        sheet,
        width = grid::unit(1, "npc"),
        height = grid::unit(1, "npc"),
        interpolate = TRUE
      ),
      x$border
    )
  )
}

#' Draw a sheet of textured paper
#'
#' @param dims Dimensions of the sheet in cells, as `c(rows, columns)`.
#' @param colour Colour of the paper.
#' @param texture Largest proportional change in brightness.
#' @param grain_size Feature size of the tooth, in cells.
#' @param seed A single integer to make the texture reproducible, or `NULL`.
#'
#' @returns An opaque `raster` object with dimensions `dims`.
#' @noRd
paper_raster <- function(dims, colour, texture, grain_size, seed = NULL) {
  relief <- with_optional_seed(seed, grain_field(dims, grain_size))
  shade <- 1 + texture * relief
  channels <- grDevices::col2rgb(colour)[, 1] / 255

  grDevices::rgb(
    clamp(channels[[1]] * shade),
    clamp(channels[[2]] * shade),
    clamp(channels[[3]] * shade)
  ) |>
    matrix(nrow = dims[[1]]) |>
    grDevices::as.raster()
}
