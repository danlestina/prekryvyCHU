# Sdilena kompetencni pravidla pro provozni OOP a nezavislou diagnostiku.
# Identifikatory jsou kody USOP, nikoli nazvy, ktere se mohou menit.
# Kody NP: Sumava 42, Ceske Svycarsko 55, Krkonose 66, Podyji 78.
# Kody CHKO ve sprave NP: Sumava 43, Labske piskovce 53.
SPRAVY_NP_DLE_USOP <- c(
  "42" = "Správa Národního parku Šumava",
  "55" = "Správa Národního parku České Švýcarsko",
  "66" = "Správa Krkonošského národního parku",
  "78" = "Správa Národního parku Podyjí")
SPRAVY_CHKO_DLE_USOP <- c(
  "43" = "Správa Národního parku Šumava",
  "53" = "Správa Národního parku České Švýcarsko")

oop_pole <- function(x, kandidati, povinne=TRUE) {
  i <- match(toupper(kandidati), toupper(names(x)))
  i <- i[!is.na(i)]
  if (length(i)) return(names(x)[i[1L]])
  if (povinne) stop("OOP: chybi povinne pole ", paste(kandidati, collapse="/"))
  NULL
}

oop_kody <- function(x) {
  pole <- oop_pole(x, c("KOD", "KOD_USOP"))
  trimws(as.character(x[[pole]]))
}

oop_kategorie <- function(x) {
  pole <- oop_pole(x, c("KAT", "KATEGORIE"))
  toupper(trimws(as.character(x[[pole]])))
}

oop_sprava_np <- function(kod, synteticka=FALSE) {
  k <- trimws(as.character(kod))
  z <- unname(SPRAVY_NP_DLE_USOP[k])
  if (length(z) && !is.na(z) && nzchar(z)) return(z)
  if (synteticka) return(paste("Správa NP –", k))
  stop("OOP: neznamy kod USOP narodniho parku: ", k,
       "; nelze bezpecne priradit spravu podle nazvu")
}

oop_specialni_chko <- function(vzchu) {
  if (is.null(vzchu) || !nrow(vzchu)) return(vzchu)
  k <- oop_kategorie(vzchu)
  kod <- oop_kody(vzchu)
  vzchu[k == "CHKO" & kod %in% names(SPRAVY_CHKO_DLE_USOP),,drop=FALSE]
}

# OP NP evidovane jako KAT=OP je mozne priřadit jen pres shodny kod NP.
# Stejna funkce musi byt pouzita pri GEOMETRICKEM OOP i pri diagnostice RP.
oop_op_np <- function(vzchu, synteticka=FALSE) {
  if (is.null(vzchu) || !nrow(vzchu)) return(list(op=vzchu, np_index=integer()))
  kat <- oop_kategorie(vzchu)
  np <- vzchu[kat == "NP",,drop=FALSE]
  op <- vzchu[kat == "OP",,drop=FALSE]
  if (!nrow(op)) return(list(op=op, np_index=integer()))
  if (!nrow(np)) stop("OOP: existuje OP NP, ale chybi polygony NP")
  knp <- oop_kody(np)
  kop <- oop_kody(op)
  idx <- match(kop, knp)
  if (anyNA(idx) || any(!nzchar(kop))) {
    if (!synteticka) stop("OOP: OP VZCHU nema jednoznacne sparovany kod NP; neprovadim prirazeni")
    op <- op[!is.na(idx) & nzchar(kop),,drop=FALSE]
    idx <- idx[!is.na(idx) & nzchar(kop)]
  }
  list(op=op, np_index=idx)
}

# Jednotny seznam fazi: poradi je pravni/prioritni, nikoliv abecedni.
oop_stadia <- function(ujezdy, spravy_np, rp, rp_neurceno, kraje) {
  Filter(function(x) !is.null(x) && nrow(x),
         list(ujezdy, spravy_np, rp, rp_neurceno, kraje))
}
