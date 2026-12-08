# Hex logo ----------------------------------------------------------------
#
# Builds man/figures/logo.png. Five trip origins (the rings, read as the
# letter O) send flows into one destination (the letter D). Colours come
# from ekioplot; the wordmark is set in Futura, a macOS system font.
#
# Run from the package root: source("data-raw/hexlogo.R")

library(ggplot2)
library(sf)

# Colours -------------------------------------------------------------------

navy <- "#1E3A5F"
orange <- "#CF7126"
teal <- "#00605E"
gold <- "#D2A745"
red <- "#AF4942"
blue <- "#82B5DA"
cream <- "#F5F0E8"
ink <- "#111111"

# Geometry helpers ----------------------------------------------------------

# Every shape lives in a pointy-top hexagon of circumradius 1.
n_pts <- 120
t_bez <- seq(0, 1, length.out = n_pts)

make_polygon <- function(m) {
  m <- unique(round(m, 10))
  return(st_sfc(st_polygon(list(rbind(m, m[1, ])))))
}

arc_points <- function(x, y, r, from, to) {
  t <- seq(from, to, length.out = n_pts)
  return(cbind(x + r * cos(t), y + r * sin(t)))
}

make_disc <- function(x, y, r) {
  return(make_polygon(arc_points(x, y, r, 0, 2 * pi)[-1, ]))
}

make_ring <- function(x, y, r, w) {
  return(st_difference(make_disc(x, y, r), make_disc(x, y, r - w)))
}

# Letter D with its stem centred on (x, y) and its bowl facing right. The
# counter shares the bowl's centre, so the stroke width `w` is even.
make_d <- function(x, y, r, w) {
  outer <- make_polygon(rbind(
    c(x, y - r),
    arc_points(x + w, y, r, -pi / 2, pi / 2),
    c(x, y + r)
  ))
  counter <- make_polygon(rbind(
    c(x + w, y - r + w),
    arc_points(x + w, y, r - w, -pi / 2, pi / 2),
    c(x + w, y + r - w)
  ))
  return(st_difference(outer, counter))
}

rotate <- function(g, theta, about) {
  m <- matrix(c(cos(theta), -sin(theta), sin(theta), cos(theta)), 2)
  return((g - about) * m + about)
}

make_cubic <- function(p0, c1, c2, p3) {
  coord <- function(i) {
    (1 - t_bez)^3 *
      p0[i] +
      3 * (1 - t_bez)^2 * t_bez * c1[i] +
      3 * (1 - t_bez) * t_bez^2 * c2[i] +
      t_bez^3 * p3[i]
  }
  return(st_sfc(st_linestring(cbind(coord(1), coord(2)))))
}

# Composition ---------------------------------------------------------------

# Origins: position, radius, colour, open ring or closed disc, and how much
# the flow bends into an S-curve.
origins <- data.frame(
  x = c(-0.44, -0.08, 0.24, -0.66, -0.42),
  y = c(0.44, 0.66, 0.56, 0.10, -0.20),
  r = c(0.16, 0.06, 0.10, 0.08, 0.085),
  col = c(cream, red, gold, blue, teal),
  closed = c(FALSE, TRUE, FALSE, TRUE, FALSE),
  wiggle = c(0.12, 0, 0, 0, 0)
)
origins$w <- origins$r * 0.42

# Destination: the D's stem midpoint, size, stroke, and tilt. `dir` points
# into the D; `axis` runs along its stem.
d_ctr <- c(0.24, -0.10)
d_r <- 0.28
d_w <- 0.09
theta <- -35 * pi / 180
dir <- c(cos(theta), sin(theta))
axis <- c(-sin(theta), cos(theta))

# Flows stack along the stem in the order the origins sit around it, so no
# two flows cross.
gap <- 0.03
rel <- sweep(as.matrix(origins[, c("x", "y")]), 2, d_ctr)
ord <- order(rel %*% axis, decreasing = TRUE)
block <- sum(origins$w) + gap * (nrow(origins) - 1)
offset <- numeric(nrow(origins))
offset[ord] <- block /
  2 -
  cumsum(c(0, head(origins$w[ord] + gap, -1))) -
  origins$w[ord] / 2

make_flow <- function(i) {
  o <- origins[i, ]
  # Flows end inside the stem, so the D covers their ends.
  p3 <- d_ctr + offset[i] * axis + dir * d_w / 2
  u <- p3 - c(o$x, o$y)
  u <- u / sqrt(sum(u^2))
  p0 <- c(o$x, o$y) + u * (o$r - o$w / 2)
  len <- sqrt(sum((p3 - p0)^2))
  perp <- c(-u[2], u[1]) * o$wiggle * len
  line <- make_cubic(
    p0,
    p0 + u * len * 0.35 + perp,
    p3 - dir * len * 0.45 - perp,
    p3
  )
  return(st_buffer(line, o$w / 2, endCapStyle = "FLAT"))
}

flows <- st_sf(
  col = origins$col,
  geometry = do.call(c, lapply(seq_len(nrow(origins)), make_flow))
)

make_origin <- function(x, y, r, w, closed) {
  if (closed) {
    return(make_disc(x, y, r))
  }
  return(make_ring(x, y, r, w))
}

rings <- st_sf(
  col = origins$col,
  geometry = do.call(
    c,
    Map(make_origin, origins$x, origins$y, origins$r, origins$w, origins$closed)
  )
)

destination <- rotate(make_d(d_ctr[1], d_ctr[2], d_r, d_w), theta, d_ctr)

hex_angles <- pi / 2 + (0:6) * pi / 3
hex <- data.frame(x = cos(hex_angles), y = sin(hex_angles))

# Plot ----------------------------------------------------------------------

logo <- ggplot() +
  geom_polygon(data = hex, aes(x, y), fill = navy) +
  geom_sf(data = flows, aes(fill = col), color = NA) +
  geom_sf(data = rings, aes(fill = col), color = NA) +
  geom_sf(data = destination, fill = orange, color = NA) +
  annotate(
    "text",
    x = 0,
    y = -0.62,
    label = "odsp",
    family = "Futura",
    color = cream,
    size = 6.5
  ) +
  geom_polygon(data = hex, aes(x, y), fill = NA, color = ink, linewidth = 2.2) +
  scale_fill_identity() +
  coord_sf(
    xlim = c(-0.9, 0.9),
    ylim = c(-1.04, 1.04),
    expand = FALSE,
    datum = NA
  ) +
  theme_void() +
  theme(plot.margin = margin(0, 0, 0, 0))

# Save ----------------------------------------------------------------------

# Same size as a hexSticker sticker.
logo_path <- here::here("man", "figures", "logo.png")
dir.create(dirname(logo_path), showWarnings = FALSE, recursive = TRUE)

ggsave(
  logo_path,
  logo,
  width = 43.9,
  height = 50.8,
  units = "mm",
  dpi = 400,
  bg = "transparent",
  device = ragg::agg_png
)

cli::cli_alert_success("Hex logo saved to {.path {logo_path}}")
