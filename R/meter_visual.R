# CAREER Progress Meter Visualizations
# Functions for creating visual representations of the progress meter

library(plotly)

#' Create gauge chart for progress meter
#' 
#' @param position Numeric position on meter (0-16)
#' @param pi_name Name of PI (optional)
#' @return Plotly gauge chart
create_meter_visual <- function(position, pi_name = NULL) {
  
  title_text <- if (!is.null(pi_name)) {
    paste0("Progress Meter: ", pi_name)
  } else {
    "Progress Meter"
  }
  
  fig <- plot_ly(
    type = "indicator",
    mode = "gauge+number",
    value = position,
    title = list(text = title_text, font = list(size = 20)),
    number = list(suffix = " / 16"),
    gauge = list(
      axis = list(
        range = list(0, 16), 
        tickwidth = 1, 
        tickcolor = "darkgray",
        tickmode = "linear",
        tick0 = 0,
        dtick = 2
      ),
      bar = list(color = "black", thickness = 0.3),
      bgcolor = "white",
      borderwidth = 2,
      bordercolor = "gray",
      steps = list(
        list(range = c(0, 4), color = "#90EE90", name = "Green"),
        list(range = c(4, 8), color = "#FFD700", name = "Yellow"),
        list(range = c(8, 12), color = "#FF6B6B", name = "Red"),
        list(range = c(12, 16), color = "#9370DB", name = "Purple")
      ),
      threshold = list(
        line = list(color = "red", width = 4),
        thickness = 0.75,
        value = position
      )
    )
  )
  
  fig <- fig %>%
    layout(
      margin = list(l = 20, r = 20, t = 80, b = 20),
      font = list(family = "Arial", size = 14),
      height = 400
    )
  
  return(fig)
}

#' Create horizontal bar meter (alternative visualization)
#' 
#' @param position Numeric position on meter (0-16)
#' @param pi_name Name of PI (optional)
#' @return Plotly bar chart
create_horizontal_meter <- function(position, pi_name = NULL) {
  
  # Create segment data
  segments <- data.frame(
    segment = 1:16,
    color_group = rep(c("Green", "Yellow", "Red", "Purple"), each = 4),
    filled = 1:16 <= position
  )
  
  segments$color <- ifelse(
    segments$filled,
    c(rep("#90EE90", 4), rep("#FFD700", 4), rep("#FF6B6B", 4), rep("#9370DB", 4)),
    "#E8E8E8"
  )
  
  segments$y_pos <- 1
  
  fig <- plot_ly(data = segments,
                 x = ~segment,
                 y = ~y_pos,
                 type = "bar",
                 marker = list(color = ~color,
                              line = list(color = "gray", width = 1)),
                 text = ~segment,
                 textposition = "inside",
                 hoverinfo = "text",
                 hovertext = ~paste0("Segment ", segment, "<br>",
                                    color_group, " Zone<br>",
                                    ifelse(filled, "Active", "Inactive")),
                 showlegend = FALSE)
  
  title_text <- if (!is.null(pi_name)) {
    paste0("Progress Meter: ", pi_name, " (Position: ", position, "/16)")
  } else {
    paste0("Progress Meter (Position: ", position, "/16)")
  }
  
  fig <- fig %>%
    layout(
      title = list(text = title_text, font = list(size = 18)),
      xaxis = list(
        title = "Segment",
        tickmode = "linear",
        tick0 = 1,
        dtick = 1
      ),
      yaxis = list(
        title = "",
        showticklabels = FALSE,
        range = c(0, 2)
      ),
      height = 300,
      margin = list(l = 50, r = 50, t = 80, b = 50)
    )
  
  return(fig)
}

#' Create color zone legend
#' 
#' @return Data frame with zone information
create_zone_legend <- function() {
  zones <- data.frame(
    Color = c("Green", "Yellow", "Red", "Purple"),
    Segments = c("1-4", "5-8", "9-12", "13-16"),
    Status = c("On Track", "Needs Attention", "Serious Concerns", "Critical Issues"),
    Description = c(
      "PI is meeting expectations and on schedule",
      "Some delays or missing items that need attention",
      "Multiple serious issues requiring immediate action",
      "Critical problems - may result in removal from cohort"
    )
  )
  
  return(zones)
}

#' Create timeline visualization of trigger dates
#' 
#' @return Plotly timeline chart
create_trigger_timeline <- function() {
  
  triggers <- data.frame(
    Event = c(
      "Kickoff",
      "Getting Started 1:1",
      "Project Overview",
      "PO Meeting",
      "Collaborators",
      "Education Plan",
      "SME Review"
    ),
    Date = as.Date(c(
      "2025-12-18",
      "2026-01-09",
      "2026-02-27",
      "2026-03-27",
      "2026-04-06",
      "2026-04-24",
      "2026-05-29"
    )),
    Category = c(
      "Kickoff",
      "Initial",
      "Draft",
      "Critical",
      "Collaboration",
      "Draft",
      "Review"
    )
  )
  
  # Add y position for visualization
  triggers$y_pos <- seq_len(nrow(triggers))
  
  fig <- plot_ly(data = triggers,
                 x = ~Date,
                 y = ~y_pos,
                 type = "scatter",
                 mode = "markers+text",
                 marker = list(size = 15, 
                              color = ~as.numeric(as.factor(Category)),
                              colorscale = "Viridis",
                              showscale = FALSE),
                 text = ~Event,
                 textposition = "right",
                 hoverinfo = "text",
                 hovertext = ~paste0(Event, "<br>", 
                                    format(Date, "%B %d, %Y")))
  
  fig <- fig %>%
    layout(
      title = "Key Deadline Timeline",
      xaxis = list(title = "Date"),
      yaxis = list(
        title = "",
        showticklabels = FALSE,
        range = c(0, nrow(triggers) + 1)
      ),
      height = 400,
      margin = list(l = 50, r = 150, t = 50, b = 50)
    )
  
  return(fig)
}
