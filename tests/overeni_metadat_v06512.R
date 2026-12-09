#!/usr/bin/env Rscript
# Verze/githash musi byt identicke v XLSX, JSON manifestu a HTML.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)!=3L) stop("Pouziti: Rscript tests/overeni_metadat_v06512.R XLSX manifest.json index.html")
filearg <- grep("^--file=",commandArgs(trailingOnly=FALSE),value=TRUE)
root <- if(length(filearg))dirname(dirname(normalizePath(sub("^--file=","",filearg[1L]))))else getwd()
source(file.path(root,"lib","verze.R"),encoding="UTF-8")
if(!all(file.exists(args))) stop("Chybi XLSX, manifest nebo index.html")
manifest <- jsonlite::fromJSON(args[2])
met <- openxlsx::read.xlsx(args[1],sheet="Metodika",check.names=FALSE)
if(ncol(met)<2L) stop("V metodice chybi dvojice polozka/hodnota")
keys <- as.character(met[[1L]]); values <- as.character(met[[2L]])
metval <- function(key) {
  i <- which(keys==key)
  if(length(i)!=1L)stop("V Metodice chybi jedna polozka: ",key)
  values[i]
}
html <- paste(readLines(args[3],warn=FALSE,encoding="UTF-8"),collapse="\n")
before <- '<script id="build-info" type="application/json">'
parts <- strsplit(html,before,fixed=TRUE)[[1]]
if(length(parts)!=2L) stop("Chybi HTML metadata build-info")
built <- jsonlite::fromJSON(strsplit(parts[2L],'</script>',fixed=TRUE)[[1L]][1L])
if(!identical(manifest$verze,VERZE)||!identical(built$verze,VERZE)||
  !identical(metval("Verze"),VERZE))stop("Neshodna verze metadat")
if(!identical(manifest$git_commit,built$git_commit)||
  !identical(metval("Git commit zdrojoveho kodu"),built$git_commit))
  stop("Neshodny git commit metadat")
if(!identical(manifest$datum_vypoctu,built$datum_vypoctu)||
  !identical(metval("Datum a cas vypoctu"),built$datum_vypoctu))
  stop("Neshodne datum vypoctu")
if(isTRUE(manifest$test)||isTRUE(built$test))stop("Verejny vystup nese oznaceni testu")
cat("METADATA OK: verze ",VERZE,", commit ",manifest$git_commit,
    ", datum ",manifest$datum_vypoctu,"\n",sep="")
