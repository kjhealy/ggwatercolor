# area and density geoms validate their arguments

    Code
      geom_area_watercolor(blend = "screen")
    Condition
      Error in `geom_area_watercolor()`:
      ! `blend` must be one of "over" or "multiply", not "screen".
    Code
      geom_density_watercolor(grain_size = 0)
    Condition
      Error in `geom_area_watercolor()`:
      ! `grain_size` must be greater than 0, not 0.

