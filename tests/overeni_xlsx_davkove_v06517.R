#!/usr/bin/env Rscript
# Rychlá nezávislá regresní kontrola dávkového zápisu hyperlinků v openxlsx.
suppressPackageStartupMessages(library(openxlsx))
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb,"Odkazy")
openxlsx::writeData(wb,"Odkazy",data.frame(kod=c("101","102","103","104"),
  nazev=c("První","Druhé","Třetí","Čtvrté"),
  prekryv=c("První překryv","Druhý překryv","Bez odkazu","Čtvrtý překryv"),
  plocha=c(1.235,2.346,3.456,4.567)))
# Dvě dávky, mezi nimi řádek bez URL. Původní text nesmí zmizet.
openxlsx::writeFormula(wb,"Odkazy",x=c(
  'HYPERLINK("https://drusop.aopk.gov.cz/ost/chrobjekty/101", "První překryv")',
  'HYPERLINK("https://drusop.aopk.gov.cz/ost/chrobjekty/102", "Druhý překryv")'),
  startCol=3,startRow=2)
openxlsx::writeFormula(wb,"Odkazy",x=
  'HYPERLINK("https://drusop.aopk.gov.cz/ost/chrobjekty/104", "Čtvrtý překryv")',
  startCol=3,startRow=5)
openxlsx::addStyle(wb,"Odkazy",openxlsx::createStyle(numFmt="0.000",fgFill="#D4E9D5"),
  rows=2:5,cols=4,gridExpand=FALSE,stack=FALSE)
out <- tempfile(fileext=".xlsx")
openxlsx::saveWorkbook(wb,out,overwrite=TRUE)
stopifnot(file.exists(out),file.info(out)$size>1000)
# Vzorce se při Excelovém otevření vyhodnocují; read.xlsx je nevrací.
tmp <- tempfile();dir.create(tmp)
unzip(out,files="xl/worksheets/sheet1.xml",exdir=tmp)
xml <- paste(readLines(file.path(tmp,"xl","worksheets","sheet1.xml"),warn=FALSE),collapse="")
stopifnot(lengths(regmatches(xml,gregexpr("HYPERLINK\\(",xml,perl=TRUE)))==3L)
stopifnot(grepl("Bez odkazu",xml,fixed=TRUE) || {
  # U sdílených řetězců je text uložen v sharedStrings.xml.
  unzip(out,files="xl/sharedStrings.xml",exdir=tmp)
  ss <- paste(readLines(file.path(tmp,"xl","sharedStrings.xml"),warn=FALSE),collapse="")
  grepl("Bez odkazu",ss,fixed=TRUE)
})
unlink(tmp,recursive=TRUE);unlink(out)
cat("XLSX DÁVKOVÉ HYPERLINKY OK: 3 vzorce, buňka bez URL zachována\n")
