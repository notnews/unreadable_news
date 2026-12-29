# Figure style shared with know_hidden and quota_spending.

accent_color <- "#08519C"
muted_color <- "grey55"

theme_paper <- function() {
  ggplot2::theme_minimal(base_size = 11, base_family = "sans") +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold", hjust = 0),
      plot.caption = ggplot2::element_text(hjust = 0),
      plot.title.position = "plot"
    )
}

save_figure <- function(plot, name, width = 7, height = 4) {
  path <- file.path(figure_dir, paste0(name, ".png"))
  ggplot2::ggsave(path, plot, width = width, height = height, dpi = 180, bg = "white")
  cli::cli_alert_success("Wrote {.file figs/{name}.png}")
}
