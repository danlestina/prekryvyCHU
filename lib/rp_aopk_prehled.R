# UZEMNI OBVODY RP AOPK – nezavisle na pusobnosti AOPK jako OOP.
# Verejny doplnkovy prekryv musi vychazet z CELÉ vrstvy RP AOPK (AOPK/16),
# vcetne NP, ochrannych pasem, vojenskych ujezdu a uzemi krajskeho uradu.
# Vysledky OOP se zde vubec nepouzivaji.

# Cista agregacni funkce; testovatelna bez GIS a bez balicku sf.
rp_aopk_prehled <- function(pruniky, cilove_klice, cilove_plochy_m2,
                            max_gap_m2=10000, max_gap_pct=0.01) {
  required <- c('klic','rp_id','rp_nazev','plocha_m2')
  if (!is.data.frame(pruniky) || !all(required %in% names(pruniky)))
    stop('RP OBVODY: neplatny seznam plosnych pruniku')
  if (length(cilove_klice)!=length(cilove_plochy_m2) || anyDuplicated(cilove_klice) ||
      anyNA(cilove_klice) || any(!nzchar(cilove_klice)) ||
      any(!is.finite(cilove_plochy_m2) | cilove_plochy_m2 <= 0))
    stop('RP OBVODY: neplatny seznam cilovych uzemi a jejich ploch')
  if (!is.finite(max_gap_m2) || !is.finite(max_gap_pct) ||
      max_gap_m2 < 0 || max_gap_pct < 0) stop('RP OBVODY: neplatne meze nepokryte plochy')
  if (nrow(pruniky)) {
    if (anyNA(pruniky[,required]) || any(!nzchar(pruniky$rp_id)) ||
        any(!nzchar(pruniky$rp_nazev)) ||
        any(!is.finite(pruniky$plocha_m2) | pruniky$plocha_m2 <= 0) ||
        !all(pruniky$klic %in% cilove_klice))
      stop('RP OBVODY: chybejici nebo neplatna geometricka vazba')
    if (anyDuplicated(paste(pruniky$klic,pruniky$rp_id,sep='\r')))
      stop('RP OBVODY: duplicitni vazba cil – RP')
    pruniky$podil_pct <- 100 * pruniky$plocha_m2 /
      cilove_plochy_m2[match(pruniky$klic,cilove_klice)]
    pruniky <- pruniky[order(match(pruniky$klic,cilove_klice),pruniky$rp_nazev),,drop=FALSE]
  } else pruniky$podil_pct <- numeric(0)
  idx <- split(seq_len(nrow(pruniky)),pruniky$klic)
  pocet <- vapply(cilove_klice,function(k)length(idx[[k]]),integer(1))
  plochy <- vapply(cilove_klice,function(k){
    j <- idx[[k]];if(!length(j)) 0 else sum(pruniky$plocha_m2[j])
  },numeric(1))
  podily <- 100 * plochy/cilove_plochy_m2
  rozdily <- cilove_plochy_m2 - plochy
  if (any(rozdily < -pmax(1,cilove_plochy_m2*1e-8)))
    stop('RP OBVODY: RP se vzajemne prekryvaji nebo soucet presahuje plochu cile')
  chyby <- which(rozdily > max_gap_m2 | 100*rozdily/cilove_plochy_m2 > max_gap_pct)
  if (length(chyby)) {
    i <- chyby[1L]
    stop('RP OBVODY: vyznamne nepokryta plocha u ',cilove_klice[i],': ',
         signif(rozdily[i],7),' m2 / ', signif(100*rozdily[i]/cilove_plochy_m2[i],7),
         ' %. Neprirazuji nejblizsi RP; proverit zdrojovou geometrii.')
  }
  if (any(!is.finite(podily)) || any(podily > 100+1e-7))
    stop('RP OBVODY: neplatne podily')
  list(zaznamy=pruniky,index=idx,pocet=pocet,plocha_m2=plochy,
       podil_pct=podily,nepokryto_m2=pmax(0,rozdily))
}

# Vytvorit INDIVIDUALNI presne pruniky RP s cilovymi uzemimi.
# Vstupy uz jsou orezane na kraje a ve stejnem CRS (EPSG:5514).
# Zdrojovy RP seznam nikdy neorezavat maskou pusobnosti AOPK jako OOP.
rp_aopk_pruniky_sf <- function(cile,rp,min_area_m2=0.01) {
  if (!requireNamespace('sf',quietly=TRUE)) stop('RP OBVODY: chybi sf')
  if (!inherits(cile,'sf') || !inherits(rp,'sf') || !nrow(cile) || !nrow(rp) ||
      !('klic' %in% names(cile)) || !all(c('NAZEV_RP','ZKRATKA_RP') %in% names(rp)))
    stop('RP OBVODY: chybi uplna vstupni vrstva a identifikatory RP')
  if (sf::st_crs(cile) != sf::st_crs(rp)) stop('RP OBVODY: rozdilne CRS')
  rp_id <- trimws(as.character(rp$ZKRATKA_RP))
  rp_name <- trimws(as.character(rp$NAZEV_RP))
  if (anyNA(rp_id) || any(!nzchar(rp_id)) || anyDuplicated(rp_id) ||
      anyNA(rp_name) || any(!nzchar(rp_name)))
    stop('RP OBVODY: nejednoznacne nebo chybejici nazvy/kody RP')
  if (any(!sf::st_is_valid(rp)) || any(!sf::st_is_valid(cile)))
    stop('RP OBVODY: geometrie musi byt predem validovane')
  hits <- sf::st_intersects(cile,rp)
  rows <- vector('list',length(hits))
  for (i in seq_along(hits)) {
    ids <- hits[[i]]
    if (!length(ids)) next
    one <- vector('list',length(ids));used <- 0L
    for (j in ids) {
      cut <- suppressWarnings(sf::st_intersection(sf::st_geometry(cile)[i],sf::st_geometry(rp)[j]))
      a <- if (length(cut)) sum(as.numeric(sf::st_area(cut))) else 0
      if (!is.finite(a)) stop('RP OBVODY: geometrie bez konecne plochy: ',cile$klic[i])
      if (a <= min_area_m2) next
      used <- used + 1L
      one[[used]] <- data.frame(klic=as.character(cile$klic[i]),
        rp_id=rp_id[j],rp_nazev=rp_name[j],plocha_m2=a,stringsAsFactors=FALSE)
    }
    if (used) rows[[i]] <- do.call(rbind,one[seq_len(used)])
  }
  if (!any(lengths(rows)))
    return(data.frame(klic=character(),rp_id=character(),rp_nazev=character(),plocha_m2=numeric()))
  do.call(rbind,rows[lengths(rows)>0])
}
