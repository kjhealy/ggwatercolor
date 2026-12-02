# paint_alpha() validates its arguments

    Code
      paint_alpha(matrix(1:4, nrow = 2))
    Condition
      Error in `paint_alpha()`:
      ! `mask` must be a logical matrix with no missing values.
    Code
      paint_alpha(block_mask(), alpha = 2)
    Condition
      Error in `paint_alpha()`:
      ! `alpha` must be between 0 and 1, not 2.
    Code
      paint_alpha(block_mask(), wobble = -1)
    Condition
      Error in `paint_alpha()`:
      ! `wobble` must be at least 0, not -1.

