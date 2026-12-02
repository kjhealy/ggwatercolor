#' The main Hawaiian islands
#'
#' Outlines of the eight main islands of Hawaii, for trying out watercolor
#' maps.
#'
#' @format A simple feature collection with 8 rows and 2 columns:
#' \describe{
#'   \item{island}{Name of the island.}
#'   \item{geometry}{Outline of the island, as a polygon in longitude and
#'     latitude (WGS 84).}
#' }
#' @source Natural Earth 1:10m states and provinces,
#'   <https://www.naturalearthdata.com/>. Natural Earth data are in the
#'   public domain.
#' @examplesIf rlang::is_installed("sf")
#' library(ggplot2)
#'
#' ggplot(hawaii) +
#'   geom_sf_watercolor(seed = 1) +
#'   geom_sf_wash(seed = 1) +
#'   geom_sf(fill = NA) +
#'   theme_paper_void()
"hawaii"

#' Elevation of the main Hawaiian islands
#'
#' `hawaii_elevation()` reads a raster of land elevation for the islands in
#' [hawaii], for trying out [geom_hachure()]. The terra package cannot store
#' a raster as ordinary package data, so this function reads the raster from
#' a file in the package.
#'
#' @returns A `SpatRaster` with one layer, `elevation`, in metres above sea
#'   level. The cells are about 550 m across, in longitude and latitude
#'   (WGS 84). Cells in the sea are `NA`.
#' @source Terrain Tiles on the Registry of Open Data on AWS,
#'   <https://registry.opendata.aws/terrain-tiles/>, downloaded with the
#'   elevatr package. The tiles for Hawaii come from public-domain data of
#'   the United States Geological Survey.
#' @export
#' @examples
#' hawaii_elevation()
hawaii_elevation <- function() {
  terra::rast(
    system.file("extdata", "hawaii-elevation.tif", package = "ggwatercolor")
  )
}
