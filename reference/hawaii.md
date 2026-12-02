# The main Hawaiian islands

Outlines of the eight main islands of Hawaii, for trying out watercolor
maps.

## Usage

``` r
hawaii
```

## Format

A simple feature collection with 8 rows and 2 columns:

- island:

  Name of the island.

- geometry:

  Outline of the island, as a polygon in longitude and latitude (WGS
  84).

## Source

Natural Earth 1:10m states and provinces,
<https://www.naturalearthdata.com/>. Natural Earth data are in the
public domain.

## Examples

``` r
library(ggplot2)

ggplot(hawaii) +
  geom_sf_watercolor(seed = 1) +
  geom_sf_wash(seed = 1) +
  geom_sf(fill = NA) +
  theme_paper_void()
```
