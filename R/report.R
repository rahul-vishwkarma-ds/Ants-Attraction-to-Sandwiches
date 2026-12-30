# report.R
# ========
# The two-page report on experiment 01. Every number comes from the records of the runs. The text is written here:
# read it again when the numbers change.
#
#     blocks <- report_blocks("experiments/01_sandwiches")       # the content: a list of blocks
#     as_markdown(blocks); as_latex(blocks)                      # the same content in two formats

REPORT_NAME <- "01_sandwiches_report"

# ---------------------------------------------------------------- the content

report_blocks <- function(experiment) {
  counts <- read_json(file.path(experiment, "data_summary.json"))
  labels <- c(main = "r01_one_model", report = "r02_report", article = "r03_article", article_all = "r04_article_all")
  runs <- lapply(labels, function(label) read_run(file.path(experiment, label)))
  metrics <- lapply(runs, `[[`, "metrics")
  list(
    block_title("Which Sandwiches Attract More Ants?",
                c("Rahul Vishwkarma \u00b7 30 December 2026",
                  "Course project with Md Jubirul Alam, Rafay Maqsood and Syed Hassan Saqlain Tayyab, TU Dortmund")),
    block_head("Question"), block_text(question()),
    block_head("Setup"), block_pair(setup_data(counts), setup_analysis(runs$main)),
    block_head("Results"), tests_table(metrics),
    block_figure("differences", "Differences in ants per piece with 95 % intervals. Blue: zero is not in the interval.",
                 0.92),
    block_head("Findings"), block_findings(main_findings(counts, metrics)),
    block_page(),
    block_title("Many Tests at Once, Replaced Counts and the First Report",
                "Why p-values are corrected, what was corrected in the report, and what the data cannot say"),
    block_head("Many tests at once"), block_text(many_tests(metrics$main, runs$main$settings$alpha)),
    pairs_table(metrics$main),
    block_figure("counts", "All 48 counts by topping and butter. Lines: averages of eight pieces.", 0.74),
    block_head("Two measurements were replaced"), block_text(replaced_counts(counts, metrics)),
    block_head("What changed since the first report"), block_findings(changes(metrics)),
    block_head("Limits"), block_text(limits()),
    block_head("Sources"), block_text(sources())
  )
}

mean_of <- function(metrics, level) number(metrics$means$mean[metrics$means$level == level], 1)
percent <- function(x, digits = 0) paste(number(100 * x, digits), "%")

question <- function() {
  paste("Do bread, topping and butter change how many ants a sandwich attracts? The student Dominic Kelly tested 24 sandwiches",
        "twice at two ant hills: a piece was put near the nest, and after five minutes the ants on it were counted under a glass.",
        "**Hypothesis:** topping and butter change the number of ants. One model with bread, topping and butter decides, with one",
        "test for each. All results were known before this version was planned, so it is a corrected analysis of the course",
        "project of 2024 and not a prediction.")
}

setup_data <- function(counts) {
  ants <- unlist(lapply(counts$by_topping, function(level) c(level$min, level$max)))
  list(title = "Data", rows = list(
    c("Pieces", paste(counts$sandwiches, "pieces of sandwich, one count each:", min(ants), "to", max(ants), "ants")),
    c("Bread", "white, multigrain, wholegrain, rye"),
    c("Topping", "ham and pickles, peanut butter, yeast spread"),
    c("Butter", "with, without"),
    c("Design", "4 \u00d7 3 \u00d7 2 = 24 sandwiches, each twice, in random order"),
    c("Quality", paste(nrow(counts$different), "counts differ from the published ones (page 2)"))
  ))
}

setup_analysis <- function(run) {
  settings <- run$settings
  list(title = "Analysis", rows = list(
    c("Main result", paste("one linear model with bread, topping and butter; F-test for each, limit", settings$alpha)),
    c("Pairs", "all pairs of levels, corrected with Bonferroni's method within each factor; Holm's method as a check"),
    c("First report", "a separate test for bread, for topping and for butter"),
    c("Checks", "the published counts; a test that only uses the random order; a model for counts (notebook)"),
    c("Software", paste("R", run$info$versions$R))
  ))
}

RUN_NAMES <- c(main = "One model", report = "First report: separate tests",
               article = "Published counts, without two failed measurements", article_all = "Published counts, all 48")

tests_table <- function(metrics) {
  rows <- lapply(names(RUN_NAMES), function(run) {
    name <- if (run == "main") paste0("**", RUN_NAMES[[run]], "**") else RUN_NAMES[[run]]
    c(name, metrics[[run]]$sandwiches, p_value(metrics[[run]]$tests$p))
  })
  note <- "p: test of \"this factor makes no difference\". Below 0.05, chance is not accepted as an explanation."
  block_table(c("Run", "Pieces", "Bread: p", "Topping: p", "Butter: p"), rows, note = note)
}

main_findings <- function(counts, metrics) {
  main <- metrics$main
  rows <- difference_rows(main)
  one <- function(x) number(x, 1)
  range_text <- function(i) paste0("(", one(rows$low[i]), " to ", one(rows$high[i]), ")")
  breads <- main$means$mean[main$means$factor == "Bread"]
  largest <- number(max(abs(c(rows$low[5:10], rows$high[5:10]))), 0)
  butter <- lapply(metrics, function(m) m$tests[3, ])
  list(
    c("Ham and pickles attract the most ants.",
      paste0("On average ", mean_of(main, "Ham and pickles"), " ants came, but only ", mean_of(main, "Peanut butter"),
             " with peanut butter and ", mean_of(main, "Yeast spread"), " with yeast spread. Between these two, no ",
             "difference is shown: ", one(rows$estimate[3]), " ", range_text(3), ".")),
    c("Butter brings more ants.",
      paste0(mean_of(main, "With"), " ants came to pieces with butter and ", mean_of(main, "Without"),
             " to pieces without: ", one(rows$estimate[4]), " more ", range_text(4), ".")),
    c("For bread, no difference is shown.",
      paste("The averages lie between", one(min(breads)), "and", one(max(breads)), "ants. This does not prove that all",
            "breads are the same for ants: the intervals also allow differences of up to", largest, "ants.")),
    c("One model is more exact than separate tests.",
      paste0("If butter is tested by itself, the effect of the topping counts as noise. The model takes it out: the ",
             "noise falls from ", one(butter$report$spread), " to ", one(butter$main$spread), " ants and the p-value ",
             "of butter from ", p_value(butter$report$p), " to ", p_value(butter$main$p), ". The averages stay the same.")),
    c("Weak point: the effects may not simply add up.",
      paste0("The smallest of four tests for this has p = ", p_value(main$checks$interaction), ", or ",
             p_value(min(1, 4 * main$checks$interaction)), " after Bonferroni. So the effect of butter may depend on the ",
             "bread and the topping. With two pieces per sandwich, this cannot be described reliably. The results are ",
             "averages over all combinations."))
  )
}

many_tests <- function(main, alpha) {
  alarm <- false_alarm(3, alpha)
  corrected <- p_value(main$tests$p_bonferroni)
  paste0("A test with the limit ", alpha, " gives a false alarm in ", percent(alpha), " of the cases without a real ",
         "difference. Three toppings give three pairs. With three tests, the chance of at least one false alarm is about ",
         percent(alarm$independent), " if the tests are independent, and never above ", percent(alarm$at_most), ". ",
         "**Bonferroni:** multiply every p-value by the number of tests; then the chance is at most ", percent(alpha),
         " again. **Holm:** multiply the smallest by 3, the next by 2, the largest by 1; the protection is the same, and ",
         "the p-values are never larger. Both give the same decisions here. Bread, topping and butter are three tests, ",
         "too: after Bonferroni, topping (p = ", corrected[2], ") and butter (p = ", corrected[3], ") stay below the limit.")
}

pairs_table <- function(main) {
  rows <- difference_rows(main)
  shown <- rows[c(1:4, 4 + which.max(abs(rows$estimate[5:10]))), ]
  cells <- Map(c, shown$label, interval(shown), p_value(shown$p), p_value(shown$p_bonferroni), p_value(shown$p_holm))
  note <- paste("Last row: the largest of the six differences between two breads. Butter has only one pair, so nothing",
                "to correct.")
  block_table(c("Pair", "Difference in ants", "p, not corrected", "Bonferroni", "Holm"), unname(cells), note = note)
}

replaced_counts <- function(counts, metrics) {
  different <- counts$different
  far <- different[different$Trial == 42, ]
  leftover <- different[different$Trial == 43, ]
  more <- number(difference_rows(metrics$article)$estimate, 1)
  paste0("The experiment was published in 1994. ", counts$sandwiches - nrow(different), " of the ", counts$sandwiches,
         " published counts are the same as in the course file, ", nrow(different), " are not. Two of these are failed ",
         "measurements: ", leftover$Article, " ants, because a piece of the previous sandwich was still there, and ",
         far$Article, " ants, because the piece was too far away from the nest. The course file has ", leftover$Course,
         " and ", far$Course, " instead. Who replaced them, and how, is not known. The course file stays the main data, ",
         "because the assignment uses it. Without the two failed measurements, the published counts give the same ",
         "answers: ham and pickles ", more[1], " and ", more[2], " more ants than the other toppings, butter ", more[4],
         " more.")
}

changes <- function(metrics) {
  tests <- p_value(metrics$report$tests$p)
  corrected <- p_value(difference_rows(metrics$report)$p_bonferroni)
  list(
    c("Three of the four bread names were wrong.",
      paste("The code used the order of the assignment, not the names in the SPSS file. \"Wholegrain\" in the report is",
            "white bread, \"rye\" is wholegrain, \"white bread\" is rye. No conclusion changes.")),
    c("Wrong numbers in the text.",
      paste("Four p-values do not match Table 2 of the report, for example 0.029 instead of", paste0(corrected[1], ";"),
            "the table is right. The limit is once given as 0.5 instead of 0.05, and the formula of the pooled variance",
            "has a minus instead of a plus.")),
    c("Missing parts.",
      paste("The one model, the interaction, the second ant hill and the replaced counts were not mentioned. QQ plots",
            "were read as a proof of a normal distribution; they only show no strong contradiction.")),
    c("The results of the report are reproduced:",
      paste0("p = ", tests[1], " (bread), ", tests[2], " (topping) and ", tests[3], " (butter)."))
  )
}

limits <- function() {
  paste("One small experiment at two nests of one kind of ant, with two pieces per sandwich. The file does not say which piece lay at which",
        "hill. Neighbouring trials are somewhat related, which the model ignores; a test that only uses the random order gives the same answers",
        "(notebook).")
}

sources <- function() {
  paste("M. Mackisack (1994), Favourite Experiments, J. Statistics Education 2(1), jse.amstat.org/v2n1/mackisack.supp.html (experiment and",
        "data). S. Holm (1979), Scand. J. Statistics 6, 65\u201370. Task and course file: Case Studies I, TU Dortmund, summer 2024.")
}

# ---------------------------------------------------------------- blocks

block <- function(type, ...) structure(list(...), class = type)
block_title <- function(title, subtitle) block("title", title = title, subtitle = subtitle)
block_head <- function(text) block("head", text = text)
block_text <- function(text) block("text", text = text)
block_pair <- function(left, right) block("pair", parts = list(left, right))              # two lists of (name, text)
block_table <- function(header, rows, note = NULL) block("table", header = header, rows = rows, note = note)
block_findings <- function(pairs) block("findings", pairs = pairs)                        # (sentence in bold, text)
block_figure <- function(name, caption, width) block("figure", name = name, caption = caption, width = width)
block_page <- function() block("page")

# ---------------------------------------------------------------- Markdown

as_markdown <- function(blocks) {
  texts <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = c(paste("#", b$title), b$subtitle),
      head = paste("##", b$text),
      text = b$text,
      pair = vapply(b$parts, function(part) md_table(c(part$title, ""), part$rows, "---"), ""),
      table = c(md_table(b$header, b$rows, "---:"), b$note),
      findings = vapply(b$pairs, function(pair) paste0("**", pair[1], "** ", pair[2]), ""),
      figure = c(sprintf("![%s](../figures/%s.png)", b$caption, b$name), b$caption),
      page = NULL
    )
  }))
  paste0(paste(texts, collapse = "\n\n"), "\n")
}

md_table <- function(header, rows, others) {
  lines <- c(list(header, c("---", rep(others, length(header) - 1))), rows)
  paste(vapply(lines, function(line) paste0("| ", paste(line, collapse = " | "), " |"), ""), collapse = "\n")
}

# ---------------------------------------------------------------- LaTeX

PREAMBLE <- r"(\documentclass[10pt,a4paper]{article}
\usepackage[T1]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage{lmodern,microtype}
\usepackage[margin=1.4cm,top=1.1cm,bottom=1.0cm]{geometry}
\usepackage{xcolor}
\usepackage{amsmath,booktabs,graphicx,tabularx}
\definecolor{accent}{HTML}{1F3A7A}   % headings
\pagestyle{empty}
\setlength{\parindent}{0pt}
\newcolumntype{L}{>{\raggedright\arraybackslash}X}
\renewcommand{\arraystretch}{1.1}
\newcommand{\head}[1]{\vspace{5pt}{\large\bfseries\color{accent} #1}\par\vspace{-3pt}{\color{accent}\rule{\linewidth}{0.6pt}}\par\vspace{2pt}})"

#' Plain text with **bold** -> LaTeX
to_tex <- function(text) {
  text <- gsub("&", "\\&", text, fixed = TRUE)
  text <- gsub("\\*\\*(.+?)\\*\\*", "\\\\textbf{\\1}", text, perl = TRUE)
  text <- gsub("\"(.+?)\"", "``\\1''", text, perl = TRUE)
  text <- gsub(" %", "\\,\\%", text, fixed = TRUE)
  signs <- c("\u00b7" = "\\textperiodcentered{}", "\u00d7" = "$\\times$", "\u2212" = "$-$", "\u2013" = "--")
  for (sign in names(signs)) text <- gsub(sign, signs[[sign]], text, fixed = TRUE)
  gsub(" = ", "~=~", text, fixed = TRUE)
}

as_latex <- function(blocks) {
  body <- unlist(lapply(blocks, function(b) {
    switch(class(b),
      title = paste0("{\\LARGE\\bfseries\\color{accent} ", to_tex(b$title), "}\\par\\vspace{2pt}\n{\\small ", paste(to_tex(b$subtitle), collapse = "\\\\\n"), "}\\par"),
      head = paste0("\\head{", to_tex(b$text), "}"),
      text = paste0("{\\small ", to_tex(b$text), "\\par}"),
      pair = paste0("{\\footnotesize\n", tex_setup(b$parts[[1]]), "\\hfill\n", tex_setup(b$parts[[2]]), "\\par}"),
      table = paste0("\\vspace{3pt}{\\footnotesize\\setlength{\\tabcolsep}{4.5pt}\n", tex_table(b$header, b$rows), "\\par",
                     if (!is.null(b$note)) paste0("\\vspace{2pt}\n", to_tex(b$note), "\\par"), "}"),
      findings = paste(vapply(b$pairs, function(pair) {
        paste0("{\\small\\textbf{\\color{accent}", to_tex(pair[1]), "} ", to_tex(pair[2]), "\\par}\\vspace{2pt}")
      }, ""), collapse = "\n"),
      figure = paste0("\\begin{center}\\includegraphics[width=", b$width, "\\linewidth]{../figures/", b$name,
                      ".png}\\\\[-1pt]{\\footnotesize ", to_tex(b$caption), "}\\end{center}"),
      page = "\\newpage"
    )
  }))
  paste0("% Source of ", REPORT_NAME, ".pdf, made by scripts/make_report.R: change the text in R/report.R.\n", PREAMBLE,
         "\n\n\\begin{document}\n\n", paste(body, collapse = "\n\n"), "\n\n\\end{document}\n")
}

tex_row <- function(cells) paste(paste(vapply(cells, to_tex, ""), collapse = " & "), "\\\\")

tex_setup <- function(part) {
  paste0("\\begin{minipage}[t]{0.485\\linewidth}\n\\begin{tabularx}{\\linewidth}[t]{@{}lL@{}}\n",
         "\\multicolumn{2}{@{}l}{\\textbf{\\color{accent}", to_tex(part$title), "}} \\\\\n\\midrule\n",
         paste(vapply(part$rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabularx}\n\\end{minipage}")
}

tex_table <- function(header, rows) {
  names <- paste(sprintf("\\textbf{\\color{accent}%s}", vapply(header, to_tex, "")), collapse = " & ")
  paste0("\\begin{tabular}[t]{@{}l", strrep("r", length(header) - 1), "@{}}\n", names, " \\\\\n\\midrule\n",
         paste(vapply(rows, tex_row, ""), collapse = "\n"), "\n\\bottomrule\n\\end{tabular}")
}
