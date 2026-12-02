# geom_col_watercolor() validates its arguments

    Code
      geom_col_watercolor(by = "bar")
    Condition
      Error in `geom_col_watercolor()`:
      ! `by` must be one of "feature" or "fill", not "bar".
    Code
      geom_col_watercolor(rim = -1)
    Condition
      Error in `geom_col_watercolor()`:
      ! `rim` must be at least 0, not -1.

