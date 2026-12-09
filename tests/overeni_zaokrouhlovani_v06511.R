#!/usr/bin/env Rscript
# Regresni test v0.6.5.11: jednotne zaokrouhlovani hlavniho Excelu i webu.
# Bez parametru testuje jen matematiku, bez GIS, internetu a cteni XLSX.
# S parametry: Rscript tests/overeni_zaokrouhlovani_v06511.R test_v06511.xlsx site/index.html
argv <- commandArgs(trailingOnly=TRUE)
allargs <- commandArgs(trailingOnly=FALSE)
fa <- grep("^--file=",allargs,value=TRUE)
script_dir <- if(length(fa)) dirname(normalizePath(sub("^--file=","",fa[1L]))) else getwd()
root <- normalizePath(file.path(script_dir,".."),mustWork=TRUE)
source(file.path(root,"lib","formatovani_cisel.R"),local=FALSE,encoding="UTF-8")
inputs <- c(1111111.111111,1.1111111111,0.000011111111,11.11111111111111,1234.56789,604,4,0)
expected <- c("1111111","1.111","0.00001111","11.11","1235","604","4","0")
actual <- vapply(inputs,format_4platne,character(1))
if(!identical(actual,expected)) stop("Nesedí základní test: ",paste(actual,collapse=" | "))
if(!identical(vapply(zaokrouhli_4platne(inputs),format_4platne,character(1)),expected))
  stop("Numerický výstup se liší od kanonického zobrazení")
if(!identical(as.integer(desetinna_4platne(zaokrouhli_4platne(inputs))),
  c(0L,3L,8L,2L,0L,0L,0L,0L))) stop("Nesedí počet desetinných míst pro XLSX")
cat("OK: jednotné zaokrouhlování a počty desetinných míst pro XLSX\n")
if(length(argv)) {
  if(length(argv)<2)stop("Zadejte cestu k XLSX a vygenerovanému site/index.html")
  xlsx <- argv[1]; html <- argv[2]
  if(!file.exists(xlsx) || !file.exists(html)) stop("Není dostupný výstup XLSX nebo HTML")
  if(!requireNamespace("openxlsx",quietly=TRUE) || !requireNamespace("jsonlite",quietly=TRUE))
    stop("Chybí openxlsx/jsonlite")
  normal <- function(df) {
    names(df) <- vapply(names(df),function(s) {
      if(grepl("\\[[^]]+\\]$",s))sub("^.*\\[([^]]+)\\]$","\\1",s) else s
    },character(1))
    df
  }
  wide <- normal(openxlsx::read.xlsx(xlsx,sheet="Souhrn_po_uzemich",check.names=FALSE))
  de <- normal(openxlsx::read.xlsx(xlsx,sheet="Jednotlive_prekryvy",check.names=FALSE))
  su <- normal(openxlsx::read.xlsx(xlsx,sheet="Souhrn_po_kategoriich",check.names=FALSE))
  if(!all(c("klic","plocha_ha") %in% names(wide)))stop("Chybi sloupce v Souhrn_po_uzemich")
  if(!all(c("klic","prekryv_kategorie","prekryv_m2","prekryv_pct") %in% names(de)))stop("Chybi sloupce v Jednotlive_prekryvy")
  if(!all(c("klic","prekryv_kategorie","plocha_m2","podil_pct","pocet_uzemi") %in% names(su)))stop("Chybi sloupce v Souhrn_po_kategoriich")
  if(!all(format_4platne(wide$plocha_ha[1]) == format_4platne(zaokrouhli_4platne(wide$plocha_ha[1]))))stop("Chyba plochy")
  # V hlavním Excelu musí být všechny numerické výměry už kanonicky zaokrouhlené.
  metric <- grep("(^plocha_ha$|_prekryv_(ha|pct)$)",names(wide),value=TRUE)
  for(col in metric){
    x <- as.numeric(wide[[col]])
    if(any(x!=zaokrouhli_4platne(x),na.rm=TRUE))
      stop("Hlavni Excel nema kanonicke hodnoty v ",col)
  }
  # U jednoho pruniku výměra v závorkách, kategorii i souhrnu musí souhlasit.
  single <- su[su$pocet_uzemi==1,,drop=FALSE]
  dk <- paste(de$klic,de$prekryv_kategorie,sep="\\r")
  sk <- paste(single$klic,single$prekryv_kategorie,sep="\\r")
  di <- match(sk,dk)
  if(anyNA(di))stop("Chybi detail pro jediny prunik")
  wi <- match(single$klic,wide$klic)
  if(anyNA(wi))stop("Chybi cilova lokalita v souhrnu")
  for(i in seq_len(nrow(single))){
    cat <- single$prekryv_kategorie[i]
    if(!all(c(paste0(cat,"_prekryv_ha"),paste0(cat,"_prekryv_pct")) %in% names(wide)))stop("Chybí hodnoty ",cat)
    a <- wide[[paste0(cat,"_prekryv_ha")]][wi[i]]
    p <- wide[[paste0(cat,"_prekryv_pct")]][wi[i]]
    if(!isTRUE(all.equal(a,zaokrouhli_4platne(de$prekryv_m2[di[i]]/10000))) ||
       !isTRUE(all.equal(p,zaokrouhli_4platne(de$prekryv_pct[di[i]]))))
      stop("Rozdil hlavniho souhrnu a detailu u ",single$klic[i]," / ",cat)
  }
  # HTML obsahuje přímo JSON. Počet a kanonické hodnoty musí být shodné s XLSX.
  raw <- paste(readLines(html,warn=FALSE,encoding="UTF-8"),collapse="\n")
  start <- '<script id="records" type="application/json">'
  sections <- strsplit(raw,start,fixed=TRUE)[[1]]
  if(length(sections)!=2L)stop("Chybí vložený JSON webu")
  json <- strsplit(sections[2],"</script>",fixed=TRUE)[[1]][1]
  records <- jsonlite::fromJSON(json,simplifyVector=FALSE)
  if(length(records)!=nrow(wide))stop("Rozdílný počet lokalit XLSX a web")
  record_key <- vapply(records,function(x)paste0(x$kategorie,":",x$kod),character(1))
  for(i in seq_len(nrow(wide))){
    id <- match(wide$klic[i],record_key)
    if(is.na(id))stop("Chybi zaznam webu pro ",wide$klic[i])
    if(!isTRUE(all.equal(as.numeric(records[[id]]$plocha),as.numeric(wide$plocha_ha[i]))))
      stop("Rozdíl celkové výměry web/XLSX: ",wide$klic[i])
    for(g in records[[id]]$skupiny){
      a <- wide[[paste0(g$typ,"_prekryv_ha")]][i]
      p <- wide[[paste0(g$typ,"_prekryv_pct")]][i]
      if(!isTRUE(all.equal(as.numeric(g$ha),as.numeric(a))) ||
         !isTRUE(all.equal(as.numeric(g$pct),as.numeric(p))))
        stop("Rozdíl web/XLSX: ",wide$klic[i]," / ",g$typ)
    }
  }
  cat("OK: ",nrow(wide)," území; ",nrow(single)," samostatných průniků; identické hodnoty webu a Excelu\n",sep="")
}
