# line geoms validate their arguments

    Code
      geom_line_watercolor(width_variation = -1)
    Condition
      Error in `geom_line_watercolor()`:
      ! `width_variation` must be between 0 and 1, not -1.
    Code
      geom_path_watercolor(pigment_variation = 3)
    Condition
      Error in `geom_path_watercolor()`:
      ! `pigment_variation` must be between 0 and 1, not 3.

