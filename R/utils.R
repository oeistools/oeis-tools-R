# SPDX-License-Identifier: MIT
# Organization: MathOpenTools
# Copyright (c) 2026 Enrique Pérez Herrero
#' OEIS URL constant
#' @rdname oeis_url
#' @keywords internal
OEIS_URL <- "https://oeis.org"

.OEIS_USER_AGENT <- paste0(
  "oeis.tools R package ",
  "(https://github.com/MathOpenTools/oeis-tools-R)"
)

# Perform a GET request; network/HTTP failures are re-raised with an
# informative message naming the URL.
#' @noRd
.oeis_perform <- function(url, timeout = 10) {
  request <- httr2::request(url) |>
    httr2::req_user_agent(.OEIS_USER_AGENT) |>
    httr2::req_timeout(timeout)

  tryCatch(httr2::req_perform(request), error = function(e) {
    stop(
      "Could not retrieve ", url, " from the OEIS (",
      conditionMessage(e),
      "). Check your internet connection or try again later.",
      call. = FALSE
    )
  })
}

# GET url as text; raises on HTTP/network failure, caller decides whether to
# catch it.
#' @noRd
.oeis_get_text <- function(url, timeout = 10) {
  httr2::resp_body_string(.oeis_perform(url, timeout = timeout))
}

# GET url as raw bytes (e.g. OEIS graph PNGs); raises on failure.
#' @noRd
.oeis_get_raw <- function(url, timeout = 10) {
  httr2::resp_body_raw(.oeis_perform(url, timeout = timeout))
}

# log10(abs(value)); approximated via leading decimal digits when value
# overflows double precision (base-10 analogue of the bit-shift trick the
# Python port uses for out-of-range Python ints).
#' @noRd
.safe_log10_abs <- function(value) {
  magnitude <- abs(value)
  as_double <- as.numeric(magnitude)

  if (is.finite(as_double)) {
    return(log10(as_double))
  }

  digits <- as.character(magnitude)
  n_digits <- nchar(digits)
  lead_width <- min(15L, n_digits)
  lead <- as.numeric(substr(digits, 1, lead_width))
  shift <- n_digits - lead_width

  log10(lead) + shift
}

#' Check whether the OEIS web service is reachable
#'
#' Sends a small request to the OEIS search API. Useful to guard code that
#' needs the network, since the OEIS may be down or may refuse requests from
#' some hosts (for example, cloud or continuous-integration servers).
#'
#' @param timeout Numeric timeout in seconds
#'
#' @return `TRUE` if the OEIS answered successfully, `FALSE` otherwise
#'
#' @examples
#' oeis_available()
#'
#' @export
oeis_available <- function(timeout = 5) {
  tryCatch(
    {
      .oeis_perform(oeis_url("A000045", fmt = "json"), timeout = timeout)
      TRUE
    },
    error = function(e) FALSE
  )
}

#' Check if an OEIS ID is valid
#'
#' Validates that the OEIS ID follows the format: A followed by exactly 6
#' digits
#'
#' @param oeis_id Character string to validate
#'
#' @return Logical TRUE if valid, FALSE otherwise
#'
#' @examples
#' check_id("A000045") # TRUE
#' check_id("invalid") # FALSE
#'
#' @export
check_id <- function(oeis_id) {
  if (!is.character(oeis_id)) {
    return(FALSE)
  }
  grepl("^A\\d{6}$", oeis_id)
}

#' Generate OEIS b-file filename
#'
#' @param oeis_id Character string (e.g., "A000045")
#'
#' @return Character string (e.g., "b000045.txt")
#'
#' @examples
#' oeis_bfile("A000045")
#'
#' @export
oeis_bfile <- function(oeis_id) {
  if (!check_id(oeis_id)) {
    stop("Invalid OEIS ID: ", oeis_id)
  }
  digits <- substr(oeis_id, 2, 7)
  paste0("b", digits, ".txt")
}

#' Generate OEIS URL
#'
#' @param oeis_id Character string (e.g., "A000045")
#' @param fmt Character string: "json", "text", "bfile", "graph", or NULL
#'
#' @return Character string containing the URL
#'
#' @examples
#' oeis_url("A000045")
#' oeis_url("A000045", fmt = "json")
#'
#' @export
oeis_url <- function(oeis_id, fmt = NULL) {
  base_url <- OEIS_URL

  if (is.null(fmt)) {
    return(paste0(base_url, "/", oeis_id))
  }

  fmt <- tolower(trimws(as.character(fmt)))

  switch(fmt,
    json = paste0(base_url, "/search?q=id:", oeis_id, "&fmt=json"),
    text = paste0(base_url, "/search?q=id:", oeis_id, "&fmt=text"),
    bfile = paste0(base_url, "/", oeis_id, "/", oeis_bfile(oeis_id)),
    graph = paste0(base_url, "/", oeis_id, "/graph?png=1"),
    paste0(base_url, "/", oeis_id)
  )
}

#' Get OEIS keyword description
#'
#' @param keyword_tag Character string
#'
#' @return Character string with description or NULL
#'
#' @examples
#' oeis_keyword_description("core")
#' oeis_keyword_description("nonn")
#'
#' @export
oeis_keyword_description <- function(keyword_tag) {
  keyword_map <- list(
    base = "Sequence is dependent on the numeral base used.",
    bref = "Sequence is too short to do any analysis with.",
    cofr = "A continued fraction expansion of a number.",
    cons = "A decimal expansion of a number (occasionally another base).",
    core = "A fundamental sequence.",
    dead = paste0(
      "An erroneous or duplicated sequence kept with ",
      "pointers to correct versions."
    ),
    dumb = "An unimportant sequence.",
    easy = "It is easy to produce terms of this sequence.",
    eigen = "An eigensequence: a fixed sequence under some transformation.",
    fini = "A confirmed finite sequence.",
    frac = "Numerators or denominators of a sequence of rational numbers.",
    full = "The full sequence is given (implies the sequence is finite).",
    hard = paste0(
      "Next term is not known and may be hard to find; ",
      "more terms are requested."
    ),
    hear = "Graph audio is considered particularly interesting or beautiful.",
    less = paste0(
      "Less interesting sequence and less likely to be the ",
      "intended target."
    ),
    look = "Graph visual is considered particularly interesting or beautiful.",
    more = "More terms are needed; extension requested.",
    mult = "Multiplicative sequence: a(m*n)=a(m)*a(n) for gcd(m,n)=1.",
    nice = "An exceptionally nice sequence.",
    nonn = paste0(
      "Displayed terms are nonnegative (later terms may ",
      "still become negative)."
    ),
    obsc = "Obscure sequence; better description needed.",
    sign = "Sequence contains negative numbers.",
    tabf = "Irregular array read row by row.",
    tabl = "Regular array read row by row.",
    unkn = "Definition or context is not known.",
    walk = "Counts walks or self-avoiding paths.",
    word = "Depends on words in some language.",
    allocated = paste0(
      "A-number allocated for a contributor; entry not ",
      "ready to go live."
    ),
    changed = "Older entry modified within the last two weeks.",
    `new` = "New entry, added or modified within roughly the last two weeks.",
    probation = paste0(
      "Included provisionally and may be deleted at editor ",
      "discretion."
    ),
    recycled = "A proposed entry was rejected and the A-number is reused.",
    uned = "Not edited; entry still needs editorial review."
  )

  if (is.null(keyword_tag)) {
    return(NULL)
  }
  tag <- tolower(trimws(as.character(keyword_tag)))
  if (tag == "") {
    return(NULL)
  }
  keyword_map[[tag]]
}

#' Extract OEIS IDs from text
#'
#' @param text Character string to search
#'
#' @return Character vector of OEIS IDs
#'
#' @examples
#' extract_oeis_ids("Cf. A000045, A000032 and A000045.")
#'
#' @export
extract_oeis_ids <- function(text) {
  if (is.null(text) || length(text) == 0) {
    return(character(0))
  }
  matches <- regmatches(text, gregexpr("A\\d{6}", text))
  unique(unlist(matches))
}
