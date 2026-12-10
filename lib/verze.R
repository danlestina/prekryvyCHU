# Jediny autoritativni identifikator release; historicke verze patri do CHANGELOG.
VERZE <- "0.6.5.17"
verze_gitu <- function(koren) {
  env_sha <- Sys.getenv("GITHUB_SHA", unset="")
  if (grepl("^[a-fA-F0-9]{40}$", env_sha)) return(substr(tolower(env_sha), 1L, 12L))
  git <- Sys.which("git")
  if (!nzchar(git)) return("NEZJISTENO")
  out <- suppressWarnings(tryCatch(system2(git,
    c("-C", shQuote(normalizePath(koren, winslash="/", mustWork=TRUE)),
      "rev-parse", "--short=12", "HEAD"), stdout=TRUE, stderr=FALSE),
    error=function(e) character()))
  if (length(out) != 1L || !grepl("^[a-fA-F0-9]{7,40}$", out[1L])) return("NEZJISTENO")
  dirty <- suppressWarnings(tryCatch(system2(git,
    c("-C", shQuote(normalizePath(koren, winslash="/", mustWork=TRUE)),
      "status", "--porcelain", "--untracked-files=no"), stdout=TRUE, stderr=FALSE),
    error=function(e) character()))
  paste0(out[1L], if (length(dirty)) "-NECOMMITOVANE_ZMENY" else "")
}
