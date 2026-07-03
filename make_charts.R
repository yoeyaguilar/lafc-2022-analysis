library(tidyverse)

# Load the cleaned LAFC data we built in explore_data.R
df <- read_csv("lafc_2022_clean.csv")

cat("Loaded", nrow(df), "LAFC matches\n")

# ==== Chart 1: Anatomy of the Championship Run ====

# Define LAFC's identity colors
LAFC_GOLD <- "#C8A15C"
LAFC_RED <- "#E31837"
LAFC_BLACK <- "#000000"

# Outcome colors
OUTCOME_COLORS <- c(
  "W" = "#C8A15C", # gold for wins
  "D" = "#888888", # gray for draws
  "L" = "#E31837"  # red for losses
)

# Pre-Bale phase ends at the start of post-Bale
bale_date <- ymd("2022-07-17")

# Regular season ends here
playoffs_start <- ymd("2022-10-15")

# The chart
chart1 <- ggplot(df,aes(x = match_num, y = 1, fill = outcome)) +
   
  # Background bands for the three phases
  annotate("rect",
    xmin = 0.5, xmax = max(df$match_num[df$phase == "Pre-Bale"]) + 0.5,
    ymin = 0.5, ymax = 1.5,
    fill = "#0a0a0a", alpha = 0.6
  ) + 
  annotate("rect",
    xmin = max(df$match_num[df$phase == "Pre-Bale"]) + 0.5,
    xmax = max(df$match_num[df$competition == "Regular Season"]) + 0.5,
    ymin = 0.5, ymax = 1.5,
    fill = "#1a1a1a", alpha = 0.6
  ) +
  annotate("rect",
    xmin = max(df$match_num[df$competition == "Regular Season"]) + 0.5,
    xmax = max(df$match_num) + 0.5,
    ymin = 0.5, ymax = 1.5,
    fill = "#2a1a1a", alpha = 0.8
  ) + 
  
  # The actual match tiles
  geom_tile(width = 0.9, height = 0.8, color = "#000000", linewidth = 0.5) +
  
  # Phase labels at the top
  annotate("text", x = mean(df$match_num[df$phase == "Pre-Bale"]),
    y = 1.65, label = "PRE-BALE",
    color = "#888888", size = 3, fontface = "bold") +
  annotate("text",
    x = mean(df$match_num[df$phase == "Post-Bale" & df$competition == "Regular Season"]),
    y = 1.65, label = "POST-BALE",
    color = "#C8A15C", size = 3, fontface = "bold") +
  annotate("text",
    x = mean(df$match_num[df$competition == "Playoffs"]),
    y = 1.65, label = "PLAYOFFS",
    color = "#E31837", size = 3, fontface = "bold") +
  
  # Match outcome colors
  scale_fill_manual(values = OUTCOME_COLORS, name = "Result") +
  
  # Custom x-axis: show match numbers at intervals
  scale_x_continuous(breaks = c(1, 5, 10, 15, 20, 25, 30, 34, 37),
                     expand = c(0.01, 0.01)) +
  scale_y_continuous(limits = c(0.2, 1.9), expand = c(0, 0)) +
  
  labs(
    title = "Anatomy of a Championship Run: 37 Matches, One Trophy",
    subtitle = "LAFC's 2022 season — every match, colored by outcome",
    x = "Match number (chronological)",
    y = NULL,
    caption = "Source: American Soccer Analysis"
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#000000", color = NA),
    panel.background = element_rect(fill = "#000000", color = NA),
    panel.grid = element_blank(),
    plot.title = element_text(color = "#FFFFFF", face = "bold", size = 14),
    plot.subtitle = element_text(color = "#C8A15C", size = 11),
    plot.caption = element_text(color = "#888888", size = 9),
    axis.text.x = element_text(color = "#C8A15C"),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),
    axis.title = element_text(color = "#C8A15C"),
    legend.text = element_text(color = "#C8A15C"),
    legend.title = element_text(color = "#FFFFFF"),
    legend.position = "top",
    legend.background = element_rect(fill = "#000000", color = NA)
  )

print(chart1)

ggsave("chart1_championship_timeline.png", chart1,
       width = 12, height = 3.5, dpi = 150,
       bg = "#000000")

cat("Saved: chart1_championship_timeline.png\n")

# ===== Chart 2: xG vs Actual Goals =====

# Calculate the diagonal reference line range
max_value <- max(c(df$xg_for, df$goals_for))

chart2 <- ggplot(df, aes(x = xg_for, y = goals_for, color = outcome)) +
  
  # Diagonal reference line (y = x means "scored exactly as expected")
  geom_abline(slope = 1, intercept = 0,
              color = "#444444", linetype = "dashed", linewidth = 0.5) +
  
  # The match dots
  geom_point(size = 4, alpha = 0.8) +
  
  # Color scheme matching Chart 1
  scale_color_manual(values = OUTCOME_COLORS, name = "Result") +
  
  # Annotation regions
  annotate("text", x = 0.5, y = 4.3,
           label = "OVERPERFORMED\n(scored more than xG suggests)",
           color = "#888888", size = 3, hjust = 0, fontface = "italic", lineheight = 0.9) +
  annotate("text", x = 3.8, y = 0.5,
           label = "UNDERPERFORMED\n(wasted chances)",
           color = "#888888", size = 3, hjust = 1, fontface = "italic", lineheight = 0.9) +
  
  # Axes
  scale_x_continuous(breaks = seq(0, 5, by = 0.5)) +
  scale_y_continuous(breaks = seq(0, 5, by = 1), limits = c(-0.2, max_value + 0.5)) +
  
  labs(
    title = "Clinical or Lucky? LAFC's xG vs Actual Goals",
    subtitle = "Each dot is one match. Above the line = scored more than chances suggest. Below = wasted chances.",
    x = "Expected goals (xG)",
    y = "Actual goals scored",
    caption = "Source: American Soccer Analysis"
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#000000", color = NA),
    panel.background = element_rect(fill = "#111111", color = NA),
    panel.grid.major = element_line(color = "#222222", linewidth = 0.3),
    panel.grid.minor = element_blank(),
    plot.title = element_text(color = "#FFFFFF", face = "bold", size = 14),
    plot.subtitle = element_text(color = "#C8A15C", size = 11),
    plot.caption = element_text(color = "#888888", size = 9),
    axis.text = element_text(color = "#C8A15C"),
    axis.title = element_text(color = "#C8A15C"),
    legend.text = element_text(color = "#C8A15C"),
    legend.title = element_text(color = "#FFFFFF"),
    legend.position = "right",
    legend.background = element_rect(fill = "#000000", color = NA)
  )

print(chart2)

ggsave("chart2_xg_vs_goals.png", chart2,
       width = 10, height = 7, dpi = 150,
       bg = "#000000")

cat("Saved: chart2_xg_vs_goals.png\n")

# ===== Chart 3: Home vs Away Performance =====

# Summary stats by venue
home_away_summary <- df |>
  group_by(venue) |>
  summarise(
    matches = n(),
    wins = sum(outcome == "W"),
    draws = sum(outcome == "D"),
    losses = sum(outcome == "L"),
    avg_goals_for = mean(goals_for),
    avg_goals_against = mean(goals_against),
    avg_xg_for = mean(xg_for),
    avg_xg_against = mean(xg_against),
    .groups = "drop"
  )

print(home_away_summary)

# Reshape for plotting: one row per venue-metric combo
home_away_long <- home_away_summary |>
  select(venue, avg_goals_for, avg_goals_against, avg_xg_for, avg_xg_against) |>
  pivot_longer(
    cols = -venue,
    names_to = "metric",
    values_to = "value"
  ) |>
  mutate(
    # Pretty labels for the chart
    metric = case_when(
      metric == "avg_goals_for" ~ "Goals Scored",
      metric == "avg_goals_against" ~ "Goals Conceded",
      metric == "avg_xg_for" ~ "xG Created",
      metric == "avg_xg_against" ~ "xG Conceded"
    ),
    # Order matters for chart
    metric = factor(metric, levels = c("Goals Scored", "xG Created",
                                       "Goals Conceded", "xG Conceded"))
  )

chart3 <- ggplot(home_away_long, aes(x = metric, y = value, fill = venue)) +
  geom_col(position = "dodge", width = 0.7) +
  
  # Show values on top of bars
  geom_text(aes(label = sprintf("%.2f", value)),
            position = position_dodge(width = 0.7),
            vjust = -0.5, color = "#FFFFFF", size = 3.2, fontface = "bold") +
  
  scale_fill_manual(values = c("Home" = "#C8A15C", "Away" = "#E31837")) +
  
  labs(
    title = "Home Field Advantage: 20 Matches at the Banc vs. 17 on the Road",
    subtitle = "Average per-match values for goals and xG, both ways",
    x = NULL,
    y = "Average per match",
    fill = "Venue",
    caption = "Source: American Soccer Analysis"
  ) +
  
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  
  theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#000000", color = NA),
    panel.background = element_rect(fill = "#111111", color = NA),
    panel.grid.major.y = element_line(color = "#222222", linewidth = 0.3),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(color = "#FFFFFF", face = "bold", size = 14),
    plot.subtitle = element_text(color = "#C8A15C", size = 11),
    plot.caption = element_text(color = "#888888", size = 9),
    axis.text = element_text(color = "#C8A15C"),
    axis.title = element_text(color = "#C8A15C"),
    legend.text = element_text(color = "#C8A15C"),
    legend.title = element_text(color = "#FFFFFF"),
    legend.position = "top",
    legend.background = element_rect(fill = "#000000", color = NA)
  )

print(chart3)

ggsave("chart3_home_vs_away.png", chart3,
       width = 10, height = 6, dpi = 150,
       bg = "#000000")

cat("Saved: chart3_home_vs_away.png\n")

# ===== Chart 4: Opponent Quality vs LAFC's Performance =====

# Filter to regular season only (playoffs are unique opponents we don't want diluting the trend)
chart4_data <- df |>
  filter(competition == "Regular Season")

# We'll plot: opponent's final standings position vs LAFC's xG differential in that match
chart4_data <- chart4_data |>
  mutate(xg_diff = xg_for - xg_against)

chart4 <- ggplot(chart4_data, aes(x = opponent_position, y = xg_diff, color = outcome)) +
  
  # Reference line at 0 (where LAFC and opponent had equal xG)
  geom_hline(yintercept = 0, color = "#444444", linetype = "dashed", linewidth = 0.5) +
  
  # Trend line showing the relationship
  geom_smooth(method = "lm", se = TRUE,
              color = "#C8A15C", fill = "#C8A15C",
              alpha = 0.15, linewidth = 0.7,
              aes(group = 1)) +  # group = 1 forces one trend line for all data
  
  # Match dots
  geom_point(size = 4, alpha = 0.8) +
  
  scale_color_manual(values = OUTCOME_COLORS, name = "Result") +
  
  # X-axis: opponent positions (lower = better team)
  scale_x_reverse(breaks = c(1, 5, 10, 15, 20, 25, 28),
                  labels = c("1st\n(best)", "5th", "10th", "15th", "20th", "25th", "28th\n(worst)")) +
  
  # Annotations
  annotate("text", x = 24, y = 3.2,
           label = "LAFC dominated chance creation",
           color = "#888888", size = 3, fontface = "italic", hjust = 0) +
  annotate("text", x = 24, y = -2.5,
           label = "Opponent dominated",
           color = "#888888", size = 3, fontface = "italic", hjust = 0) +
  
  labs(
    title = "Did LAFC Feast on Weak Teams? Opponent Quality vs xG Differential",
    subtitle = "Each dot is a regular-season match. Trend line shows how dominance scales with opponent quality.",
    x = "Opponent's final 2022 standings position",
    y = "LAFC's xG advantage in match (LAFC xG − Opp xG)",
    caption = "Source: American Soccer Analysis"
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    plot.background = element_rect(fill = "#000000", color = NA),
    panel.background = element_rect(fill = "#111111", color = NA),
    panel.grid.major = element_line(color = "#222222", linewidth = 0.3),
    panel.grid.minor = element_blank(),
    plot.title = element_text(color = "#FFFFFF", face = "bold", size = 14),
    plot.subtitle = element_text(color = "#C8A15C", size = 11),
    plot.caption = element_text(color = "#888888", size = 9),
    axis.text = element_text(color = "#C8A15C"),
    axis.title = element_text(color = "#C8A15C"),
    legend.text = element_text(color = "#C8A15C"),
    legend.title = element_text(color = "#FFFFFF"),
    legend.position = "right",
    legend.background = element_rect(fill = "#000000", color = NA)
  )

print(chart4)

ggsave("chart4_opponent_quality.png", chart4,
       width = 10, height = 7, dpi = 150,
       bg = "#000000")

cat("Saved: chart4_opponent_quality.png\n")