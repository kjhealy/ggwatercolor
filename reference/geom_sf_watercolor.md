# Watercolor fills for simple features

`geom_sf_watercolor()` fills simple features as if with a brush. The
paint strays slightly from the edge of each shape, pools unevenly across
it, collects in a darker rim along the edge, and shows a slight pigment
grain. It draws only the paint, so it is usually paired with
[`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)
with `fill = NA` for the outlines.

## Usage

``` r
geom_sf_watercolor(
  mapping = aes(),
  data = NULL,
  stat = "sf",
  position = "identity",
  ...,
  by = c("feature", "fill"),
  blend = c("over", "multiply"),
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
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
)
```

## Arguments

- mapping:

  Set of aesthetic mappings created by
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html). If
  specified and `inherit.aes = TRUE` (the default), it is combined with
  the default mapping at the top level of the plot. You must supply
  `mapping` if there is no plot mapping.

- data:

  The data to be displayed in this layer. There are three options:

  If `NULL`, the default, the data is inherited from the plot data as
  specified in the call to
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

  A `data.frame`, or other object, will override the plot data. All
  objects will be fortified to produce a data frame. See
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for which variables will be created.

  A `function` will be called with a single argument, the plot data. The
  return value must be a `data.frame`, and will be used as the layer
  data. A `function` can be created from a `formula` (e.g.
  `~ head(.x, 10)`).

- stat:

  The statistical transformation to use on the data for this layer. When
  using a `geom_*()` function to construct a layer, the `stat` argument
  can be used to override the default coupling between geoms and stats.
  The `stat` argument accepts the following:

  - A `Stat` ggproto subclass, for example `StatCount`.

  - A string naming the stat. To give the stat as a string, strip the
    function name of the `stat_` prefix. For example, to use
    [`stat_count()`](https://ggplot2.tidyverse.org/reference/geom_bar.html),
    give the stat as `"count"`.

  - For more information and other ways to specify the stat, see the
    [layer
    stat](https://ggplot2.tidyverse.org/reference/layer_stats.html)
    documentation.

- position:

  A position adjustment to use on the data for this layer. This can be
  used in various ways, including to prevent overplotting and improving
  the display. The `position` argument accepts the following:

  - The result of calling a position function, such as
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html).
    This method allows for passing extra arguments to the position.

  - A string naming the position adjustment. To give the position as a
    string, strip the function name of the `position_` prefix. For
    example, to use
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html),
    give the position as `"jitter"`.

  - For more information and other ways to specify the position, see the
    [layer
    position](https://ggplot2.tidyverse.org/reference/layer_positions.html)
    documentation.

- ...:

  Other arguments passed on to
  [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html)'s
  `params` argument. These arguments broadly fall into one of 4
  categories below. Notably, further arguments to the `position`
  argument, or aesthetics that are required can *not* be passed through
  `...`. Unknown arguments that are not part of the 4 categories below
  are ignored.

  - Static aesthetics that are not mapped to a scale, but are at a fixed
    value and apply to the layer as a whole. For example,
    `colour = "red"` or `linewidth = 3`. The geom's documentation has an
    **Aesthetics** section that lists the available options. The
    'required' aesthetics cannot be passed on to the `params`. Please
    note that while passing unmapped aesthetics as vectors is
    technically possible, the order and required length is not
    guaranteed to be parallel to the input data.

  - When constructing a layer using a `stat_*()` function, the `...`
    argument can be used to pass on parameters to the `geom` part of the
    layer. An example of this is
    `stat_density(geom = "area", outline.type = "both")`. The geom's
    documentation lists which parameters it can accept.

  - Inversely, when constructing a layer using a `geom_*()` function,
    the `...` argument can be used to pass on parameters to the `stat`
    part of the layer. An example of this is
    `geom_area(stat = "density", adjust = 0.5)`. The stat's
    documentation lists which parameters it can accept.

  - The `key_glyph` argument of
    [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html) may
    also be passed on through `...`. This can be one of the functions
    described as [key
    glyphs](https://ggplot2.tidyverse.org/reference/draw_key.html), to
    change the display of the layer in the legend.

- by:

  What to paint in one go: `"feature"` for each feature on its own, or
  `"fill"` for features that share a `fill` and `alpha` together.

- blend:

  How to combine paint where painted areas in the layer overlap:
  `"over"` lets later paint cover earlier paint, and `"multiply"`
  darkens the overlap as layered pigment would. See the section on
  blending.

- monochrome:

  If `TRUE`, paint in greys instead of colours. Each colour becomes the
  grey of the same lightness, so mapped fills keep their order from
  light to dark.

- pooling:

  Variation in the opacity of the paint across a shape, where 0 is a
  flat fill.

- pooling_size:

  Approximate size of the variations in opacity, in millimetres.

- rim:

  Extra opacity where pigment collects at the edge of the paint, where 0
  is none.

- rim_width:

  Distance over which the rim fades into the fill, in millimetres.

- wobble:

  How far the edge of the paint strays from the edge of the shape, in
  millimetres. Use 0 to follow the shape exactly.

- wobble_size:

  Approximate size of the strays in the edge, in millimetres.

- granulation:

  Strength of the pigment grain, where 0 is none.

- grain_size:

  Approximate size of the grain, in millimetres.

- dpi:

  Resolution of the paint, in cells per inch.

- seed:

  A single integer that fixes the noise in the paint. If `NULL`, the
  layer chooses a seed at random when you create the layer.

- na.rm:

  If `FALSE`, the default, missing values are removed with a warning. If
  `TRUE`, missing values are silently removed.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes.

  You can also set this to one of "polygon", "line", and "point" to
  override the default legend.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

## Value

A list holding a ggplot2 layer and a default
[`ggplot2::coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
to be added to a plot.

## Details

ggwatercolor computes the paint when the device draws the plot. For this
reason, `pooling_size`, `rim_width`, `wobble`, `wobble_size`, and
`grain_size` are lengths on the page in millimetres. The paint keeps the
same appearance in any map projection, for any area shown, and in a
panel of any size.

With `by = "feature"`, the layer paints every feature separately. Each
feature has its own rim and pooling. Neighbouring features may overlap
slightly or leave slivers of paper between them. With `by = "fill"`, the
layer paints features that share a `fill` and `alpha` as one area, with
no rim along the borders between them.

The result is a raster image. Raise `dpi` for print-quality output, or
lower it to draw faster. For a very large panel, ggwatercolor lowers the
resolution and gives a warning. The `ggwatercolor.max_cells` option sets
the limit, which is 25 million cells by default.

## Blending

`blend = "multiply"` applies to painted areas within one layer. It needs
a graphics device that supports compositing, such as those in ragg or
the Cairo devices. On other devices the layer falls back to `"over"`
with a warning. To blend a watercolor layer with the layers beneath it,
use the ggblend package.

## Aesthetics

`geom_sf_watercolor()` understands the following aesthetics:

- `geometry`. The layer requires this aesthetic and finds it
  automatically in `sf` data.

- `fill`, the colour of the paint.

- `alpha`, the typical opacity of the paint.

## See also

[`geom_sf_wash()`](https://kjhealy.github.io/ggwatercolor/reference/geom_sf_wash.md)
for a wash along the edges of shapes, and
[`geom_polygon_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_polygon_watercolor.md),
[`geom_col_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_col_watercolor.md),
and
[`geom_area_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_area_watercolor.md)
for other kinds of plot.

## Examples

``` r
library(ggplot2)

nc <- sf::st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)
nc <- nc[1:20, ]

ggplot(nc) +
  geom_sf_watercolor(aes(fill = AREA > 0.12), seed = 1) +
  geom_sf(fill = NA) +
  theme_paper_void()


# Paint features that share a fill as one area
ggplot(nc) +
  geom_sf_watercolor(aes(fill = AREA > 0.12), by = "fill", seed = 1) +
  geom_sf(fill = NA) +
  theme_paper_void()
```
