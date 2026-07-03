library(tidyverse)

# Load the raw data
all_matches <- read_csv("mls_2022_all_matches.csv")
teams <- read_csv("team_lookup.csv")

# Quick check on both
cat("All MLS matches in dataset:", nrow(all_matches), "\n") 
cat("Teams in lookup:", nrow(teams), "\n\n") 

# Peek at the first few rows
print(head(all_matches))
print(head(teams))

# Filter to LAFC matches only
lafc_matches <- all_matches |>
  filter(Home == "LAFC" | Away == "LAFC")

cat("\nLAFC matches found:", nrow(lafc_matches), "\n")

# ==== Transform to LAFC perspective ====

lafc_clean <- lafc_matches |>
  mutate(
    # Parse the date into a proper Date type
    date = mdy(Date),
    
    # Is LAFC the home team?
    lafc_home = (Home == "LAFC"),
    
    # Determine the opponent's code
    opponent_code = if_else(lafc_home, Away, Home),
    
    # Goals from LAFC's perspective
    goals_for = if_else(lafc_home, HG, AG),
    goals_against = if_else(lafc_home, AG, HG),
    
    # xG from LAFC perspective
    xg_for = if_else(lafc_home, HxGt, AxGt),
    xg_against = if_else(lafc_home, AxGt, HxGt),
    
    # Expected points from LAFC's perspective
    xpts_for = if_else(lafc_home, HxPts, AxPts),
    
    # Win/Draw/Loss (treat shootout wins as W)
    outcome = case_when(
      goals_for > goals_against ~ "W",
      goals_for < goals_against ~ "L",
      # MLS Cup Final 2022: LAFC won on penalties (regulation 3-3)
      date == ymd("2022-11-05") ~ "W",
      TRUE ~ "D"
    ),
    
    # Venue label for charts
    venue = if_else(lafc_home, "Home", "Away"),
    
    # Competition: anything Oct 9 2022 or earlier was regular season
    competition = if_else(date <= ymd("2022-10-09"),
                          "Regular Season",
                          "Playoffs"),
    
    # Bale signed July 7, 2022 (registered July 11, debut July 17)
    # Using July 17 as the practical "post-Bale" threshold
    phase = if_else(date < ymd("2022-07-17"),
                    "Pre-Bale",
                    "Post-Bale")
  ) |>
  #Join with the team lookup to get opponent names and final positions
  left_join(teams, by = c("opponent_code" = "team_code")) |>
  rename(
    opponent_name = team_name,
    opponent_position = final_position_2022
  ) |>
  # Sort chronologically and add a match number
  arrange(date) |>
  mutate(match_num = row_number()) |>
  # Keep only the columns we care about
  select(
    match_num, date, competition, phase, venue, opponent_code, opponent_name, opponent_position,
    goals_for, goals_against, xg_for, xg_against, xpts_for,
    outcome
  )

# Show the result
print(head(lafc_clean, 10))
print(tail(lafc_clean, 5))

# Sanity checks
cat("\n=== Sanity checks ===\n")
cat("Total matches:", nrow(lafc_clean), "\n")
cat("Outcomes:\n")
print(table(lafc_clean$outcome))
cat("By competition:\n")
print(table(lafc_clean$competition))
cat("By phase:\n")
print(table(lafc_clean$phase))
cat("By venue:\n")
print(table(lafc_clean$venue))

# Total goals scored
cat("\nTotal goals for:", sum(lafc_clean$goals_for), "\n")
cat("Total goals against:", sum(lafc_clean$goals_against), "\n")
cat("Total xG for (rounded):", round(sum(lafc_clean$xg_for), 1), "\n")
cat("Total xG against (rounded):", round(sum(lafc_clean$xg_against), 1), "\n")

write_csv(lafc_clean, "lafc_2022_clean.csv")
cat("\nSaved: lafc_2022_clean.csv\n")
