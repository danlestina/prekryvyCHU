#!/usr/bin/env Rscript
# v0.6.5.15: Geograficke obvody RP AOPK na CELEM uzemi CR.
# Soubor historicky pojmenovan v06514; jeho obsah testuje nove pravidlo.
source('lib/rp_aopk_prehled.R',encoding='UTF-8')
source('lib/formatovani_cisel.R',encoding='UTF-8')
expect_error <- function(expr) {
  e <- tryCatch({force(expr);NULL},error=function(e)e)
  stopifnot(inherits(e,'error'))
}
# Souhrn srovnavame se zaokrouhlenym souctem PRESNYCH detailnich hodnot.
# Limit nepokryte plochy se testuje zvlast z presnych podilu, nikoliv ze
# zaokrouhlenych 99,99 %. Vlastni geometricky vypocet ma prisnejsi
# kontrolu plochy v m2 i procentech (lib/rp_aopk_prehled.R).
shoda_rp_radku <- function(count, sum_m2, raw_pct,
                          actual_count, actual_ha, actual_pct) {
  ocek_ha <- zaokrouhli_4platne(sum_m2/10000)
  ocek_pct <- zaokrouhli_4platne(raw_pct)
  pokryti_ok <- is.finite(raw_pct) && raw_pct <= 100+1e-7 &&
    (100-raw_pct) <= 0.01+1e-8
  isTRUE(count == actual_count) &&
    isTRUE(all.equal(as.numeric(actual_ha),ocek_ha)) &&
    isTRUE(all.equal(as.numeric(actual_pct),ocek_pct)) && pokryti_ok
}
# Jeden RP patri i do NP a vojenskeho ujezdu, bez ohledu na OOP.
fake <- data.frame(klic=c('NPR:1','NPR:1','NP:2','VOJ_UJEZD:3','EVL:4'),
  rp_id=c('RA','RB','RA','RB','RA'),
  rp_nazev=c('RP A','RP B','RP A','RP B','RP A'),
  plocha_m2=c(500,500,1000,1000,1000),stringsAsFactors=FALSE)
keys <- c('NPR:1','NP:2','VOJ_UJEZD:3','EVL:4')
res <- rp_aopk_prehled(fake,keys,rep(1000,4))
stopifnot(identical(unname(res$pocet),c(2L,1L,1L,1L)),
  all(unname(res$plocha_m2)==1000), all(unname(res$podil_pct)==100),
  nrow(res$zaznamy)==5L)
expect_error(rp_aopk_prehled(rbind(fake,fake[1,]),keys,rep(1000,4)))
expect_error(rp_aopk_prehled(fake,keys,c(900,1000,1000,1000)))
expect_error(rp_aopk_prehled(fake[-3,],keys,rep(1000,4)))
expect_error(rp_aopk_prehled(fake,keys,c(1000,0,1000,1000)))

# Skutecny GIS test dvou syntetickych RP s malymi cilovymi uzemimi.
# Neni zde ZADNA maska OOP, tudiz muzeme testovat NP i VU.
if (!requireNamespace('sf',quietly=TRUE)) stop('Pro GIS regresni test je nutne sf')
rect <- function(x0,y0,x1,y1) sf::st_polygon(list(rbind(c(x0,y0),c(x1,y0),c(x1,y1),c(x0,y1),c(x0,y0))))
crs <- 5514L
r <- sf::st_sf(NAZEV_RP=c('RP A','RP B'),ZKRATKA_RP=c('RA','RB'),
  geometry=sf::st_sfc(rect(0,0,10,20),rect(10,0,20,20),crs=crs))
c <- sf::st_sf(klic=keys,geometry=sf::st_sfc(
  rect(5,0,15,10),rect(0,0,10,10),rect(10,0,20,10),rect(0,10,10,20),crs=crs))
prun <- rp_aopk_pruniky_sf(c,r)
gis <- rp_aopk_prehled(prun,keys,rep(100,4))
stopifnot(identical(unname(gis$pocet),c(2L,1L,1L,1L)),
  all(abs(unname(gis$plocha_m2)-100)<1e-8),
  all(abs(unname(gis$podil_pct)-100)<1e-8))
# Zmenit na nepokryte NP, ktere musi zabranit publikaci.
r_bad <- r[1,,drop=FALSE]
expect_error(rp_aopk_prehled(rp_aopk_pruniky_sf(c,r_bad),keys,rep(100,4)))
cat('RP: uzemni obvody pokryvaji NPR, NP, VU i EVL bez filtru OOP; fail-safe OK\n')

# Regrese skutecneho padu OP_PR:2127: realne pokryti 99,994 % se po
# 4-platnem zaokrouhleni zobrazi jako 99,99 %. Porovnani abs(99.99-100)>0.01
# kvuli binarni aritmetice chybne vraci TRUE.
regrese_raw_pct <- 99.994
regrese_summary_pct <- zaokrouhli_4platne(regrese_raw_pct)
stopifnot(identical(unname(regrese_summary_pct), 99.99),
          shoda_rp_radku(1L,9571,regrese_raw_pct,1L,0.9571,99.99),
          !shoda_rp_radku(1L,9571,regrese_raw_pct,1L,0.9571,99.98),
          !shoda_rp_radku(1L,9571,99.98,1L,0.9571,99.98),
          100-regrese_raw_pct < 0.01,
          abs(99.99-100)>0.01)
cat('RP: regrese 99,99 % a nezavisleho presneho pokryti OK\n')

# Volitelny audit po uplnem prepocitu: nezavisly detail RP vs hlavni XLSX a web.
argv <- commandArgs(trailingOnly=TRUE)
if (length(argv)) {
  if(length(argv)!=2L || !all(file.exists(argv)))
    stop('Pouziti: Rscript tests/overeni_vyberu_rp_v06514.R [XLSX index.html]')
  if (!requireNamespace('openxlsx',quietly=TRUE) || !requireNamespace('jsonlite',quietly=TRUE))
    stop('Pro kontrolu XLSX/HTML je nutny openxlsx a jsonlite')
  normalize <- function(df){
    names(df) <- vapply(names(df),function(x)
      if(grepl('\\[[^]]+\\]$',x)) sub('^.*\\[([^]]+)\\]$','\\1',x) else x,character(1))
    df
  }
  wide <- normalize(openxlsx::read.xlsx(argv[1],sheet='Souhrn_po_uzemich',check.names=FALSE))
  det <- normalize(openxlsx::read.xlsx(argv[1],sheet='RP_uzemni_obvody',check.names=FALSE))
  required <- c('klic','rp_id','rp_nazev','plocha_m2','podil_pct')
  if(!all(required %in% names(det)))stop('Chybi novy nezavisly detail RP')
  if(!all(c('klic','RP_AOPK_pocet','RP_AOPK_prekryv_ha','RP_AOPK_prekryv_pct','plocha_ha') %in% names(wide)))
    stop('Chybi RP AOPK v hlavnim XLSX')
  idx <- split(seq_len(nrow(det)),det$klic)
  html <- paste(readLines(argv[2],warn=FALSE,encoding='UTF-8'),collapse='\n')
  marker <- '<script id="records" type="application/json">'
  parts <- strsplit(html,marker,fixed=TRUE)[[1]]
  if(length(parts)!=2L)stop('Chybi JSON v HTML')
  j <- strsplit(parts[2],'</script>',fixed=TRUE)[[1]][1]
  records <- jsonlite::fromJSON(j,simplifyVector=FALSE)
  lookup <- setNames(records,vapply(records,function(z)paste(z$kategorie,z$kod,sep=':'),character(1)))
  for(i in seq_len(nrow(wide))) {
    key <- as.character(wide$klic[i]); ii <- idx[[key]]
    count <- length(ii)
    # Soucet presnych ploch i podilu Z NEZAVISLEHO DETAILU RP; neporovnavat
    # zaokrouhlenych 99,99 % proti presne 100 %.
    sum_m2 <- if(count) sum(as.numeric(det$plocha_m2[ii])) else 0
    raw_pct <- if(count) sum(as.numeric(det$podil_pct[ii])) else 0
    ha <- zaokrouhli_4platne(sum_m2/10000)
    pct <- zaokrouhli_4platne(raw_pct)
    actual_ha <- as.numeric(wide$RP_AOPK_prekryv_ha[i])
    actual_pct <- as.numeric(wide$RP_AOPK_prekryv_pct[i])
    actual_count <- as.numeric(wide$RP_AOPK_pocet[i])
    if (!shoda_rp_radku(count,sum_m2,raw_pct,actual_count,actual_ha,actual_pct))
      stop(sprintf(paste0('RP OBVODY: neshoda u %s: pocet detail/souhrn %s/%s; ',
                          'plocha detail/souhrn %s/%s ha; ',
                          'podil presny/zaokrouhleny/souhrn %s/%s/%s %%; ',
                          'nepokryto %s procentniho bodu'),
                   key, count, actual_count, signif(ha,10), signif(actual_ha,10),
                   signif(raw_pct,12), signif(pct,10), signif(actual_pct,10),
                   signif(100-raw_pct,12)))
    record <- lookup[[key]]; if(is.null(record))stop('Web nema uzemi ',key)
    group <- Filter(function(x)identical(x$typ,'RP_AOPK'),record$skupiny)
    if(length(group)!=1L || length(record$rp_aopk_detaily)!=count ||
       group[[1]]$pocet!=count ||
       !isTRUE(all.equal(as.numeric(group[[1]]$ha),as.numeric(wide$RP_AOPK_prekryv_ha[i]))) ||
       !isTRUE(all.equal(as.numeric(group[[1]]$pct),as.numeric(wide$RP_AOPK_prekryv_pct[i]))))
      stop('RP OBVODY: web a XLSX nesouhlasi u ',key)
  }
  cat('RP OBVODY: hlavni Excel, detail RP a JSON webu souhlasi pro ',nrow(wide),' uzemi\n',sep='')
}
