# wash_alpha() validates its arguments

    Code
      wash_alpha(1:10, width = 10)
    Condition
      Error in `wash_alpha()`:
      ! `distance` must be a numeric matrix, not an integer vector.
    Code
      wash_alpha(distance, width = 0)
    Condition
      Error in `wash_alpha()`:
      ! `width` must be greater than 0, not 0.
    Code
      wash_alpha(distance, width = 10, alpha = 1.5)
    Condition
      Error in `wash_alpha()`:
      ! `alpha` must be between 0 and 1, not 1.5.
    Code
      wash_alpha(distance, width = 10, roughness = "a")
    Condition
      Error in `wash_alpha()`:
      ! `roughness` must be a single number, not a string.
    Code
      wash_alpha(distance, width = 10, granulation = -1)
    Condition
      Error in `wash_alpha()`:
      ! `granulation` must be at least 0, not -1.

# wash_raster() validates its arguments

    Code
      wash_raster(matrix(0.5), c("red", "blue"))
    Condition
      Error in `wash_raster()`:
      ! `colour` must be a single colour, not a character vector.
    Code
      wash_raster("a", "red")
    Condition
      Error in `wash_raster()`:
      ! `alpha` must be a numeric matrix, not a string.

