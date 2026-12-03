# Alaska and the nearby parts of Canada and Russia, from Natural Earth 1:50m
# countries (public domain). Requires rnaturalearth and rnaturalearthdata.
suppressPackageStartupMessages({
  library(dplyr)
  library(sf)
  library(rnaturalearth)
})
sf_use_s2(FALSE)

# The Aleutian Islands west of 170 W cross the antimeridian. They are left
# out so that the data plot simply in any projection.
view <- st_bbox(c(xmin = -170, ymin = 53, xmax = -127, ymax = 72), crs = 4326)

countries <- ne_countries(
  scale = 50,
  country = c("United States of America", "Canada", "Russia"),
  returnclass = "sf"
)

alaska <- countries |>
  select(admin, geometry) |>
  st_make_valid() |>
  st_crop(view) |>
  mutate(
    name = if_else(admin == "United States of America", "Alaska", admin)
  ) |>
  group_by(name) |>
  summarise(geometry = st_union(geometry), .groups = "drop") |>
  st_cast("MULTIPOLYGON") |>
  arrange(name)

stopifnot(identical(alaska$name, c("Alaska", "Canada", "Russia")))

usethis::use_data(alaska, overwrite = TRUE)
