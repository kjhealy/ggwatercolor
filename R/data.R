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

#' Alaska and its neighbours
#'
#' Outlines of Alaska and the nearby parts of Canada and Russia, for trying
#' out watercolor maps of a large area of land. The Aleutian Islands west of
#' 170 degrees west are left out, because they cross the antimeridian.
#'
#' @format A simple feature collection with 3 rows and 2 columns:
#' \describe{
#'   \item{name}{Name of the land: `"Alaska"`, `"Canada"`, or `"Russia"`.}
#'   \item{geometry}{Outline of the land between 170 and 127 degrees west
#'     and between 53 and 72 degrees north, as a multipolygon in longitude
#'     and latitude (WGS 84).}
#' }
#' @source Natural Earth 1:50m countries,
#'   <https://www.naturalearthdata.com/>. Natural Earth data are in the
#'   public domain.
#' @seealso [alaska_elevation()] for the elevation of the same land.
#' @examplesIf rlang::is_installed("sf")
#' library(ggplot2)
#'
#' land <- alaska[alaska$name == "Alaska", ]
#' neighbours <- alaska[alaska$name != "Alaska", ]
#'
#' ggplot() +
#'   geom_sf_wash(data = land, mask = neighbours, seed = 1) +
#'   geom_sf(data = neighbours, fill = NA, colour = "grey70") +
#'   geom_sf(data = land, fill = NA) +
#'   coord_sf(crs = 3338) +
#'   theme_paper_void()
"alaska"

#' Elevation of Alaska and its neighbours
#'
#' `alaska_elevation()` reads a raster of land elevation for the land in
#' [alaska], for trying out [geom_hachure()] on a large area. The terra
#' package cannot store a raster as ordinary package data, so this function
#' reads the raster from a file in the package.
#'
#' @returns A `SpatRaster` with one layer, `elevation`, in metres above sea
#'   level, to the nearest 10 metres. The cells are about 2.5 km across, in
#'   longitude and latitude (WGS 84). Cells in the sea are `NA`.
#' @source Terrain Tiles on the Registry of Open Data on AWS,
#'   <https://registry.opendata.aws/terrain-tiles/>, downloaded with the
#'   elevatr package.
#' @seealso [hawaii_elevation()] for a small area at a finer resolution.
#' @export
#' @examples
#' alaska_elevation()
alaska_elevation <- function() {
  terra::rast(
    system.file("extdata", "alaska-elevation.tif", package = "ggwatercolor")
  )
}
