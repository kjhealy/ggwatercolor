# element_paper() validates its arguments

    Code
      element_paper(texture = -1)
    Condition
      Error in `element_paper()`:
      ! `texture` must be between 0 and 1, not -1.
    Code
      element_paper(grain_size = 0)
    Condition
      Error in `element_paper()`:
      ! `grain_size` must be greater than 0, not 0.
    Code
      element_paper(seed = "a")
    Condition
      Error in `element_paper()`:
      ! `seed` must be a single number, not a string.

