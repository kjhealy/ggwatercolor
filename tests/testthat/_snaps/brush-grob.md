# brush_settings() reports errors from the calling function

    Code
      painter(width_variation = 2)
    Condition
      Error in `painter()`:
      ! `width_variation` must be between 0 and 1, not 2.
    Code
      painter(taper = -1)
    Condition
      Error in `painter()`:
      ! `taper` must be at least 0, not -1.
    Code
      painter(dry_brush = "lots")
    Condition
      Error in `painter()`:
      ! `dry_brush` must be a single number, not a string.
    Code
      painter(monochrome = 1)
    Condition
      Error in `painter()`:
      ! `monochrome` must be `TRUE` or `FALSE`, not a number.

