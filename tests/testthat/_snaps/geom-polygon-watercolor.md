# geom_polygon_watercolor() validates its arguments

    Code
      geom_polygon_watercolor(by = "group")
    Condition
      Error in `geom_polygon_watercolor()`:
      ! `by` must be one of "feature" or "fill", not "group".
    Code
      geom_polygon_watercolor(blend = "screen")
    Condition
      Error in `geom_polygon_watercolor()`:
      ! `blend` must be one of "over" or "multiply", not "screen".
    Code
      geom_polygon_watercolor(wobble = -1)
    Condition
      Error in `geom_polygon_watercolor()`:
      ! `wobble` must be at least 0, not -1.

