# capped_dpi() only lowers resolutions that need too many cells

    Code
      capped <- capped_dpi(c(254, 254), dpi = 200, max_cells = 1e+06)
    Condition
      Warning:
      Drawing at 100 dpi instead of 200 dpi to keep the image to a manageable size.
      i Lower `dpi`, or raise the limit with `options(ggwatercolor.max_cells = )`.
      This warning is displayed once every 8 hours.

