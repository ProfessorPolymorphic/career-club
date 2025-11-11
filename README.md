# CAREER Proposal Progress Meter Dashboard

A data-driven dashboard for tracking Principal Investigator progress through the RFD CAREER Club proposal development process.

## Overview

This dashboard implements a 16-segment progress meter that objectively assesses PI performance across 14 weighted criteria. The system uses both date-triggered and quantity-triggered metrics to provide real-time feedback on proposal development progress.

## Features

- **Four-Page Dashboard Structure:**
  - **Home:** High-level overview of deadlines and scoring rubrics
  - **Cohort Overview:** Compare all PIs with visual gauges and metrics
  - **PI Detail:** Interactive dropdown to deep dive into individual PIs
  - **About:** Technical documentation and system design
- **Interactive PI Selection:** JavaScript-powered dropdown for dynamic PI switching (no server required!)
- **Visual Progress Meters:** Gauge charts showing current position (0-16 segments)
- **Four-Zone Status System:** Color-coded zones (Green/Yellow/Red/Purple) indicate urgency
- **Detailed Metrics Tables:** Complete breakdown of all 14 assessment criteria
- **Rubric Scoring:** Automated calculation based on Education Plan and BI Plan scores
- **Timeline Visualization:** Key deadline tracker with milestone information
- **Personalized Recommendations:** Context-aware suggestions based on PI status
- **Date-Aware Logic:** Criteria only activate after their trigger dates
- **Fully Static:** Deployable as a static website (no server backend needed)

## Requirements

### R Packages

```r
install.packages(c(
  "tidyverse",
  "plotly",
  "DT",
  "knitr",
  "rmarkdown",
  "htmltools"
))
```

### Quarto

Install Quarto from: https://quarto.org/docs/get-started/

## Project Structure

```
career-progress-meter/
├── index.qmd              # Home page - Overview, deadlines, rubrics
├── cohort-overview.qmd    # Cohort comparison page
├── pi-detail.qmd          # Interactive PI detail page (Shiny)
├── about.qmd              # Documentation page
├── _quarto.yml            # Quarto configuration
├── R/
│   ├── meter_logic.R      # Calculation functions
│   └── meter_visual.R     # Visualization functions
├── data/
│   └── sample_pi_data.csv # PI progress data
└── www/
    └── custom.css         # Custom styling
```

## Dashboard Pages

### Home (index.qmd)
Landing page providing:
- High-level overview of the progress meter system
- Timeline of all key program deadlines
- Detailed explanation of Education Plan and BI Plan rubrics
- Quantity-based trigger thresholds
- Navigation to other pages

### Cohort Overview (cohort-overview.qmd)
Comparative view of all PIs:
- Summary statistics by status zone
- Visual progress meters for every PI
- Sortable/filterable comparison table
- Rubric score distributions
- Lists of PIs requiring immediate attention

### PI Detail (pi-detail.qmd)
Interactive deep dive (uses JavaScript):
- Dropdown menu to select any PI
- Individual progress meter
- Detailed metrics breakdown
- Critical deadline tracking
- Rubric scores with thresholds
- Engagement metrics summary  
- Personalized recommendations

### About (about.qmd)
Technical documentation:
- System design and methodology
- Technology stack details
- Usage instructions for RFD partners and PIs
- Troubleshooting guide

## Quick Start

### 1. Open RStudio

Open the `career-progress-meter` folder in RStudio as a project.

### 2. Render the Dashboard

In the RStudio Terminal or R Console:

```r
quarto::quarto_render()
```

This will render all four pages of the dashboard. You can also render individual pages:

```r
quarto::quarto_render("index.qmd")
quarto::quarto_render("cohort-overview.qmd")
quarto::quarto_render("pi-detail.qmd")
```

Or click the "Render" button in RStudio when viewing any .qmd file.

### 3. View the Output

The rendered HTML files will open automatically in your browser. Navigate between pages using the navigation bar at the top. The PI Detail page requires a Shiny server, so it works best when rendered through RStudio.

## Updating PI Data

### CSV Data Format

Edit `data/sample_pi_data.csv` with your PI information. Required columns:

| Column | Type | Description |
|--------|------|-------------|
| `pi_name` | text | Full name of PI |
| `missed_kickoff` | TRUE/FALSE | Did PI miss kickoff meeting? |
| `watched_recording` | TRUE/FALSE | Did PI watch kickoff recording? |
| `completed_getting_started` | TRUE/FALSE | Completed Getting Started 1:1? |
| `has_home_program` | TRUE/FALSE | Identified NSF home program? |
| `met_with_po` | TRUE/FALSE | Met with Program Officer? |
| `project_overview_complete` | TRUE/FALSE | Project Overview includes all required elements? |
| `collaborators_onboard` | TRUE/FALSE | Collaborators verbally committed? |
| `edu_plan_new_activities` | TRUE/FALSE | Education Plan includes new activities? |
| `sme_reviewed_2nd_draft` | TRUE/FALSE | SME reviewed second draft? |
| `edu_plan_score` | 0-100 | Education Plan rubric percentage score |
| `bi_plan_score` | 0-100 | BI Plan rubric percentage score |
| `workshops_missed` | integer | Number of workshops missed |
| `deadlines_missed` | integer | Number of deadlines missed |
| `meetings_missed` | integer | Number of 1:1 meetings missed |
| `reschedules` | integer | Number of times meetings rescheduled |

### Example Row

```csv
Dr. Sarah Johnson,FALSE,TRUE,TRUE,TRUE,TRUE,FALSE,TRUE,TRUE,FALSE,65,70,1,2,0,1
```

## Customization

### Navigate Between PIs

On the PI Detail page, use the dropdown menu at the top to select different PIs. The page will automatically update with that PI's information.

### Adjust Trigger Dates

Edit dates in `R/meter_logic.R`:

```r
kickoff_date <- as.Date("2025-12-18")
getting_started_date <- as.Date("2026-01-09")
# ... etc.
```

### Modify Weights

Adjust weight values in the `calculate_meter_position()` function in `R/meter_logic.R`:

```r
# Example: Change Project Overview weight from 8 to 10
if (!pi_data$project_overview_complete) {
  weight <- weight + 10  # Changed from 8
}
```

### Change Color Scheme

Edit colors in `R/meter_visual.R`:

```r
steps = list(
  list(range = c(0, 4), color = "#90EE90"),    # Green
  list(range = c(4, 8), color = "#FFD700"),    # Yellow
  list(range = c(8, 12), color = "#FF6B6B"),   # Red
  list(range = c(12, 16), color = "#9370DB")   # Purple
)
```

## Understanding the Meter

### Segment Calculation

Each criterion adds segments based on its weight:

- **Position 0-4:** Green zone (on track)
- **Position 5-8:** Yellow zone (needs attention)
- **Position 9-12:** Red zone (serious concerns)
- **Position 13-16:** Purple zone (critical issues)

### Date Triggers

Criteria only activate after their trigger date. For example, the Project Overview criterion (weight = 8) doesn't affect the meter until February 27, 2026.

### Quantity Triggers

Some criteria trigger based on counts:

- **Workshops/Deadlines Missed:** Every 2 = +1 segment
- **1:1 Meetings Missed:** Each = +2 segments  
- **Rescheduled Meetings:** Every 3 = +1 segment

### Critical Milestone

**Missing the Program Officer meeting (March 27, 2026) automatically moves the needle to segment 16** (last purple segment), triggering removal consideration.

## Troubleshooting

### Dashboard Won't Render

1. Check that all required packages are installed
2. Verify Quarto is installed: `quarto check`
3. Check for errors in R Console
4. Ensure CSV file has correct column names

### Data Not Displaying

1. Verify CSV file is in `data/sample_pi_data.csv`
2. Check for missing values in required columns
3. Ensure TRUE/FALSE values are capitalized
4. Verify percentage scores are numbers (not text)

### Gauge Not Showing

1. Check that plotly package is installed
2. Try rendering with `embed-resources: true` in YAML
3. Clear RStudio viewer and re-render

## Future Enhancements

Potential additions:

- Shiny integration for real-time updates
- Historical position tracking with time-series charts
- Email alerts for zone changes
- Automated data import from institutional systems
- Multi-cohort comparison dashboard
- Export to PDF reports

## Support

For questions or issues:

- Check the `about.qmd` page in the rendered dashboard
- Review example PIs in the sample data
- Examine calculation logic in `R/meter_logic.R`

## License

Created by the Institute for Interdisciplinary Data Sciences (IIDS)  
University of Idaho

---

**Version:** 1.0  
**Last Updated:** November 2025
# career-club
