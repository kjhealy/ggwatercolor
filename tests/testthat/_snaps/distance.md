# distance_field() rejects masks that are not logical matrices

    Code
      distance_field(1:4)
    Condition
      Error in `distance_field()`:
      ! `mask` must be a logical matrix with no missing values.
    Code
      distance_field(matrix(c(TRUE, NA), nrow = 1))
    Condition
      Error in `distance_field()`:
      ! `mask` must be a logical matrix with no missing values.

