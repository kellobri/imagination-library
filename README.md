# Imagination Library: A Legacy in Numbers

A Shiny for R application for exploring the scale of Dolly Parton's Imagination
Library — the book gifting program she founded in 1995 and which, by her death on
August 25, 2026, had mailed **304,539,509** free books to children in five countries.

## Running it

```r
install.packages(c("shiny", "bslib", "ggplot2", "dplyr", "scales", "tibble"))
shiny::runApp()
```

Requires R >= 4.1 (the app uses the native `|>` pipe), ggplot2 >= 3.4,
scales >= 1.2, and bslib >= 0.6.

## What's in it

**The Growth** — cumulative books gifted from 1995 to 2026, with a linear/log
toggle (the log scale is what makes the first decade legible), a year-range
filter, milestone point labels, and dashed markers for each country launch.
Alongside it: books mailed per month at each announced threshold, and the rising
share of US under-fives enrolled.

**What 300 Million Looks Like** — a scale calculator. Set the number of books and
the physical assumptions (thickness, height, weight, page count, read-aloud time)
and the app works out the stack height, shelf length, total mass, reading time and
paper volume, each against a real-world reference. At the defaults, the full total
is a 1,827 km stack — 206 Mount Everests — and 76,135 km of shelf, or 1.9 times
around the equator.

**Milestones** — the program's published year-by-year history, filterable by
kind (founding, expansion, scale, recognition, program, access, legacy) and year.

**Sources & Notes** — citations, plus an honest account of what is interpolated,
what is assumed, and one real discrepancy in the public record.

## On the numbers

Two totals circulated in the week of Dolly Parton's death: 304,539,509 (WVLT,
citing the program) and "more than 332 million" (several national outlets). This
app uses the lower figure — it's stated to the exact book, and it's the one
consistent with the program's own arithmetic (200 million in 2023, plus ~32 months
at ~3 million/month, lands near 300 million). To change it, edit `TOTAL_BOOKS`
near the top of `app.R`.

The Imagination Library publishes milestones, not a continuous series. The growth
chart has eight real anchor points across thirty-one years; the line between them
is drawn for readability, not measured. Every physical comparison depends on the
dimensions of a single book, which DPIL does not publish — hence the sliders.

## Sources

- [Awards & Milestones](https://imaginationlibrary.com/about-us/awards-and-milestones/) — Dolly Parton's Imagination Library
- [About the program](https://imaginationlibrary.com/about-us/) — Dolly Parton's Imagination Library
- [Timeline | The impact of Dolly Parton's Imagination Library](https://www.wvlt.tv/2026/08/25/timeline-impact-dolly-partons-imagination-library/) — WVLT, Aug 25, 2026
- [Dolly Parton obituary](https://www.npr.org/2026/08/25/nx-s1-3650175/dolly-parton-obituary) — NPR, Aug 25, 2026

Dollywood has asked that those wishing to honor her
[donate to the Imagination Library](https://donate.imaginationlibrary.com/).
