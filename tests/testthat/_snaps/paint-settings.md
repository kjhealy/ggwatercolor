# paint_settings() reports errors from the calling function

    Code
      painter(by = "group")
    Condition
      Error in `painter()`:
      ! `by` must be one of "feature" or "fill", not "group".
    Code
      painter(blend = "screen")
    Condition
      Error in `painter()`:
      ! `blend` must be one of "over" or "multiply", not "screen".
    Code
      painter(monochrome = "yes")
    Condition
      Error in `painter()`:
      ! `monochrome` must be `TRUE` or `FALSE`, not a string.
    Code
      painter(pooling = -1)
    Condition
      Error in `painter()`:
      ! `pooling` must be at least 0, not -1.
    Code
      painter(dpi = 0)
    Condition
      Error in `painter()`:
      ! `dpi` must be greater than 0, not 0.

