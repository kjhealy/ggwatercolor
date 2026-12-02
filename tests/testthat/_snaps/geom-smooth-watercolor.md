# geom_smooth_watercolor() validates its arguments

    Code
      geom_smooth_watercolor(stroke_alpha = 2)
    Condition
      Error in `geom_smooth_watercolor()`:
      ! `stroke_alpha` must be between 0 and 1, not 2.
    Code
      geom_smooth_watercolor(blend = "screen")
    Condition
      Error in `geom_smooth_watercolor()`:
      ! `blend` must be one of "over" or "multiply", not "screen".

