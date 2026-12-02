# geom_point_watercolor() validates its arguments

    Code
      geom_point_watercolor(by = "point")
    Condition
      Error in `geom_point_watercolor()`:
      ! `by` must be one of "feature" or "fill", not "point".
    Code
      geom_point_watercolor(rim = -1)
    Condition
      Error in `geom_point_watercolor()`:
      ! `rim` must be at least 0, not -1.

