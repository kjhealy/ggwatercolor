# Watercolor smooths

`geom_smooth_watercolor()` adds a smoothed line to a plot, as
[`ggplot2::geom_smooth()`](https://ggplot2.tidyverse.org/reference/geom_smooth.html)
does. It paints the confidence band as a pale wash and the fitted line
as a brush stroke over the band.

## Usage

``` r
geom_smooth_watercolor(
  mapping = NULL,
  data = NULL,
  stat = "smooth",
  position = "identity",
  ...,
  method = NULL,
  formula = NULL,
  se = TRUE,
  stroke_alpha = 0.7,
  blend = c("over", "multiply"),
  monochrome = FALSE,
  pooling = 0.25,
  pooling_size = 12,
  rim = 0.1,
  rim_width = 0.5,
  wobble = 0.25,
  wobble_size = 2.5,
  granulation = 0.35,
  grain_size = 0.25,
  dpi = 300,
  seed = NULL,
  orientation = NA,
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

- method:

  Smoothing method (function) to use, accepts either `NULL` or a
  character vector, e.g. `"lm"`, `"glm"`, `"gam"`, `"loess"` or a
  function, e.g. [`MASS::rlm`](https://rdrr.io/pkg/MASS/man/rlm.html) or
  [`mgcv::gam`](https://rdrr.io/pkg/mgcv/man/gam.html),
  [`stats::lm`](https://rdrr.io/r/stats/lm.html), or
  [`stats::loess`](https://rdrr.io/r/stats/loess.html). `"auto"` is also
  accepted for backwards compatibility. It is equivalent to `NULL`.

  For `method = NULL` the smoothing method is chosen based on the size
  of the largest group (across all panels).
  [`stats::loess()`](https://rdrr.io/r/stats/loess.html) is used for
  less than 1,000 observations; otherwise
  [`mgcv::gam()`](https://rdrr.io/pkg/mgcv/man/gam.html) is used with
  `formula = y ~ s(x, bs = "cs")` with `method = "REML"`. Somewhat
  anecdotally, `loess` gives a better appearance, but is \\O(N^{2})\\ in
  memory, so does not work for larger datasets.

  If you have fewer than 1,000 observations but want to use the same
  `gam()` model that `method = NULL` would use, then set
  `method = "gam", formula = y ~ s(x, bs = "cs")`.

- formula:

  Formula to use in smoothing function, eg. `y ~ x`, `y ~ poly(x, 2)`,
  `y ~ log(x)`. `NULL` by default, in which case `method = NULL` implies
  `formula = y ~ x` when there are fewer than 1,000 observations and
  `formula = y ~ s(x, bs = "cs")` otherwise.

- se:

  Display confidence band around smooth? (`TRUE` by default, see `level`
  to control.)

- stroke_alpha:

  Typical opacity of the stroke.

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

ggwatercolor computes the paint when the device draws the plot. For this
reason, `pooling_size`, `rim_width`, `wobble`, `wobble_size`, and
`grain_size` are lengths on the page in millimetres.

The paint settings apply to the band. The stroke uses settings at a
smaller scale that suit a narrow line, with the same grain as the band.

## Aesthetics

`geom_smooth_watercolor()` understands the following aesthetics:

- `x` and `y`. The layer requires both.

- `group`, which separates the lines.

- `colour`, the colour of the stroke.

- `fill`, the colour of the band. By default the band has the colour of
  the stroke.

- `alpha`, the typical opacity of the band.

- `linewidth`, the width of the stroke in millimetres.

## See also

[`geom_point_watercolor()`](https://kjhealy.github.io/ggwatercolor/reference/geom_point_watercolor.md)
for the points.

## Examples

``` r
library(ggplot2)

ggplot(mpg, aes(displ, hwy)) +
  geom_point_watercolor(alpha = 0.3, seed = 1) +
  geom_smooth_watercolor(method = "loess", formula = y ~ x, seed = 1) +
  theme_paper()


# A straight line for each group, without a band
ggplot(mpg, aes(displ, hwy, colour = drv)) +
  geom_smooth_watercolor(method = "lm", formula = y ~ x, se = FALSE, seed = 1) +
  theme_paper()
```
