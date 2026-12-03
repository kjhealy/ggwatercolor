# geom_sf_wash() needs coord_sf()

    Code
      ggplot2::layer_grob(p)
    Condition
      Error in `draw_panel()`:
      ! `geom_sf_wash()` can only be used with `coord_sf()`.

# geom_sf_wash() validates its arguments

    Code
      geom_sf_wash(direction = "sideways")
    Condition
      Error in `geom_sf_wash()`:
      ! `direction` must be one of "out", "in", or "both", not "sideways".
    Code
      geom_sf_wash(width = -1)
    Condition
      Error in `geom_sf_wash()`:
      ! `width` must be greater than 0, not -1.
    Code
      geom_sf_wash(monochrome = 1)
    Condition
      Error in `geom_sf_wash()`:
      ! `monochrome` must be `TRUE` or `FALSE`, not a number.
    Code
      geom_sf_wash(roughness = 2)
    Condition
      Error in `geom_sf_wash()`:
      ! `roughness` must be between 0 and 1, not 2.
    Code
      geom_sf_wash(seed = "a")
    Condition
      Error in `geom_sf_wash()`:
      ! `seed` must be a single number, not a string.
    Code
      geom_sf_wash(mask = "land")
    Condition
      Error in `geom_sf_wash()`:
      ! `mask` must be an <sf> or <sfc> object, not a string.
    Code
      geom_sf_wash(mask_tolerance = -1)
    Condition
      Error in `geom_sf_wash()`:
      ! `mask_tolerance` must be at least 0, not -1.

