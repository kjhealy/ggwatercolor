# blend_grobs() falls back with a warning on other devices

    Code
      blended <- blend_grobs(grobs, "multiply")
    Condition
      Warning:
      The graphics device does not support `blend = "multiply"`.
      i Falling back to `blend = "over"`.
      i Use a device from ragg or a Cairo device for blending.
      This warning is displayed once every 8 hours.

