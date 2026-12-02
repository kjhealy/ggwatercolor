# Watercolor lines

`geom_line_watercolor()` and `geom_path_watercolor()` paint each line as
one stroke of a brush. The stroke gets wider and narrower along the
line, and narrows at each end. They are the watercolor counterparts of
[`ggplot2::geom_line()`](https://ggplot2.tidyverse.org/reference/geom_path.html)
and
[`ggplot2::geom_path()`](https://ggplot2.tidyverse.org/reference/geom_path.html):
`geom_line_watercolor()` connects the points in order of `x`, and
`geom_path_watercolor()` connects them in the order of the data.

## Usage

``` r
geom_line_watercolor(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  width_variation = 0.35,
  variation_size = 18,
  taper = 4,
  pigment_variation = 0,
  dry_brush = 0,
  monochrome = FALSE,
  rim = 0.3,
  rim_width = 0.3,
  wobble = 0.15,
  wobble_size = 1.2,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  orientation = NA,
  na.rm = FALSE,
  show.legend = NA,
  inherit.aes = TRUE
)

geom_path_watercolor(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  width_variation = 0.35,
  variation_size = 18,
  taper = 4,
  pigment_variation = 0,
  dry_brush = 0,
  monochrome = FALSE,
  rim = 0.3,
  rim_width = 0.3,
  wobble = 0.15,
  wobble_size = 1.2,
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

- width_variation:

  How much the width of the stroke changes along the line, as a
  proportion of `linewidth` between 0 and 1. Use 0 for a constant width.

- variation_size:

  Approximate distance along the line over which the stroke changes, in
  millimetres.

- taper:

  Distance from each end over which the stroke narrows, in millimetres.
  Use 0 for no taper.

- pigment_variation:

  How much the opacity of the paint changes along the line, as a
  proportion of `alpha` between 0 and 1.

- dry_brush:

  Strength of the streaks where the paint is thin, between 0 and 1. It
  has an effect only if `pigment_variation` is above 0.

- monochrome:

  If `TRUE`, paint in greys instead of colours. Each colour becomes the
  grey of the same lightness, so mapped fills keep their order from
  light to dark.

- rim:

  Extra opacity where pigment collects at the edge of the stroke, where
  0 is none.

- rim_width:

  Distance over which the rim fades into the fill, in millimetres.

- wobble:

  How far the edge of the stroke strays from a smooth outline, in
  millimetres.

- wobble_size:

  Approximate size of the strays in the edge, in millimetres.

- granulation:

  Strength of the pigment grain, where 0 is none.

- grain_size:

  Approximate size of the grain, in millimetres.

- dpi:

  Resolution of the paint, in cells per inch.

- seed:

  A single integer that fixes the noise in the strokes. If `NULL`, the
  layer chooses a seed at random when you create the layer.

- orientation:

  The orientation of the layer. The default (`NA`) automatically
  determines the orientation from the aesthetic mapping. In the rare
  event that this fails it can be given explicitly by setting
  `orientation` to either `"x"` or `"y"`. See the *Orientation* section
  for more detail.

- na.rm:

  If `FALSE`, the default, missing values are removed with a warning. If
  `TRUE`, missing values are silently removed.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

## Value

A ggplot2 layer.

## Details

ggwatercolor computes the strokes when the device draws the plot. For
this reason, `variation_size`, `taper`, `rim_width`, `wobble`,
`wobble_size`, and `grain_size` are lengths on the page in millimetres.

By default only the width of a stroke changes along the line.
`pigment_variation` also makes the paint thicker and thinner along the
line, as when a brush runs low on paint. `dry_brush` breaks the thin
passages into fine streaks. Use these two settings with care on a chart.
The changes are random, so a pale passage does not reflect the data.

Each stroke takes about half a second to draw across a full panel, so a
plot with many lines is slow.

## Aesthetics

Both geoms understand the following aesthetics:

- `x` and `y`. The layer requires both.

- `group`, which separates the lines.

- `colour`, the colour of the paint.

- `alpha`, the typical opacity of the paint.

- `linewidth`, the typical width of the stroke in millimetres.

## See also

[`geom_smooth_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_smooth_watercolor.md)
for a smoothed line with a band.

## Examples

``` r
library(ggplot2)

ggplot(economics, aes(date, unemploy)) +
  geom_line_watercolor(seed = 1) +
  theme_paper()


# Paint that thins out along the line, with dry-brush streaks
ggplot(economics, aes(date, unemploy)) +
  geom_line_watercolor(
    linewidth = 2,
    pigment_variation = 0.45,
    dry_brush = 0.8,
    seed = 1
  ) +
  theme_paper()
```
