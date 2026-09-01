# ---------------------------------------------------------------------------
# Dolly Parton's Imagination Library: A Legacy in Numbers
#
# An interactive Shiny for R application exploring the scale of the book
# gifting program Dolly Parton founded in 1995 and ran until her death on
# August 25, 2026.
#
# All figures are sourced from The Dollywood Foundation and contemporaneous
# reporting. See the "Sources & Notes" tab in the running app for citations
# and for an honest accounting of where public figures disagree.
# ---------------------------------------------------------------------------

library(shiny)
library(bslib)
library(ggplot2)
library(dplyr)
library(scales)

# ---------------------------------------------------------------------------
# Palette -- warm, book-program colors in the spirit of DPIL's own branding.
# Text colors are chosen to clear WCAG AA against the cream background.
# ---------------------------------------------------------------------------
pal <- list(
  cream      = "#FDF8F0",
  card       = "#FFFFFF",
  ink        = "#2B2622",
  green      = "#2E7D53",
  green_dark = "#1F5A3A",
  purple     = "#6B3F87",
  gold       = "#8A5A12",  # 5.6:1 on white -- passes AA for small text
  gold_dark  = "#6E4710",  # hover state for gold CTAs
  muted      = "#6B625A",
  danger     = "#A6402E"   # warm brick red, on-brand with the rest of the palette
)

# ---------------------------------------------------------------------------
# DATA
# ---------------------------------------------------------------------------

# Cumulative books gifted since inception. These are reported anchor points,
# not a continuous series -- the program publishes milestones, not monthly
# totals. The chart draws a line between anchors, which is interpolation.
cumulative <- tibble::tibble(
  date  = as.Date(c(
    "1995-12-31", "2003-12-31", "2008-12-31", "2010-12-31",
    "2018-12-31", "2020-12-31", "2023-12-31", "2026-08-25"
  )),
  books = c(1760, 1e6, 17.1e6, 30e6, 100e6, 150e6, 200e6, 304539509),
  label = c(
    "First book order: 1,760 books",
    "1 millionth book",
    "17.1 million cumulative",
    "30 millionth book",
    "100 millionth book (dedicated to the Library of Congress)",
    "150 millionth book (25th anniversary)",
    "200 millionth book",
    "304,539,509 books, as reported at Dolly Parton's death"
  )
) |>
  mutate(year = as.numeric(format(date, "%Y")))

# Books mailed per month, at the dates the program announced each threshold.
monthly_rate <- tibble::tibble(
  year  = c(1995, 2016, 2022, 2025),
  rate  = c(147, 1e6, 2e6, 3e6),
  label = c(
    "~147/month (1,760 books in the first order year)",
    "1 million books a month",
    "2 million books a month",
    "3 million books a month"
  )
)

# Share of US children under five enrolled, as announced by the program.
us_share <- tibble::tibble(
  year  = c(2022, 2024, 2026),
  share = c(1 / 10, 1 / 7, 1 / 6),
  label = c("1 in 10 children", "1 in 7 children", "1 in 6 children")
)

# Country launches.
countries <- tibble::tibble(
  country = c("United States", "Canada", "United Kingdom", "Australia", "Republic of Ireland"),
  year    = c(1995, 2006, 2007, 2013, 2019)
)

# Full milestone timeline from The Dollywood Foundation's published history.
milestones <- tibble::tribble(
  ~year, ~kind,        ~text,
  1995,  "Founding",   "Dolly Parton founds the Imagination Library through The Dollywood Foundation, inspired by her father's inability to read or write. The program launches in Sevier County, Tennessee. The first book order totals 1,760 books.",
  2000,  "Expansion",  "A national replication effort begins, taking the program beyond Sevier County.",
  2000,  "Recognition","Honors Award from the Association of American Publishers.",
  2001,  "Expansion",  "27 affiliates operating across 11 states, mailing books to nearly 30,000 children under five.",
  2001,  "Recognition","Good Housekeeping Seal of Approval.",
  2002,  "Expansion",  "Preschoolers in 92 Native American communities begin receiving books.",
  2003,  "Scale",      "The one millionth free book is mailed.",
  2003,  "Recognition","Child and Family Advocacy Award from the Parents as Teachers National Center.",
  2004,  "Expansion",  "Tennessee becomes the first state to pledge the program to every child under five within its borders.",
  2005,  "Program",    "An International Book Committee forms to select titles, with help from Penguin Group USA -- the first step toward becoming an international organization.",
  2006,  "Expansion",  "The Imagination Library opens in Canada, crossing an international border for the first time.",
  2007,  "Expansion",  "The program expands to the United Kingdom.",
  2008,  "Scale",      "Almost 5.5 million books mailed in a single year; 17.1 million cumulative.",
  2009,  "Expansion",  "The UK distributes its 100,000th book; monthly participation in Canada more than doubles. Partnerships announced with Rotary International and United Way.",
  2010,  "Scale",      "Dolly presents the 25 millionth book; the 30 millionth is mailed by year's end.",
  2011,  "Access",     "Partnership with the American Printing House for the Blind brings audio versions of many titles to children with visual impairments.",
  2011,  "Recognition","President's Crystal Apple Award.",
  2012,  "Access",     "Some titles become available in Braille.",
  2012,  "Recognition","Research on the program is published in the academic journal Reading Psychology.",
  2013,  "Expansion",  "The program expands to Australia after a United Way pilot.",
  2014,  "Recognition","Best Practices Award from the Library of Congress Literacy Awards.",
  2015,  "Program",    "The 20th anniversary. The Book Selection Committee adds 12 bilingual Spanish titles for the US and 10 titles with Canadian content.",
  2016,  "Scale",      "The 'One Million A Month' milestone, celebrated at a sold-out benefit concert. A pilot in Belize receives over 19,000 books.",
  2017,  "Program",    "The official Dolly Parton Tennessee license plate launches, benefiting the Imagination Library.",
  2018,  "Scale",      "The 100 millionth book is dedicated to the Library of Congress.",
  2019,  "Expansion",  "The program expands to the Republic of Ireland.",
  2020,  "Scale",      "The 150 millionth book is gifted during the program's 25th year, alongside the launch of the 'Goodnight with Dolly' reading series.",
  2021,  "Expansion",  "DPIL Canada reaches every province and territory. The Imagination Playhouse opens at Dollywood.",
  2021,  "Recognition","The Library of Congress awards the program the $150,000 David M. Rubenstein Prize.",
  2022,  "Scale",      "2 million books mailed each month globally; 1 in 10 US children under five is enrolled.",
  2022,  "Recognition","Carnegie Medal of Philanthropy; Eric Carle Angel Award; NEA Friends of Education Award; CCSSO Distinguished Service Award.",
  2023,  "Scale",      "The 200 millionth book since inception is gifted.",
  2023,  "Recognition","The King Center's Christine King Farris Legacy of Service in Education Award.",
  2024,  "Scale",      "1 in 7 US children under five (14%) receives a book in the mail each month.",
  2024,  "Recognition","Corporate Award from the Education Commission of the States.",
  2025,  "Program",    "The Imagination Library celebrates its 30 year anniversary, having surpassed 3 million books a month.",
  2026,  "Legacy",     "Dolly Parton dies on August 25 at age 80. The program has delivered 304,539,509 books. Dollywood asks those wishing to honor her to donate to the Imagination Library."
)

TOTAL_BOOKS  <- 304539509
BOOKS_MONTH  <- 3e6
FOUNDED      <- 1995
LAST_YEAR    <- 2026
PROGRAM_YRS  <- LAST_YEAR - FOUNDED   # 31
FIRST_ORDER  <- 1760

kind_colors <- c(
  Founding    = pal$purple,
  Expansion   = pal$green,
  Scale       = pal$gold,
  Recognition = pal$muted,
  Program     = pal$green_dark,
  Access      = pal$purple,
  Legacy      = pal$ink
)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

theme_dpil <- function() {
  theme_minimal(base_size = 14) +
    theme(
      plot.background   = element_rect(fill = pal$cream, colour = NA),
      panel.background  = element_rect(fill = pal$cream, colour = NA),
      panel.grid.minor  = element_blank(),
      panel.grid.major  = element_line(colour = "#E3DACA", linewidth = 0.4),
      text              = element_text(colour = pal$ink),
      axis.text         = element_text(colour = pal$muted),
      plot.title        = element_text(face = "bold", size = 16, colour = pal$ink),
      plot.subtitle     = element_text(colour = pal$muted, size = 12),
      plot.caption      = element_text(colour = pal$muted, size = 9, hjust = 0),
      legend.position   = "none"
    )
}

# Format a big number for prose. nsmall keeps trailing zeros, so a series of
# comparisons reads consistently: "2.00 x", not "2" next to "1.90".
#   fmt(1827237)    -> "1,827,237"
#   fmt(1.9, 2)     -> "1.90"
fmt <- function(x, digits = 0) {
  format(
    round(x, digits),
    big.mark = ",", nsmall = digits, scientific = FALSE, trim = TRUE
  )
}

comparison_card <- function(headline, detail, accent = pal$green) {
  div(
    class = "cmp-card",
    style = paste0("border-left: 5px solid ", accent, ";"),
    div(class = "cmp-headline", headline),
    div(class = "cmp-detail", detail)
  )
}

# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

app_css <- sprintf("
  body { background-color: %s; color: %s; }
  .hero {
    background: linear-gradient(135deg, %s 0%%, %s 100%%);
    color: #FFFFFF; padding: 2rem 2rem 1.6rem 2rem; border-radius: 14px;
    margin-bottom: 1.4rem;
  }
  .hero h1 { font-weight: 700; margin: 0 0 .35rem 0; line-height: 1.15; }
  .hero .kicker { text-transform: uppercase; letter-spacing: .14em;
    font-size: .72rem; opacity: .92; margin-bottom: .6rem; }
  .hero p { margin: 0; max-width: 75ch; opacity: .96; }
  .hero .memorial {
    margin-top: 1.1rem; padding: .9rem 1.1rem;
    background: rgba(255,255,255,.14); border-radius: 10px;
    display: flex; align-items: center; justify-content: space-between;
    gap: 1rem; flex-wrap: wrap; font-size: .92rem;
  }
  .hero .memorial p { margin: 0; opacity: .96; flex: 1 1 22rem; }
  .donate-btn {
    display: inline-flex; align-items: center; gap: .45rem; flex: 0 0 auto;
    padding: .6rem 1.4rem; white-space: nowrap;
    background: %s; color: #FFFFFF !important; font-weight: 700;
    border-radius: 999px; text-decoration: none !important;
    letter-spacing: .02em; box-shadow: 0 2px 6px rgba(0,0,0,.2);
    transition: transform .12s ease, box-shadow .12s ease, background-color .12s ease;
  }
  .donate-btn:hover {
    background: %s; transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(0,0,0,.28);
  }
  .navbar .nav-donate-item { display: flex; align-items: center; margin-left: .25rem; }
  .donate-btn-nav {
    display: inline-block; background: %s !important; color: #FFFFFF !important;
    font-weight: 700; border: none; border-radius: 999px;
    padding: .38rem 1.1rem !important; line-height: 1.4;
    text-decoration: none !important; transition: background-color .12s ease;
  }
  .donate-btn-nav:hover { background: %s !important; color: #FFFFFF !important; }
  .cmp-card {
    background: %s; border-radius: 10px; padding: .9rem 1.1rem;
    margin-bottom: .8rem; box-shadow: 0 1px 3px rgba(0,0,0,.07);
  }
  .cmp-headline { font-size: 1.15rem; font-weight: 700; color: %s; }
  .cmp-detail { font-size: .9rem; color: %s; margin-top: .2rem; }
  .tl-row { display: flex; gap: 1rem; padding: .8rem 0;
    border-bottom: 1px solid #E9E0D2; }
  .tl-year { flex: 0 0 4.2rem; font-weight: 700; font-size: 1.15rem; }
  .tl-body { flex: 1 1 auto; }
  .tl-kind { display: inline-block; font-size: .68rem; font-weight: 700;
    text-transform: uppercase; letter-spacing: .09em; color: #FFFFFF;
    padding: .12rem .5rem; border-radius: 999px; margin-bottom: .3rem; }
  .tl-text { font-size: .95rem; line-height: 1.5; }
  .assumption-note { font-size: .82rem; color: %s; font-style: italic; }
  .card { border-color: #E9E0D2; }
  h4 { font-weight: 700; margin-top: .2rem; }
", pal$cream, pal$ink, pal$green_dark, pal$purple,
   pal$gold, pal$gold_dark, pal$gold, pal$gold_dark,
   pal$card, pal$green_dark, pal$muted, pal$muted)

ui <- page_navbar(
  title = "Imagination Library: A Legacy in Numbers",
  # Tabs stack fixed-height cards, so let the page scroll rather than
  # compressing everything into one viewport.
  fillable = FALSE,
  theme = bs_theme(
    version    = 5,
    bg         = pal$cream,
    fg         = pal$ink,
    primary    = pal$green_dark,
    secondary  = pal$purple,
    # Bootstrap's default success/info/warning colors don't reach 4.5:1
    # contrast against this cream/ink pairing, which bslib flags with
    # "Found no color leading to 4.5:1 contrast ratio..." warnings at
    # startup. Pointing these at the app's own palette resolves most of
    # that -- though bslib also auto-derives lighter/darker tint variants
    # from each state color for things like subtle badge backgrounds, and
    # some of those still trip the same check regardless of the base color
    # chosen. That residual set of warnings is a known bslib limitation
    # with heavily customized themes, not something fixable via color choice.
    success    = pal$green,
    info       = pal$purple,
    warning    = pal$gold,
    danger     = pal$danger,
    base_font  = font_google("Source Sans 3", local = FALSE),
    heading_font = font_google("Bitter", local = FALSE)
  ),
  header = tagList(
    tags$style(HTML(app_css)),
    div(
      class = "hero",
      div(class = "kicker", paste(FOUNDED, "-", LAST_YEAR)),
      h1(paste0("A book in the mail, every month, for ", PROGRAM_YRS, " years")),
      p(paste0(
        "Dolly Parton said she preferred to be known as 'the book lady' ",
        "because of her childhood literacy program, Dolly Parton's Imagination Library. ",
        "It mails one free, age-appropriate book each month to any registered child from birth ",
        "until they start kindergarten, regardless of family income. "
      )),
      div(
        class = "memorial",
        p(HTML(paste0(
          "Dolly Parton died on August 25, 2026, at the age of 80. ",
          "By that day the program had delivered <strong>", fmt(TOTAL_BOOKS),
          "</strong> books. Dollywood has asked that those wishing to honor her ",
          "make a gift in her memory."
        ))),
        tags$a(
          class = "donate-btn",
          href = "https://donate.imaginationlibrary.com/",
          target = "_blank", rel = "noopener",
          HTML("&#10084; Donate to the Imagination Library")
        )
      )
    )
  ),

  # -- Tab 1: growth -------------------------------------------------------
  nav_panel(
    "The Growth",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        h4("View"),
        radioButtons(
          "yscale", "Vertical scale",
          choices  = c("Linear" = "linear", "Logarithmic" = "log"),
          selected = "linear"
        ),
        helpText(
          "A log scale makes the early years legible. On a linear scale the ",
          "first decade is almost invisible next to the last one."
        ),
        sliderInput(
          "yrange", "Zoom the growth chart to years",
          min = FOUNDED, max = LAST_YEAR, value = c(FOUNDED, LAST_YEAR),
          step = 1, sep = ""
        ),
        checkboxInput("show_labels", "Label the milestone points", TRUE),
        checkboxInput("show_countries", "Mark country launches", TRUE),
        helpText(
          "The zoom applies to the cumulative chart and the monthly-rate ",
          "chart below it. The enrollment chart has only three published ",
          "data points and always shows all of them."
        )
      ),
      layout_columns(
        col_widths = c(4, 4, 4),
        value_box(
          title = paste("Books gifted since", FOUNDED),
          value = fmt(TOTAL_BOOKS),
          showcase = NULL,
          theme = value_box_theme(bg = pal$green_dark, fg = "#FFFFFF")
        ),
        value_box(
          title = "Books mailed each month",
          value = "3 million+",
          theme = value_box_theme(bg = pal$purple, fg = "#FFFFFF")
        ),
        value_box(
          title = "US children under five enrolled",
          value = "1 in 6",
          theme = value_box_theme(bg = pal$gold, fg = "#FFFFFF")
        )
      ),
      card(
        card_header("Cumulative books gifted"),
        plotOutput("growth_plot", height = "420px"),
        card_footer(
          class = "assumption-note",
          paste(
            "Points are figures the program published. The connecting line is",
            "interpolation, not measured data -- DPIL announces milestones",
            "rather than a monthly series."
          )
        )
      ),
      layout_columns(
        col_widths = c(6, 6),
        card(
          card_header("Books mailed per month"),
          plotOutput("rate_plot", height = "280px")
        ),
        card(
          card_header("Share of US children under five enrolled"),
          plotOutput("share_plot", height = "280px")
        )
      )
    )
  ),

  # -- Tab 2: scale calculator --------------------------------------------
  nav_panel(
    "What 300 Million Looks Like",
    layout_sidebar(
      sidebar = sidebar(
        width = 320,
        h4("How many books?"),
        # step = 1 so the exact reported total (304,539,509) sits on the grid --
        # a 1e6 step would silently snap the default and the reset link to
        # 305,000,000. Dragging is still coarse at this range; the reset link
        # below is how you get back to the exact figure.
        sliderInput(
          "n_books", NULL,
          min = 1e6, max = 350e6, value = TOTAL_BOOKS, step = 1,
          sep = ",", ticks = FALSE
        ),
        actionLink("reset_total", paste("Reset to the full", fmt(TOTAL_BOOKS))),
        hr(),
        h4("Assumptions"),
        p(class = "assumption-note",
          "Nobody publishes the average dimensions of an Imagination Library book. These are reasonable defaults for a children's picture book; change them and every comparison updates."),
        sliderInput("thickness", "Thickness of one book (mm)",
                    min = 2, max = 15, value = 6, step = 0.5),
        sliderInput("height_cm", "Height of one book (cm)",
                    min = 15, max = 32, value = 25, step = 0.5),
        sliderInput("weight_g", "Weight of one book (g)",
                    min = 60, max = 500, value = 160, step = 10),
        sliderInput("pages", "Pages per book",
                    min = 12, max = 48, value = 32, step = 2),
        sliderInput("read_min", "Minutes to read aloud once",
                    min = 2, max = 20, value = 5, step = 1)
      ),
      card(
        card_header("The pile"),
        p("Stacked flat, one on top of the next:"),
        uiOutput("cmp_height")
      ),
      layout_columns(
        col_widths = c(6, 6),
        card(
          card_header("The shelf"),
          p("Laid end to end, spine up:"),
          uiOutput("cmp_length")
        ),
        card(
          card_header("The weight"),
          p("All of them on one scale:"),
          uiOutput("cmp_mass")
        )
      ),
      layout_columns(
        col_widths = c(6, 6),
        card(
          card_header("The reading"),
          p("One adult, one book at a time, no sleeping:"),
          uiOutput("cmp_time")
        ),
        card(
          card_header("The paper"),
          p("Pages, trees, and postage:"),
          uiOutput("cmp_paper")
        )
      ),
      card(
        card_header("The rate, right now"),
        uiOutput("cmp_rate")
      )
    )
  ),

  # -- Tab 3: milestones --------------------------------------------------
  nav_panel(
    "Milestones",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        h4("Filter"),
        checkboxGroupInput(
          "kinds", "Kind of milestone",
          choices  = names(kind_colors),
          selected = names(kind_colors)
        ),
        sliderInput(
          "tl_years", "Years",
          min = FOUNDED, max = LAST_YEAR,
          value = c(FOUNDED, LAST_YEAR), step = 1, sep = ""
        ),
        hr(),
        h4("Countries"),
        tableOutput("country_table")
      ),
      card(
        card_header(textOutput("tl_header", inline = TRUE)),
        uiOutput("timeline")
      )
    )
  ),

  # -- Tab 4: sources -----------------------------------------------------
  nav_panel(
    "Sources & Notes",
    card(
      card_header("Where these numbers come from"),
      HTML("
      <h5>Primary sources</h5>
      <ul>
        <li><a href='https://imaginationlibrary.com/about-us/awards-and-milestones/' target='_blank' rel='noopener'>Dolly Parton's Imagination Library &mdash; Awards &amp; Milestones</a>. The year-by-year program history, the 1,760-book first order, and every cumulative milestone from the one millionth book (2003) to the 200 millionth (2023).</li>
        <li><a href='https://imaginationlibrary.com/about-us/' target='_blank' rel='noopener'>Dolly Parton's Imagination Library &mdash; About</a>. Program model and country launch years.</li>
        <li><a href='https://www.wvlt.tv/2026/08/25/timeline-impact-dolly-partons-imagination-library/' target='_blank' rel='noopener'>WVLT, &lsquo;Timeline | The impact of Dolly Parton's Imagination Library&rsquo;</a> (Aug 25, 2026). Source of the 304,539,509 figure reported as of her death, and of Dollywood's request for donations in lieu of tributes.</li>
        <li><a href='https://www.npr.org/2026/08/25/nx-s1-3650175/dolly-parton-obituary' target='_blank' rel='noopener'>NPR obituary</a> (Aug 25, 2026).</li>
      </ul>

      <h5>A discrepancy worth knowing about</h5>
      <p>Reporting in the week of Dolly Parton's death split between two totals:
      <strong>304,539,509</strong> (WVLT, citing the program) and
      <strong>&lsquo;more than 332 million&rsquo;</strong> (several national outlets).
      This app uses the lower figure, for two reasons: it is stated to the exact
      book, and it is the one consistent with the program's own published
      arithmetic. The 200 millionth book was gifted in 2023; at roughly 3 million
      books a month, the next 32 months add about 96 million, landing near 300
      million rather than 330 million. That is a reason to prefer one figure, not
      proof the other is wrong. If DPIL publishes a reconciled total, update the
      constant <code>TOTAL_BOOKS</code> near the top of <code>app.R</code>, and
      also the final row of the <code>cumulative</code> tibble, the 2026 row of
      the <code>milestones</code> tibble, and this paragraph &mdash; the figure
      appears as prose in each.</p>

      <h5>What is interpolated</h5>
      <p>The Imagination Library publishes milestones, not a continuous data
      series. The growth chart has eight real anchor points across the program's
      31 years; the line between them is drawn for readability and should not be
      read as a monthly record. The 1995 monthly rate (~147 books/month) is
      derived by dividing the 1,760-book first order across twelve months, which
      is a simplification of a program that started mid-year.</p>

      <h5>What is an assumption</h5>
      <p>Every physical comparison on the &lsquo;What 300 Million Looks Like&rsquo;
      tab depends on the dimensions of a single book, which DPIL does not publish
      and which vary widely across board books, paperbacks and hardcovers. The
      sliders expose those assumptions rather than hiding them. Reference values
      used in the comparisons: Mount Everest 8.849 km; International Space Station
      orbit ~408 km; Earth's equatorial circumference 40,075 km; distance to the
      Moon 384,400 km; blue whale ~150 tonnes; Statue of Liberty ~225 tonnes;
      loaded Boeing 747-400 ~413 tonnes; one tonne of paper from ~12 trees
      (a rough industry figure, and a low one for coated stock).</p>

      <h5>Built with</h5>
      <p>Shiny for R, bslib, ggplot2, dplyr, scales and tibble. Run it with
      <code>shiny::runApp()</code> from this directory. Requires R &ge; 4.1
      (native <code>|&gt;</code> pipe), bslib &ge; 0.6
      (<code>layout_columns</code>, <code>value_box(theme=)</code>),
      ggplot2 &ge; 3.4 (<code>linewidth</code>) and scales &ge; 1.2
      (<code>label_number(scale_cut=)</code>).</p>
      ")
    )
  ),

  nav_spacer(),
  nav_item(
    class = "nav-donate-item",
    tags$a(
      class = "donate-btn-nav",
      "Donate", href = "https://donate.imaginationlibrary.com/",
      target = "_blank", rel = "noopener"
    )
  )
)

# ---------------------------------------------------------------------------
# SERVER
# ---------------------------------------------------------------------------

server <- function(input, output, session) {

  # ---- Tab 1 -------------------------------------------------------------

  # Year bounds as dates, used to zoom rather than subset. Zooming with
  # coord_cartesian keeps the line continuous across the window edges and
  # means no year range can ever produce an empty plot.
  xwin <- reactive({
    c(
      as.Date(paste0(input$yrange[1], "-01-01")),
      as.Date(paste0(input$yrange[2], "-12-31"))
    )
  })

  output$growth_plot <- renderPlot({
    w <- xwin()
    d <- cumulative

    p <- ggplot(d, aes(x = date, y = books)) +
      geom_line(colour = pal$green, linewidth = 1.2, alpha = 0.85) +
      geom_point(colour = pal$green_dark, size = 3.4) +
      scale_x_date(date_labels = "%Y") +
      labs(
        x = NULL, y = "Books gifted, cumulative",
        title = paste0("From ", fmt(FIRST_ORDER), " books to over 300 million"),
        subtitle = paste0("Reported cumulative totals, ", FOUNDED, "-", LAST_YEAR)
      ) +
      theme_dpil()

    if (input$show_countries) {
      cl <- countries |> filter(year > FOUNDED)
      cl$xd   <- as.Date(paste0(cl$year, "-06-30"))
      cl$ytop <- max(d$books) * 0.97
      p <- p +
        geom_vline(
          data = cl, aes(xintercept = xd),
          colour = pal$purple, linetype = "dashed", alpha = 0.55
        ) +
        geom_text(
          data = cl,
          aes(x = xd, y = ytop, label = country),
          angle = 90, hjust = 1, vjust = -0.4,
          colour = pal$purple, size = 3.2, inherit.aes = FALSE
        )
    }

    if (input$yscale == "log") {
      p <- p + scale_y_log10(labels = label_comma())
    } else {
      p <- p + scale_y_continuous(
        labels = label_number(scale_cut = cut_short_scale())
      )
    }

    if (input$show_labels) {
      # Only label points inside the zoom window, so nothing is drawn
      # half-clipped at the panel edge.
      lab <- d |> filter(date >= w[1], date <= w[2])

      if (nrow(lab) > 0) {
        # Every label extends rightward from its point except the last, which
        # extends left -- that keeps the long 2026 label off the right edge
        # while nothing overruns the left edge.
        lab$hj <- 1.04
        lab$hj[seq_len(nrow(lab) - 1L)] <- -0.04

        # check_overlap keeps the first label drawn and silently drops later
        # colliders, so draw in reverse: the most recent, most significant
        # milestones get priority over the crowded early ones.
        lab <- lab[rev(seq_len(nrow(lab))), ]

        p <- p + geom_text(
          data = lab,
          aes(x = date, y = books, label = label, hjust = hj),
          vjust = -0.9, size = 3.1, colour = pal$ink, lineheight = 0.9,
          check_overlap = TRUE, inherit.aes = FALSE
        )
      }
    }

    # Zoom last, and clip, so rules and text outside the window are cut
    # cleanly rather than rescaling the axes.
    p + coord_cartesian(xlim = w, clip = "on")
  })

  output$rate_plot <- renderPlot({
    d <- monthly_rate |>
      filter(year >= input$yrange[1], year <= input$yrange[2])

    # An honest empty state. Falling back to the unfiltered data here would
    # show four bars under a subtitle claiming they match the selection.
    if (nrow(d) == 0) {
      return(
        ggplot() +
          annotate(
            "text", x = 0, y = 0, size = 4.5, colour = pal$muted,
            label = paste0(
              "No monthly-rate threshold was announced\nbetween ",
              input$yrange[1], " and ", input$yrange[2], "."
            )
          ) +
          theme_void() +
          theme(plot.background = element_rect(fill = pal$cream, colour = NA))
      )
    }

    ggplot(d, aes(x = factor(year), y = rate)) +
      geom_col(fill = pal$purple, width = 0.62, alpha = 0.9) +
      geom_text(
        aes(label = label_number(scale_cut = cut_short_scale())(rate)),
        vjust = -0.5, size = 4, colour = pal$ink, fontface = "bold"
      ) +
      scale_y_continuous(
        labels = label_number(scale_cut = cut_short_scale()),
        expand = expansion(mult = c(0, 0.18))
      ) +
      labs(x = NULL, y = "Books per month",
           subtitle = "At the years the program announced each threshold") +
      theme_dpil()
  })

  output$share_plot <- renderPlot({
    ggplot(us_share, aes(x = factor(year), y = share)) +
      geom_col(fill = pal$gold, width = 0.62, alpha = 0.92) +
      geom_text(aes(label = label), vjust = -0.5, size = 4,
                colour = pal$ink, fontface = "bold") +
      scale_y_continuous(
        labels = label_percent(accuracy = 1),
        limits = c(0, 0.25),
        expand = expansion(mult = c(0, 0.05))
      ) +
      labs(x = NULL, y = "Share enrolled",
           subtitle = "One book in the mail every month, from birth to kindergarten") +
      theme_dpil()
  })

  # ---- Tab 2 -------------------------------------------------------------

  observeEvent(input$reset_total, {
    updateSliderInput(session, "n_books", value = TOTAL_BOOKS)
  })

  # Named n_sel, not n, so it does not shadow dplyr::n() inside the server.
  n_sel <- reactive(input$n_books)

  output$cmp_height <- renderUI({
    m  <- n_sel() * input$thickness / 1000        # metres
    km <- m / 1000
    tagList(
      comparison_card(
        paste0(fmt(km, 0), " km tall"),
        paste0("That is ", fmt(m, 0), " metres, or ", fmt(m * 3.28084, 0),
               " feet, of stacked children's books."),
        pal$green_dark
      ),
      comparison_card(
        paste0(fmt(km / 8.849, 1), " x Mount Everest"),
        "Everest rises 8.849 km above sea level.",
        pal$green
      ),
      comparison_card(
        paste0(fmt(km / 408, 1), " x the height of the ISS orbit"),
        "The International Space Station orbits about 408 km up. Above roughly that point, the stack has left the atmosphere.",
        pal$purple
      ),
      comparison_card(
        paste0(fmt(100 * km / 384400, 2), "% of the way to the Moon"),
        "The Moon averages 384,400 km away.",
        pal$gold
      )
    )
  })

  output$cmp_length <- renderUI({
    km <- n_sel() * input$height_cm / 100 / 1000
    tagList(
      comparison_card(
        paste0(fmt(km, 0), " km of shelf"),
        paste0("Roughly ", fmt(km / 1.609344, 0), " miles."),
        pal$green_dark
      ),
      comparison_card(
        paste0(fmt(km / 40075, 2), " x around the Earth"),
        "The equator is 40,075 km around.",
        pal$green
      ),
      comparison_card(
        paste0(fmt(km / 3936, 1), " x New York to Los Angeles"),
        "About 3,936 km by road.",
        pal$purple
      )
    )
  })

  output$cmp_mass <- renderUI({
    kg     <- n_sel() * input$weight_g / 1000
    tonnes <- kg / 1000
    tagList(
      comparison_card(
        paste0(fmt(tonnes, 0), " tonnes"),
        paste0(fmt(kg, 0), " kg, or ", fmt(kg * 2.20462, 0), " pounds of paper and board."),
        pal$green_dark
      ),
      comparison_card(
        paste0(fmt(tonnes / 150, 0), " blue whales"),
        "An adult blue whale weighs about 150 tonnes.",
        pal$purple
      ),
      comparison_card(
        paste0(fmt(tonnes / 225, 0), " x the Statue of Liberty"),
        "The statue itself weighs about 225 tonnes.",
        pal$gold
      ),
      comparison_card(
        paste0(fmt(tonnes / 413, 0), " fully loaded 747s"),
        "A Boeing 747-400 at maximum takeoff weight is about 413 tonnes.",
        pal$green
      )
    )
  })

  output$cmp_time <- renderUI({
    mins  <- n_sel() * input$read_min
    hours <- mins / 60
    years <- mins / (60 * 24 * 365.25)

    # Counting backwards can land before year 1, so name the era explicitly
    # rather than printing a negative year.
    start <- LAST_YEAR - round(years)
    start_txt <- if (start > 0) {
      paste0("Started in ", fmt(start), " CE")
    } else {
      paste0("Started around ", fmt(abs(start) + 1), " BCE")
    }

    tagList(
      comparison_card(
        paste0(fmt(years, 0), " years of continuous reading"),
        paste0(fmt(mins, 0), " minutes, or ", fmt(hours, 0),
               " hours, without a single break."),
        pal$green_dark
      ),
      comparison_card(
        paste0(start_txt, " to finish today"),
        paste0("Counting one reader backwards from ", LAST_YEAR, "."),
        pal$purple
      ),
      comparison_card(
        paste0(fmt(years / PROGRAM_YRS, 0), " readers working since ", FOUNDED),
        paste0(
          "Split across the program's ", PROGRAM_YRS,
          " years, that is how many people reading around the clock it would ",
          "take to get through every book once."
        ),
        pal$gold
      )
    )
  })

  output$cmp_paper <- renderUI({
    pages  <- n_sel() * input$pages
    tonnes <- n_sel() * input$weight_g / 1e6
    trees  <- tonnes * 12
    tagList(
      comparison_card(
        paste0(fmt(pages / 1e9, 2), " billion pages"),
        paste0(fmt(pages, 0), " individual pages turned by small hands."),
        pal$green_dark
      ),
      comparison_card(
        paste0("Roughly ", fmt(trees, 0), " trees"),
        "At a rough industry figure of about 12 trees per tonne of paper. A real answer would depend on stock, recycling and coating.",
        pal$green
      ),
      comparison_card(
        paste0(fmt(n_sel() / 1e6, 1), " million pieces of mail"),
        "Each book arrives addressed to a specific child, at home, for free.",
        pal$purple
      )
    )
  })

  output$cmp_rate <- renderUI({
    per_sec <- BOOKS_MONTH / (30.44 * 24 * 60 * 60)
    tagList(
      comparison_card(
        paste0(fmt(per_sec, 1), " books mailed every second"),
        paste0("At the current rate of 3 million books a month, roughly ",
               fmt(per_sec * 60, 0), " books arrive every minute and ",
               fmt(BOOKS_MONTH * 12 / 1e6, 1),
               " million a year. At that pace the selected total of ",
               fmt(n_sel()), " books takes ",
               fmt(n_sel() / BOOKS_MONTH / 12, 1), " years to mail."),
        pal$gold
      ),
      comparison_card(
        paste0("It took ", PROGRAM_YRS, " years to reach ", fmt(TOTAL_BOOKS)),
        paste0("The first order was ", fmt(FIRST_ORDER),
               " books. The program now mails that many roughly every ",
               fmt(FIRST_ORDER / per_sec / 60, 0),
               " minutes."),
        pal$green_dark
      )
    )
  })

  # ---- Tab 3 -------------------------------------------------------------

  tl_data <- reactive({
    milestones |>
      filter(
        kind %in% input$kinds,
        year >= input$tl_years[1],
        year <= input$tl_years[2]
      ) |>
      arrange(year)
  })

  output$tl_header <- renderText({
    n_ms <- nrow(tl_data())
    paste0(
      n_ms, if (n_ms == 1) " milestone" else " milestones",
      ", ", input$tl_years[1], "-", input$tl_years[2]
    )
  })

  output$timeline <- renderUI({
    d <- tl_data()
    if (nrow(d) == 0) {
      return(p("Nothing selected. Try widening the filters.",
               style = paste0("color:", pal$muted)))
    }
    rows <- lapply(seq_len(nrow(d)), function(i) {
      k <- d$kind[i]
      col <- unname(kind_colors[k])
      if (is.na(col)) col <- pal$muted
      div(
        class = "tl-row",
        div(class = "tl-year", style = paste0("color:", col), d$year[i]),
        div(
          class = "tl-body",
          div(class = "tl-kind", style = paste0("background:", col), k),
          div(class = "tl-text", d$text[i])
        )
      )
    })
    do.call(tagList, rows)
  })

  output$country_table <- renderTable(
    {
      countries |>
        arrange(year) |>
        transmute(Country = country, Launched = as.integer(year))
    },
    striped = FALSE, spacing = "xs", width = "100%"
  )
}

shinyApp(ui, server)
