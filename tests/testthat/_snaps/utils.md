# check_mask() rejects masks that it cannot use

    Code
      check_mask(1:3, arg = "mask")
    Condition
      Error:
      ! `mask` must be an <sf> or <sfc> object, not an integer vector.
    Code
      check_mask(no_crs, arg = "mask")
    Condition
      Error:
      ! `mask` must have a coordinate reference system.
    Code
      check_mask(points, arg = "mask")
    Condition
      Error:
      ! `mask` must hold only polygons.

