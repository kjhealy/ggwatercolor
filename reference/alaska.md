# Alaska and its neighbours

Outlines of Alaska and the nearby parts of Canada and Russia, for trying
out watercolor maps of a large area of land. The Aleutian Islands west
of 170 degrees west are left out, because they cross the antimeridian.

## Usage

``` r
alaska
```

## Format

A simple feature collection with 3 rows and 2 columns:

- name:

  Name of the land: `"Alaska"`, `"Canada"`, or `"Russia"`.

- geometry:

  Outline of the land between 170 and 127 degrees west and between 53
  and 72 degrees north, as a multipolygon in longitude and latitude (WGS
  84).

## Source

Natural Earth 1:50m countries, <https://www.naturalearthdata.com/>.
Natural Earth data are in the public domain.

## See also

[`alaska_elevation()`](https://kjhealy.github.io/ggwatercolor/reference/alaska_elevation.md)
for the elevation of the same land.

## Examples

``` r
library(ggplot2)

land <- alaska[alaska$name == "Alaska", ]
neighbours <- alaska[alaska$name != "Alaska", ]

ggplot() +
  geom_sf_wash(data = land, mask = neighbours, seed = 1) +
  geom_sf(data = neighbours, fill = NA, colour = "grey70") +
  geom_sf(data = land, fill = NA) +
  coord_sf(crs = 3338) +
  theme_paper_void()
```
