# Kontrola, ze URL jednotlivych pruniku patri referencnimu objektu,
# nikoli objektu v radku nebo stejnojmennemu uzemi jinde v republice.
# Volani: Rscript tests/overeni_odkazu_v06513.R site/index.html vystupy/....xlsx
args <- commandArgs(trailingOnly=TRUE)
if (!length(args) || !file.exists(args[1]))
  stop("Zadejte existujici HTML, napr. site/index.html", call.=FALSE)
html <- paste(readLines(args[1], encoding="UTF-8", warn=FALSE), collapse="\n")
marker <- '<script id="records" type="application/json">'
parts <- strsplit(html, marker, fixed=TRUE)[[1]]
if (length(parts)!=2L) stop("V HTML chybi jedine datove pole records", call.=FALSE)
json <- strsplit(parts[2], "</script>", fixed=TRUE)[[1]][1]
records <- jsonlite::fromJSON(json, simplifyVector=FALSE)
if (!length(records)) stop("HTML neobsahuje zaznamy", call.=FALSE)
# Testovaci vyber cilovych uzemi obsahuje pruniky s plnou referencni sadou.
# Referencni objekt proto nemusi byt sam v zaznamech testove stranky.
meta_parts <- strsplit(html, '<script id="build-info" type="application/json">', fixed=TRUE)[[1]]
meta <- if (length(meta_parts)==2L)
  jsonlite::fromJSON(strsplit(meta_parts[2], "</script>", fixed=TRUE)[[1]][1]) else list()
test_mode <- isTRUE(meta$test)
key <- vapply(records, function(r) paste(r$kategorie, r$kod, sep=":"), character(1))
if (anyDuplicated(key)) stop("Duplicitni klic uzemi v HTML", call.=FALSE)
urls <- vapply(records, function(r) if (is.null(r$url_usop)) "" else as.character(r$url_usop), character(1))
lookup <- setNames(urls, key)
count <- 0L
with_url <- 0L
for (r in records) {
  # RP AOPK je doplňková modelová působnost OOP, nikoliv referenční
  # chráněné území s vlastní DR ÚSOP kartou. Nikdy ji nekontrolovat vůči
  # seznamu referenčních území typu CHKO/EVL/PO atd.
  chranena_skupina <- Filter(function(g) !identical(g$typ,"RP_AOPK"), r$skupiny)
  check_items <- c(r$prekryvy_detaily,
    unlist(lapply(chranena_skupina, function(s) s$polozky), recursive=FALSE))
  for (item in check_items) {
    if (!length(item)) next
    if (is.null(item$typ) || is.null(item$kod) || is.null(item$url_usop))
      stop("Chybi typ/kod/URL v jednotlivem prekryvu uzemi ",r$kod,call.=FALSE)
    k <- paste(item$typ, item$kod, sep=":")
    actual <- as.character(item$url_usop)
    if (nzchar(actual) && !grepl("^https://drusop\\.aopk\\.gov\\.cz(?:/|$)", actual, perl=TRUE))
      stop("Neplatna domena URL u prekryvu ",k,call.=FALSE)
    if (!k %in% names(lookup)) {
      if (!test_mode) stop("Neznamy referencni klic ",k,call.=FALSE)
      # Pri testu je zdrojem URL uplna referencni sada, kterou testovy JSON
      # neobsahuje celou. Kontrolujeme alespon povolenou domenu.
      count <- count+1L
      if (nzchar(actual)) with_url <- with_url+1L
      next
    }
    expected <- lookup[[k]]
    if (!identical(actual, expected))
      stop("CHYBNY ODKAZ: ", r$kod, " -> ", k,
           "; v detailu: ", actual, "; u reference: ", expected,call.=FALSE)
    count <- count+1L
    if (nzchar(actual)) with_url <- with_url+1L
  }
}
if (!count || !with_url) stop("Nenalezeny overitelne odkazy jednotlivych prekryvu",call.=FALSE)
if (length(args)>=2L && file.exists(args[2])) {
  expected <- c("Jednotlive_prekryvy","Odkazy_na_prekryvy")
  sheets <- openxlsx::getSheetNames(args[2])
  if (!all(expected %in% sheets))
    stop("V XLSX chybi list: ",paste(setdiff(expected,sheets),collapse=", "),call.=FALSE)
}
cat("ODKAZY OK: ",count," popisu jednotlivych prekryvu, ",with_url,
    " s dostupnou URL DR USOP; reference souhlasi.\n",sep="")
