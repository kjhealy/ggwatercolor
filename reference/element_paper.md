# Theme element for textured paper

`element_paper()` is a rectangle with the fine tooth of watercolor
paper. It can be used wherever a theme takes
[`ggplot2::element_rect()`](https://ggplot2.tidyverse.org/reference/element.html),
and is meant for `plot.background`, where it covers the whole page.
[`theme_paper()`](https://kjhealy.github.io/ggwatercolor/reference/theme_paper.md)
uses it when its `texture` argument is above 0.

## Usage

``` r
element_paper(
  fill = NULL,
  colour = NULL,
  texture = 0.05,
  grain_size = 0.35,
  dpi = 200,
  seed = 1,
  ...
)
```

## Arguments

- fill:

  Colour of the paper.

- colour:

  Colour of the border. Use `NA` for no border.

- texture:

  Strength of the texture, as the largest proportional change in the
  brightness of the paper.

- grain_size:

  Approximate size of the tooth, in millimetres.

- dpi:

  Resolution of the texture, in cells per inch.

- seed:

  A single integer that fixes the pattern of the texture.

- ...:

  Other arguments passed on to
  [`ggplot2::element_rect()`](https://ggplot2.tidyverse.org/reference/element.html).

## Value

A theme element.

## Details

ggwatercolor computes the texture when the device draws the plot, so
`grain_size` is a length on the page. The result is a raster image.

## See also

[`theme_paper()`](https://kjhealy.github.io/ggwatercolor/reference/theme_paper.md)

## Examples

``` r
library(ggplot2)

ggplot(mpg, aes(displ, hwy)) +
  geom_point() +
  theme(
    plot.background = element_paper(fill = "#E8E2D0", texture = 0.1),
    panel.background = element_blank()
  )
```
