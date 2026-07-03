# Anatomy of a Championship: LAFC's 2022 Season in xG

An R-based analysis of Los Angeles FC's historic 2022 MLS season, when they won both the Supporters' Shield and the MLS Cup. Uses xG (expected goals) data from American Soccer Analysis to look past the box scores at what actually happened.

## What's in here

- **`explore_data.R`** — Loads the raw MLS 2022 match dataset, filters to LAFC's 37 matches, and transforms every row from LAFC's perspective (goals for/against, xG for/against, home/away, W/D/L outcome).
- **`make_charts.R`** — Builds four themed visualizations: a match-by-match season timeline, an xG-vs-actual-goals scatter, home vs. away comparison bars, and an opponent-quality scatter with a regression trend.
- **`team_lookup.csv`** — Maps MLS team codes (LAFC, PHI, MTL, etc.) to full team names and their final 2022 standings positions.

## Findings

1. **Bale wasn't the difference.** LAFC was already dominant before his July signing — the timeline shows losses clustered in brief slumps rather than distributed across the pre/post-Bale halves.
2. **They were clinical, not just prolific.** LAFC scored 73 goals against 67.5 xG — meaning they converted chances at above-expected rates, especially in wins.
3. **Home was a fortress.** They averaged +1.40 goal differential per match at home vs. +0.24 on the road. Winning the Supporters' Shield secured home-field advantage throughout the playoffs — the trophy was structural, not just symbolic.
4. **They were consistent against everyone.** A regression of xG differential against opponent standings position produced a nearly flat line — LAFC's dominance wasn't padded by weak opposition.

Full writeup with charts on my [Projects page](https://www.yoeyaguilar.com/projects.html).

## How to run it

You'll need R (4.0+) and the tidyverse:

​```r
install.packages("tidyverse")
​```

Then download the 2022 MLS match dataset from American Soccer Analysis and save it as `mls_2022_all_matches.csv` in this folder:

[American Soccer Analysis interactive game-by-game xG table](https://www.americansocceranalysis.com/interactivegamebygame)

Then in RStudio:

​```r
source("explore_data.R")   # transforms raw data to LAFC-perspective CSV
source("make_charts.R")    # generates the four PNG charts
​```

## Data source

xG data from [American Soccer Analysis](https://www.americansocceranalysis.com/). Their public game-by-game table is the best free source for MLS advanced stats.

## About me

I'm Joe — a Data Science BS graduate (summa cum laude, University of Phoenix) starting a Master of Computer Science in Data Science at the University of Illinois Urbana-Champaign in Fall 2026. More projects at [yoeyaguilar.com](https://www.yoeyaguilar.com).