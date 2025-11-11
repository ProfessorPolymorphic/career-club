# CAREER Progress Meter Logic
# Functions for calculating meter position based on PI progress

# Define meter parameters
SEGMENTS_TOTAL <- 16
SEGMENTS_PER_COLOR <- 4
COLORS <- c("green", "yellow", "red", "purple")

#' Calculate total weight and meter position for a PI
#' 
#' @param pi_data A data frame or list containing PI progress metrics
#' @param current_date Optional date to check against triggers (defaults to Sys.Date())
#' @return A list with weight, position, and color
calculate_meter_position <- function(pi_data, current_date = Sys.Date()) {
  weight <- 0
  
  # Convert dates if provided as strings
  kickoff_date <- as.Date("2025-12-18")
  getting_started_date <- as.Date("2026-01-09")
  po_meeting_date <- as.Date("2026-03-27")
  project_overview_date <- as.Date("2026-02-27")
  collaborators_date <- as.Date("2026-04-06")
  edu_plan_date <- as.Date("2026-04-24")
  sme_review_date <- as.Date("2026-05-29")
  
  # Missed Kickoff (Date trigger: 12/18/25)
  if (current_date >= kickoff_date) {
    if (pi_data$missed_kickoff && !pi_data$watched_recording) {
      weight <- weight + 4
    }
  }
  
  # Completed Getting Started 1:1 (Date trigger: 1/9/26)
  if (current_date >= getting_started_date) {
    if (!pi_data$completed_getting_started) {
      weight <- weight + 4
    }
  }
  
  # Has NSF home program (Date trigger: 3/27/26)
  if (current_date >= po_meeting_date) {
    if (!pi_data$has_home_program) {
      weight <- weight + 2
    }
  }
  
  # Met with Program Officer (Date trigger: 3/27/26)
  if (current_date >= po_meeting_date) {
    if (!pi_data$met_with_po) {
      weight <- 16  # Move to last purple segment
    }
  }
  
  # Project Overview elements (Date trigger: 2/27/26)
  if (current_date >= project_overview_date) {
    if (!pi_data$project_overview_complete) {
      weight <- weight + 8
    }
  }
  
  # Collaborators on board (Date trigger: 4/6)
  if (current_date >= collaborators_date) {
    if (!pi_data$collaborators_onboard) {
      weight <- weight + 2
    }
  }
  
  # Education Plan new activities (Date trigger: 4/24)
  if (current_date >= edu_plan_date) {
    if (!pi_data$edu_plan_new_activities) {
      weight <- weight + 2
    }
  }
  
  # SME reviewed 2nd draft (Date trigger: 5/29)
  if (current_date >= sme_review_date) {
    if (!pi_data$sme_reviewed_2nd_draft) {
      weight <- weight + 1
    }
  }
  
  # Education Plan rubric score (Date trigger: 4/24)
  if (current_date >= edu_plan_date) {
    if (pi_data$edu_plan_score < 50) {
      weight <- weight + 8
    }
  }
  
  # BI Plan rubric score (Date trigger: 4/24)
  if (current_date >= edu_plan_date) {
    if (pi_data$bi_plan_score < 50) {
      weight <- weight + 4
    } else if (pi_data$bi_plan_score >= 50 && pi_data$bi_plan_score < 75) {
      weight <- weight + 2
    }
  }
  
  # Quantity triggers (always active)
  
  # Workshops missed (every 2 is weight = 1, starting at 2)
  if (pi_data$workshops_missed >= 2) {
    weight <- weight + 1 + (pi_data$workshops_missed - 2)
  }
  
  # Deadlines missed (every 2 is weight = 1, starting at 2)
  if (pi_data$deadlines_missed >= 2) {
    weight <- weight + 1 + (pi_data$deadlines_missed - 2)
  }
  
  # 1:1s missed (every meeting is weight = 2, starting at 1)
  if (pi_data$meetings_missed >= 2) {
    weight <- weight + 2 + ((pi_data$meetings_missed - 2) * 2)
  }
  
  # Rescheduled meetings (every 3 is weight = 1)
  if (pi_data$reschedules >= 3) {
    weight <- weight + floor(pi_data$reschedules / 3)
  }
  
  # Cap at maximum segments
  position <- min(weight, SEGMENTS_TOTAL)
  
  return(list(
    weight = weight,
    position = position,
    color = get_meter_color(position),
    color_name = get_meter_color_name(position)
  ))
}

#' Get meter color based on position
#' 
#' @param position Numeric position (0-16)
#' @return Color code
get_meter_color <- function(position) {
  if (position <= 4) return("#90EE90")  # Light green
  if (position <= 8) return("#FFD700")  # Gold
  if (position <= 12) return("#FF6B6B")  # Light red
  return("#9370DB")  # Medium purple
}

#' Get meter color name based on position
#' 
#' @param position Numeric position (0-16)
#' @return Color name
get_meter_color_name <- function(position) {
  if (position <= 4) return("Green")
  if (position <= 8) return("Yellow")
  if (position <= 12) return("Red")
  return("Purple")
}

#' Create detailed metrics breakdown
#' 
#' @param pi_data PI progress data
#' @param current_date Current date for trigger evaluation
#' @return Data frame with metric details
create_metrics_table <- function(pi_data, current_date = Sys.Date()) {
  
  # Date triggers
  kickoff_active <- current_date >= as.Date("2025-12-18")
  getting_started_active <- current_date >= as.Date("2026-01-09")
  po_meeting_active <- current_date >= as.Date("2026-03-27")
  project_overview_active <- current_date >= as.Date("2026-02-27")
  collaborators_active <- current_date >= as.Date("2026-04-06")
  edu_plan_active <- current_date >= as.Date("2026-04-24")
  sme_review_active <- current_date >= as.Date("2026-05-29")
  
  metrics <- data.frame(
    Criterion = c(
      "Attended Kickoff / Watched Recording",
      "Completed Getting Started 1:1",
      "Has NSF Home Program",
      "Met with Program Officer",
      "Project Overview Complete",
      "Collaborators On Board",
      "Education Plan New Activities",
      "SME Reviewed 2nd Draft",
      "Education Plan Score",
      "BI Plan Score",
      "Workshops Missed",
      "Deadlines Missed",
      "1:1 Meetings Missed",
      "Rescheduled Meetings"
    ),
    Trigger_Date = c(
      "12/18/25",
      "01/09/26",
      "03/27/26",
      "03/27/26",
      "02/27/26",
      "04/06/26",
      "04/24/26",
      "05/29/26",
      "04/24/26",
      "04/24/26",
      "Quantity",
      "Quantity",
      "Quantity",
      "Quantity"
    ),
    Status = c(
      ifelse(!pi_data$missed_kickoff || pi_data$watched_recording, "✓", "✗"),
      ifelse(pi_data$completed_getting_started, "✓", "✗"),
      ifelse(pi_data$has_home_program, "✓", "✗"),
      ifelse(pi_data$met_with_po, "✓", "✗"),
      ifelse(pi_data$project_overview_complete, "✓", "✗"),
      ifelse(pi_data$collaborators_onboard, "✓", "✗"),
      ifelse(pi_data$edu_plan_new_activities, "✓", "✗"),
      ifelse(pi_data$sme_reviewed_2nd_draft, "✓", "✗"),
      paste0(pi_data$edu_plan_score, "%"),
      paste0(pi_data$bi_plan_score, "%"),
      as.character(pi_data$workshops_missed),
      as.character(pi_data$deadlines_missed),
      as.character(pi_data$meetings_missed),
      as.character(pi_data$reschedules)
    ),
    Active = c(
      kickoff_active,
      getting_started_active,
      po_meeting_active,
      po_meeting_active,
      project_overview_active,
      collaborators_active,
      edu_plan_active,
      sme_review_active,
      edu_plan_active,
      edu_plan_active,
      TRUE,
      TRUE,
      TRUE,
      TRUE
    ),
    Weight_Impact = c(
      ifelse(kickoff_active && (pi_data$missed_kickoff && !pi_data$watched_recording), 4, 0),
      ifelse(getting_started_active && !pi_data$completed_getting_started, 4, 0),
      ifelse(po_meeting_active && !pi_data$has_home_program, 2, 0),
      ifelse(po_meeting_active && !pi_data$met_with_po, 16, 0),
      ifelse(project_overview_active && !pi_data$project_overview_complete, 8, 0),
      ifelse(collaborators_active && !pi_data$collaborators_onboard, 2, 0),
      ifelse(edu_plan_active && !pi_data$edu_plan_new_activities, 2, 0),
      ifelse(sme_review_active && !pi_data$sme_reviewed_2nd_draft, 1, 0),
      ifelse(edu_plan_active && pi_data$edu_plan_score < 50, 8, 0),
      ifelse(edu_plan_active, 
             ifelse(pi_data$bi_plan_score < 50, 4, 
                    ifelse(pi_data$bi_plan_score < 75, 2, 0)), 0),
      ifelse(pi_data$workshops_missed >= 2, 1 + (pi_data$workshops_missed - 2), 0),
      ifelse(pi_data$deadlines_missed >= 2, 1 + (pi_data$deadlines_missed - 2), 0),
      ifelse(pi_data$meetings_missed >= 2, 2 + ((pi_data$meetings_missed - 2) * 2), 0),
      ifelse(pi_data$reschedules >= 3, floor(pi_data$reschedules / 3), 0)
    )
  )
  
  return(metrics)
}
