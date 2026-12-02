# geom_sf_watercolor() needs coord_sf()

    Code
      ggplot2::layer_grob(p)
    Condition
      Error in `draw_panel()`:
      ! `geom_sf_watercolor()` can only be used with `coord_sf()`.

# geom_sf_watercolor() validates its arguments

    Code
      geom_sf_watercolor(by = "group")
    Condition
      Error in `geom_sf_watercolor()`:
      ! `by` must be one of "feature" or "fill", not "group".
    Code
      geom_sf_watercolor(blend = "screen")
    Condition
      Error in `geom_sf_watercolor()`:
      ! `blend` must be one of "over" or "multiply", not "screen".
    Code
      geom_sf_watercolor(wobble = -1)
    Condition
      Error in `geom_sf_watercolor()`:
      ! `wobble` must be at least 0, not -1.
    Code
      geom_sf_watercolor(rim_width = 0)
    Condition
      Error in `geom_sf_watercolor()`:
      ! `rim_width` must be greater than 0, not 0.
    Code
      geom_sf_watercolor(seed = "a")
    Condition
      Error in `geom_sf_watercolor()`:
      ! `seed` must be a single number, not a string.

