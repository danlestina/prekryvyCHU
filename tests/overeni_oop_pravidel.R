#!/usr/bin/env Rscript
# Test sdilenych OOP kompetencnich pravidel na umelych geometriich.
# Test nevola REST a nepouziva skutecna chranena uzemi.
suppressPackageStartupMessages(library(sf))
fa <- grep("^--file=", commandArgs(trailingOnly=FALSE), value=TRUE)
root <- if(length(fa)) dirname(dirname(normalizePath(sub("^--file=","",fa[1L])))) else getwd()
source(file.path(root,"lib","pusobnost_oop.R"), encoding="UTF-8")
rect <- function(x1,y1,x2,y2) st_polygon(list(matrix(c(
 x1,y1,x2,y1,x2,y2,x1,y2,x1,y1),ncol=2,byrow=TRUE)))
layer <- function(kody,kat,geoms) st_sf(KOD=kody,KAT=kat,
 geometry=do.call(st_sfc,c(geoms,list(crs=5514))))
area <- function(x) sum(as.numeric(st_area(x)))
# Zdanlive nesmyslne nazvy zamerne overuji, ze se od roku 2026
# kompetence NEODVOZUJI z ceskeho textu nazvu.
vzchu <- layer(c("43","42","42","66"),c("CHKO","NP","OP","NP"),
 list(rect(0,0,10,10),rect(6,0,8,10),rect(8,0,9,10),rect(20,0,30,10)))
vazba <- oop_op_np(vzchu)
stopifnot(nrow(vazba$op)==1L, identical(oop_kody(vazba$op),"42"),
  oop_sprava_np("42")=="Správa Národního parku Šumava",
  identical(oop_kody(oop_specialni_chko(vzchu)),"43"))
# Jak operacni model, tak diagnostika musi pracovat se stejnou OP NP.
op_pridelen <- sf::st_geometry(vazba$op)
stopifnot(abs(area(op_pridelen)-10)<1e-7)
# Pro test masky: CHKO + OP NPR 4 m2, ale NP, OP NP a VU se odecitaji.
# Vypoctovy model OOP ma primarne Ujezd > NP vc. OP > RP > KU.
chko_geom <- sf::st_geometry(vzchu[1,,drop=FALSE])
np_geom <- sf::st_geometry(vzchu[2,,drop=FALSE])
vu_geom <- st_sfc(rect(0,0,1,10),crs=5514)
bez_aopk <- st_union(c(np_geom,op_pridelen,vu_geom))
mask <- suppressWarnings(st_difference(chko_geom,bez_aopk))
stopifnot(abs(area(mask)-60)<1e-7)
# Priorita OOP nad fiktivnim pruhem 100 m2 bez dvojiho prirazeni.
make_oop <- function(typ,p) st_sf(oop_typ=typ,geometry=st_sfc(p,crs=5514))
stages <- oop_stadia(
  make_oop("UJEZDNI_URAD",rect(0,0,1,10)),
  make_oop("SPRAVA_NP",rect(6,0,9,10)),
  make_oop("AOPK_RP",rect(1,0,6,10)),
  make_oop("AOPK_RP_NEURCENO",rect(9,0,10,10)),
  make_oop("KRAJSKY_URAD",rect(0,0,10,10)))
stopifnot(identical(vapply(stages,function(z) z$oop_typ[1L],character(1)),
 c("UJEZDNI_URAD","SPRAVA_NP","AOPK_RP","AOPK_RP_NEURCENO","KRAJSKY_URAD")))
rest <- st_sfc(rect(0,0,10,10),crs=5514)
assigned <- numeric(length(stages))
for(i in seq_along(stages)) {
 hit <- suppressWarnings(st_intersection(rest,st_geometry(stages[[i]])))
 assigned[i] <- area(hit)
 rest <- suppressWarnings(st_difference(rest,st_geometry(stages[[i]])))
}
stopifnot(all(abs(assigned-c(10,30,50,10,0))<1e-7))
# V CHKO se nesmi zbyvajici 'mezera RP' zapsat krajskemu uradu.
stopifnot(assigned[5L]==0)
# Nesparovane OP NP MUSI selhat: jinak by urad byl hadan podle nazvu.
chyba <- vzchu
chyba$KOD[3] <- "NEZNAMY_KOD"
stopifnot(inherits(try(oop_op_np(chyba),silent=TRUE),"try-error"))
cat("OOP KOMPETENCNI REGRESE OK: kody USOP, OP NP, priorita, bez KU v CHKO, fail-safe\n")
