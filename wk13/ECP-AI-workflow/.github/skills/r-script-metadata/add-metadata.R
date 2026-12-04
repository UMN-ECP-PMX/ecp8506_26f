#!/usr/bin/env Rscript
# Prepend a metadata header (project, path, author, date created) to R scripts.
# Usage (from project root): Rscript .github/skills/r-script-metadata/add-metadata.R [files...]

args <- commandArgs(trailingOnly = TRUE)
files <- if (length(args)) args else list.files("scripts", "\\.[Rr]$", recursive = TRUE, full.names = TRUE)

toml <- if (file.exists("rproj.toml")) readLines("rproj.toml") else character()
name_line <- grep("^\\s*name\\s*=", toml, value = TRUE)[1]
project <- if (!is.na(name_line)) gsub("^[^\"]*\"|\".*$", "", name_line) else basename(getwd())

author <- trimws(suppressWarnings(system("git config user.name", intern = TRUE, ignore.stderr = TRUE)))
if (!length(author) || !nzchar(author[1])) {
  author <- trimws(strsplit(system("getent passwd $USER", intern = TRUE), ":")[[1]][5])
}
author <- sub(",.*$", "", author[1])
if (is.na(author) || !nzchar(author)) stop("Cannot determine author; set git config user.name")

rule <- strrep("-", 66)
for (f in files) {
  lines <- readLines(f, warn = FALSE)
  if (any(grepl("^#\\s*Project:", head(lines, 10)))) {
    message("skip (has header): ", f)
    next
  }
  header <- c(
    paste("#", rule),
    paste("# Project: ", project),
    paste("# Path:    ", sub("^\\./", "", f)),
    paste("# Author:  ", author),
    paste("# Created: ", format(file.mtime(f), "%Y-%m-%d")),
    paste("#", rule),
    ""
  )
  writeLines(c(header, lines), f)
  message("added: ", f)
}
