# Get started with ggwatercolor

ggwatercolor draws ggplot2 maps and charts in the style of watercolor
paint. This article shows the layers in the package and the settings
that change how the paint looks.

``` r

library(ggplot2)
library(ggwatercolor)
```

## Washes and fills

The package has two kinds of paint layer.

- A wash is a band of colour along the edge of a shape. The wash is
  strongest at the edge and fades to nothing.
  [`geom_sf_wash()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_wash.md)
  paints washes.
- A fill covers the inside of a shape with uneven paint.
  [`geom_sf_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_watercolor.md)
  paints fills.

Each layer draws only paint. To draw outlines, add
[`geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) with
`fill = NA`.

``` r

ggplot(hawaii) +
  geom_sf_watercolor(seed = 1929) +
  geom_sf_wash(seed = 1929) +
  geom_sf(fill = NA, colour = "#5E4A36", linewidth = 0.25) +
  theme_paper_void()
```

![Map of the eight main Hawaiian islands on off-white paper, with a
mottled brown fill on the land, thin dark outlines, and a blue wash that
fades away from each coast.](ggwatercolor_files/figure-html/basic-1.png)

The `fill` aesthetic sets the colour of the paint in both layers. The
`alpha` aesthetic sets the opacity.

## Seeds

The paint uses random noise. If you do not set `seed`, each layer picks
a seed when you create the layer. The plot then looks the same each time
you draw it, but a new call gives a different picture. Set `seed` to get
the same picture from the same code.

## Sizes are lengths on the page

ggwatercolor computes the paint when the device draws the plot. The
settings that control size are in millimetres on the page, not in the
units of the data. A wash with `width = 4` reaches about 4 mm from the
coast in any map projection and in a panel of any size.

## Wash settings

`width` sets how far the wash reaches. `roughness` sets how much the
reach changes along the edge. `granulation` sets the strength of the
pigment grain.

``` r

library(patchwork)

maui <- hawaii[hawaii$island %in% c("Maui", "Lanai", "Molokai", "Kahoolawe"), ]

wash_map <- function(title, ...) {
  ggplot(maui) +
    geom_sf_wash(seed = 1, ...) +
    geom_sf(fill = NA, colour = "#5E4A36", linewidth = 0.25) +
    labs(title = title) +
    theme_paper_void(base_size = 9)
}

wash_map("width = 2", width = 2) +
  wash_map("width = 6, roughness = 0", width = 6, roughness = 0) +
  wash_map("width = 6, granulation = 1", width = 6, granulation = 1) +
  plot_annotation(theme = theme_paper_void())
```

![Three maps of the island of Maui and its neighbours. The first has a
narrow blue wash. The second has a wide wash with an even outer edge.
The third has a wide wash with strong visible
grain.](ggwatercolor_files/figure-html/wash-settings-1.png)

`direction` sets the side of the edge that gets the wash. Use `"in"` to
tint the inside of each shape, in the way that old political maps tint
each border.

``` r

ggplot(hawaii) +
  geom_sf_wash(aes(fill = island), direction = "in", width = 3, seed = 1) +
  geom_sf(fill = NA, colour = "#5E4A36", linewidth = 0.25) +
  theme_paper_void() +
  theme(legend.position = "none")
```

![Map of the Hawaiian islands in which each island has a different
colour of wash along the inside of its coast. The middle of each island
is bare paper.](ggwatercolor_files/figure-html/direction-1.png)

## Coasts and land borders

A wash layer cannot tell a coast from a land border. The layer knows
only the shapes, so it paints along every edge of them. On a map of
islands, every edge is a coast and the result is right. On a map of part
of a larger land mass, the wash also follows the land borders, where
there is no water.

This example shows some counties on the coast of North Carolina. (We’re
not masking all the coastal counties in this example.) In the first map
the wash follows the inland borders of the counties. The second map
gives the other counties to the layer as `mask`. The layer paints no
wash on the mask, so the wash stays on the coast.

``` r

nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
on_coast <- nc$NAME %in%
  c(
    "Bertie",
    "Washington",
    "Tyrrell",
    "Dare",
    "Hyde",
    "Carteret",
    "Pamlico",
    "Currituck",
    "Camden",
    "Craven",
    "Pasquotank",
    "Perquimans",
    "Chowan",
    "Beaufort"
  )
coast <- nc[on_coast, ]
inland <- nc[!on_coast, ]

coast_map <- function(title, ...) {
  ggplot() +
    geom_sf_wash(data = coast, seed = 1, ...) +
    geom_sf(data = inland, fill = NA, colour = "grey70", linewidth = 0.2) +
    geom_sf(data = coast, fill = NA, colour = "#5E4A36", linewidth = 0.3) +
    coord_sf(xlim = c(-78.5, -75.4), ylim = c(34.5, 36.3)) +
    labs(title = title) +
    theme_paper_void(base_size = 9)
}

wrap_plots(
  coast_map("No mask"),
  coast_map("mask = inland", mask = inland),
  ncol = 1
) +
  plot_annotation(theme = theme_paper_void())
```

![Two maps of eastern North Carolina with a group of coastal counties
outlined in a dark line. In the first map a blue wash runs all the way
around the group, across the land on its inland side. In the second map
the wash follows only the coast and the
sounds.](ggwatercolor_files/figure-html/wash-mask-1.png)

The mask is an `sf` object of polygons. It does not change the limits of
the plot, and the layer does not draw it.

Borders from different sources seldom match exactly. A mask from a
different source than the shapes can leave narrow gaps between them.
Wash shows in the gaps. For this reason the layer grows the mask by
`mask_tolerance` on every side before it uses the mask. The default is
0.5 millimetres on the page. Set `mask_tolerance = 0` if the borders
match exactly, as they do in this example.

There is a second way to keep the wash on the coast. The layer treats
shapes that share a `fill` as one shape. Give the layer all the land in
view. The borders between the pieces of land then get no wash, and every
coast in view gets one. Use this when the map must tint every coast. Use
`mask` when the map must tint the coast of some shapes only.

## Fill settings

Four settings control the look of a fill.

- `pooling` sets how much the opacity changes across the fill.
- `rim` sets how much extra pigment collects at the edge.
- `wobble` sets how far the edge of the paint moves from the edge of the
  shape.
- `granulation` sets the strength of the pigment grain.

``` r

big_island <- hawaii[hawaii$island == "Hawaii", ]

fill_map <- function(title, ...) {
  ggplot(big_island) +
    geom_sf_watercolor(seed = 1, ...) +
    labs(title = title) +
    theme_paper_void(base_size = 9)
}

fill_map("Flat", pooling = 0, rim = 0, wobble = 0, granulation = 0) +
  fill_map("Default") +
  fill_map("Strong", pooling = 0.6, rim = 0.5, wobble = 0.8) +
  plot_annotation(theme = theme_paper_void())
```

![Three maps of the island of Hawaii painted brown. The first is flat
with a clean edge. The second uses the default settings. The third is
blotchy with a dark rim and a ragged
edge.](ggwatercolor_files/figure-html/fill-settings-1.png)

By default,
[`geom_sf_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_watercolor.md)
paints each feature separately. Use `by = "fill"` to paint all features
of one colour as a single area. See the README for a comparison.

## Charts

Four geoms bring the same fills to ordinary charts.

| Watercolor geom | ggplot2 geom |
|----|----|
| [`geom_col_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_col_watercolor.md) | [`geom_col()`](https://ggplot2.tidyverse.org/reference/geom_bar.html) |
| [`geom_area_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_area_watercolor.md) | [`geom_area()`](https://ggplot2.tidyverse.org/reference/geom_ribbon.html) |
| [`geom_density_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_area_watercolor.md) | [`geom_density()`](https://ggplot2.tidyverse.org/reference/geom_density.html) |
| [`geom_polygon_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_polygon_watercolor.md) | [`geom_polygon()`](https://ggplot2.tidyverse.org/reference/geom_polygon.html) |

These geoms accept the same paint settings as
[`geom_sf_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_watercolor.md).

``` r

ggplot(economics, aes(date, unemploy / 1000)) +
  geom_area_watercolor(seed = 1) +
  labs(x = NULL, y = "Unemployed (millions)") +
  theme_paper()
```

![Area chart of the number of unemployed people in the United States
from 1967 to 2015, painted in mottled brown watercolor with an uneven
edge.](ggwatercolor_files/figure-html/area-1.png)

[`geom_col_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_col_watercolor.md)
uses the values in the data as the heights of the columns. Use
`stat = "count"` to count the rows in each group.

## Points and smooths

[`geom_point_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_point_watercolor.md)
draws each point as a small disc of paint.
[`geom_smooth_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_smooth_watercolor.md)
paints the confidence band of a smooth as a pale wash, and the fitted
line as a brush stroke. These two geoms use the `colour` aesthetic for
the colour of the paint, as
[`geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)
and
[`geom_smooth()`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)
do.

``` r

ggplot(mpg, aes(displ, hwy, colour = drv)) +
  geom_point_watercolor(alpha = 0.3, size = 2.5, seed = 1) +
  geom_smooth_watercolor(method = "lm", formula = y ~ x, seed = 2) +
  scale_colour_manual(values = c("#B9794F", "#4E9DB5", "#D9B25A")) +
  labs(x = "Displacement (litres)", y = "Highway miles per gallon", colour = "Drive") +
  theme_paper()
```

![Scatterplot of engine displacement against highway fuel economy. The
points are small discs of brown, blue, and yellow paint for three drive
types. A painted line with a pale band shows a straight-line fit for
each drive type.](ggwatercolor_files/figure-html/points-1.png)

The layer paints each point separately, which takes about a hundredth of
a second for each point. For thousands of points, use `by = "fill"` to
paint all points of one colour together.

## Lines

[`geom_line_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_line_watercolor.md)
and
[`geom_path_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_line_watercolor.md)
paint each line as one stroke of a brush. The stroke gets wider and
narrower along the line, and narrows at each end. `linewidth` sets the
typical width in millimetres.

``` r

ggplot(economics, aes(date, unemploy / 1000)) +
  geom_line_watercolor(linewidth = 1.6, seed = 1) +
  labs(x = NULL, y = "Unemployed (millions)") +
  theme_paper()
```

![Line chart of the number of unemployed people in the United States
from 1967 to 2015. The line is a blue brush stroke that gets wider and
narrower along its length.](ggwatercolor_files/figure-html/lines-1.png)

Two more settings change the paint along the line. `pigment_variation`
makes the paint thicker and thinner, as when a brush runs low on paint.
`dry_brush` breaks the thin passages into fine streaks. Both settings
are 0 by default. Use them with care on a chart. The changes are random,
so a pale passage does not reflect the data.

## Blending

When painted areas in one layer overlap, later paint covers earlier
paint. Set `blend = "multiply"` to darken the overlap instead, in the
way that layers of pigment do. A lower `alpha` keeps the overlaps easy
to read.

``` r

ggplot(mpg, aes(hwy, fill = drv)) +
  geom_density_watercolor(blend = "multiply", alpha = 0.35, seed = 2) +
  scale_fill_manual(values = c("#B9794F", "#4E9DB5", "#D9B25A")) +
  labs(x = "Highway miles per gallon", y = "Density", fill = "Drive") +
  theme_paper()
```

![Three overlapping density curves of highway fuel economy, painted in
brown, blue, and yellow watercolor. The paint is darker where the curves
overlap.](ggwatercolor_files/figure-html/blend-1.png)

`blend` applies inside one layer. To blend a layer with the layers below
it, use the ggblend package.

## Relief

[`geom_hachure()`](https://kjhealy.github.io/ggwatercolor/reference/geom_hachure.md)
shows the shape of the land with hachures. Hachures are fine ink lines
that run down each slope, as on engraved maps. The lines are heavier
where the ground is steeper. Level ground stays bare.

The layer needs a raster of elevation in metres, as a `SpatRaster` from
the terra package.
[`hawaii_elevation()`](https://kjhealy.github.io/ggwatercolor/reference/hawaii_elevation.md)
reads an example raster for the islands in `hawaii`.

``` r

ggplot(hawaii) +
  geom_hachure(hawaii_elevation(), seed = 1929) +
  geom_sf_wash(seed = 1929) +
  geom_sf(fill = NA, colour = "#7A4A2A", linewidth = 0.25) +
  coord_sf(xlim = c(-158.4, -155.9), ylim = c(20.45, 21.8)) +
  theme_paper_void()
```

![Map of the islands from Oahu to Maui. Fine brown lines run down the
slopes of each island from the high ground to the coast. The lines are
dense and dark on steep mountains and absent on level plains. A blue
wash follows each coast.](ggwatercolor_files/figure-html/hachure-1.png)

Set `monochrome = TRUE` to draw the lines in grey. This example also
gives the wash in grey and sets a grey paper.

``` r

ggplot(hawaii) +
  geom_hachure(hawaii_elevation(), monochrome = TRUE, seed = 1929) +
  geom_sf_wash(monochrome = TRUE, seed = 1929) +
  geom_sf(fill = NA, colour = "grey20", linewidth = 0.25) +
  coord_sf(xlim = c(-158.4, -155.9), ylim = c(20.45, 21.8)) +
  theme_paper_void(paper = "#F5F5F5", ink = "grey20")
```

![Map of the islands from Oahu to Maui in shades of grey on pale grey
paper. Fine dark grey lines run down the slopes of each island. A grey
wash follows each
coast.](ggwatercolor_files/figure-html/hachure-mono-1.png)

Three settings control the look of the lines.

- `separation` sets the distance between lines, in millimetres on the
  page.
- `min_slope` sets the gentlest slope that gets lines, in degrees.
- `linewidth` sets the widths of the lightest and heaviest lines.

Cells of the raster with missing values get no lines. Set the sea to
`NA` to keep the lines on the land. ggwatercolor does not download
elevation data. The elevatr and geodata packages can get elevation data
for most places.

### Masks

[`geom_hachure()`](https://kjhealy.github.io/ggwatercolor/reference/geom_hachure.md)
also has a `mask` argument. The layer draws no lines on the land under
the mask. Use it to show the relief of some land only. For example, a
map of Alaska can mask Canada and Russia. This map shows the relief of
Maui only. The other islands are the mask.

``` r

ggplot(hawaii) +
  geom_hachure(
    hawaii_elevation(),
    mask = hawaii[hawaii$island != "Maui", ],
    seed = 1929
  ) +
  geom_sf_wash(seed = 1929) +
  geom_sf(fill = NA, colour = "#7A4A2A", linewidth = 0.25) +
  coord_sf(xlim = c(-158.4, -155.9), ylim = c(20.45, 21.8)) +
  theme_paper_void()
```

![Map of the islands from Oahu to Maui. Fine brown lines run down the
slopes of Maui. The other islands have outlines and a blue wash along
the coast, but no
lines.](ggwatercolor_files/figure-html/hachure-mask-1.png)

### Illumination

By default the weight of a line shows only the steepness of the ground,
as if the light came from directly above. Set `light` to a compass
bearing to light the land from one side. The lines become thinner on
slopes that face the light and heavier on slopes that face away.
Mapmakers usually put the light in the north-west, at a bearing of 315
degrees.

``` r

ggplot(hawaii) +
  geom_hachure(hawaii_elevation(), light = 315, seed = 1929) +
  geom_sf_wash(seed = 1929) +
  geom_sf(fill = NA, colour = "#7A4A2A", linewidth = 0.25) +
  coord_sf(xlim = c(-158.4, -155.9), ylim = c(20.45, 21.8)) +
  theme_paper_void()
```

![Map of the islands from Oahu to Maui with hachures lit from the
north-west. The lines on the south and east slopes of each mountain are
heavy and dark. The lines on the north and west slopes are thin and
pale.](ggwatercolor_files/figure-html/hachure-light-1.png)

The bearing is in degrees clockwise from north. These maps of Maui put
the light in the north-west, the north-east, the south-east, and the
south-west. The lines are in the same places in each map. Only their
weights change.

``` r

maui <- hawaii[hawaii$island == "Maui", ]
maui_elevation <- terra::crop(
  hawaii_elevation(),
  terra::vect(maui),
  mask = TRUE
)

lit_map <- function(light, light_strength = 0.6, title = NULL) {
  ggplot(maui) +
    geom_hachure(
      maui_elevation,
      light = light,
      light_strength = light_strength,
      seed = 1929
    ) +
    geom_sf(fill = NA, colour = "#7A4A2A", linewidth = 0.25) +
    labs(title = title) +
    theme_paper_void(base_size = 9)
}

wrap_plots(
  lit_map(315, title = "light = 315"),
  lit_map(45, title = "light = 45"),
  lit_map(225, title = "light = 225"),
  lit_map(135, title = "light = 135"),
  ncol = 2
) +
  plot_annotation(theme = theme_paper_void())
```

![Four maps of Maui with hachures, each lit from a different corner. In
each map the heavy, dark lines are on the slopes that face away from the
light, so the dark side of the mountains moves from map to
map.](ggwatercolor_files/figure-html/hachure-bearings-1.png)

`light_strength` sets how much the light changes the weight of the
lines, between 0 and 1. The default is 0.6. A low value keeps most of
the even weight of vertical light. A high value leaves only faint lines
on the lit slopes.

``` r

wrap_plots(
  lit_map(315, 0.3, title = "light_strength = 0.3"),
  lit_map(315, 0.6, title = "light_strength = 0.6"),
  lit_map(315, 0.9, title = "light_strength = 0.9"),
  ncol = 1
) +
  plot_annotation(theme = theme_paper_void())
```

![Three maps of Maui with hachures lit from the north-west, at low,
default, and high strength. The contrast between the pale lit slopes and
the dark shaded slopes grows from the top map to the bottom
map.](ggwatercolor_files/figure-html/hachure-strength-1.png)

Illumination works with `monochrome = TRUE` in the same way.

``` r

ggplot(hawaii) +
  geom_hachure(
    hawaii_elevation(),
    light = 315,
    monochrome = TRUE,
    seed = 1929
  ) +
  geom_sf_wash(monochrome = TRUE, seed = 1929) +
  geom_sf(fill = NA, colour = "grey20", linewidth = 0.25) +
  coord_sf(xlim = c(-158.4, -155.9), ylim = c(20.45, 21.8)) +
  theme_paper_void(paper = "#F5F5F5", ink = "grey20")
```

![Map of the islands from Oahu to Maui in shades of grey, with hachures
lit from the north-west. Heavy dark grey lines mark the south and east
slopes. A grey wash follows each
coast.](ggwatercolor_files/figure-html/hachure-light-mono-1.png)

## Monochrome

Set `monochrome = TRUE` to paint in greys. Each colour becomes the grey
of the same lightness.
[`geom_sf_wash()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_wash.md)
and all the fill geoms accept this argument. Give the argument to each
layer that you want in grey.

This example paints only a wash along each coast. The land stays bare
paper.

``` r

ggplot(hawaii) +
  geom_sf_wash(monochrome = TRUE, seed = 1929) +
  geom_sf(fill = NA, colour = "grey20", linewidth = 0.25) +
  theme_paper_void(paper = "#F5F5F5", ink = "grey20")
```

![Map of the eight main Hawaiian islands in shades of grey on pale grey
paper. Each island is bare paper with a thin dark outline. A grey wash
follows each coast and fades to bare paper a short distance
offshore.](ggwatercolor_files/figure-html/monochrome-1.png)

`monochrome` changes only the paint. The built-in papers have a slight
tint, so the example sets a grey `paper` and a grey `ink`.

## Paper

[`theme_paper()`](https://kjhealy.github.io/ggwatercolor/reference/theme_paper.md)
keeps the axes and a light grid.
[`theme_paper_void()`](https://kjhealy.github.io/ggwatercolor/reference/theme_paper.md)
removes all parts of the plot except the paper, which is useful for
maps.

The `paper` argument sets the colour of the paper. `"neutral"` is the
default. `"warm"` is more yellow. You can also give any colour.

The paper is flat by default. Set `texture` to give the paper a fine
tooth.

``` r

ggplot(mpg, aes(displ, hwy)) +
  geom_point() +
  labs(x = "Displacement (litres)", y = "Highway miles per gallon") +
  theme_paper(paper = "warm", texture = 0.05)
```

![Scatterplot of engine displacement against highway fuel economy on
warm off-white paper with a fine speckled texture across the whole
plot.](ggwatercolor_files/figure-html/paper-1.png)

If you combine plots with patchwork, also give the theme to
`plot_annotation(theme = )`. Otherwise the space between the plots stays
white.

A map has a fixed shape, so the paper does not always fill the image.
[`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html) fills
the remaining space with the colour of the paper. In an R Markdown or
Quarto document, set the background colour of the graphics device to the
colour of the paper. For the ragg device, use the chunk option
`dev.args = list(background = "#F4F3ED")`.

## Resolution and speed

Each paint layer is a raster image. The `dpi` argument sets the
resolution of the image. The default is 300. Use a lower value to draw
faster, or a higher value for print.

For a very large panel, ggwatercolor lowers the resolution and gives a
warning. To change the limit, set the `ggwatercolor.max_cells` option.
