# geom_hachure() validates its arguments

    Code
      geom_hachure(matrix(1:4, nrow = 2))
    Condition
      Error in `geom_hachure()`:
      ! `elevation` must be a <SpatRaster>, not an integer matrix.
      i Use `terra::rast()` to read or convert elevation data.
    Code
      geom_hachure(no_crs)
    Condition
      Error in `st_crs.character()`:
      ! invalid crs: 
    Code
      geom_hachure(small_cone(), colour = c("red", "blue"))
    Condition
      Error in `geom_hachure()`:
      ! `colour` must be a single colour, not a character vector.
    Code
      geom_hachure(small_cone(), linewidth = 1)
    Condition
      Error in `geom_hachure()`:
      ! `linewidth` must be a vector of two numbers, not a number.
    Code
      geom_hachure(small_cone(), separation = 0)
    Condition
      Error in `geom_hachure()`:
      ! `separation` must be greater than 0, not 0.
    Code
      geom_hachure(small_cone(), monochrome = "yes")
    Condition
      Error in `geom_hachure()`:
      ! `monochrome` must be `TRUE` or `FALSE`, not a string.
    Code
      geom_hachure(small_cone(), light = "north")
    Condition
      Error in `geom_hachure()`:
      ! `light` must be a single number, not a string.
    Code
      geom_hachure(small_cone(), mask = "land")
    Condition
      Error in `geom_hachure()`:
      ! `mask` must be an <sf> or <sfc> object, not a string.
    Code
      geom_hachure(small_cone(), clip = "land")
    Condition
      Error in `geom_hachure()`:
      ! `clip` must be an <sf> or <sfc> object, not a string.
    Code
      geom_hachure(small_cone(), exaggeration = "lots")
    Condition
      Error in `geom_hachure()`:
      ! `exaggeration` must be a single number or "auto", not a string.
    Code
      geom_hachure(small_cone(), exaggeration = 0)
    Condition
      Error in `geom_hachure()`:
      ! `exaggeration` must be greater than 0, not 0.
    Code
      geom_hachure(small_cone(), light = 315, light_strength = 2)
    Condition
      Error in `geom_hachure()`:
      ! `light_strength` must be between 0 and 1, not 2.

