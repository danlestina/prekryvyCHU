# JEDINÁ IMPLEMENTACE zaokrouhlování pro hlavní Excel, JSON a popisy.
# VYSTUPNI ZAOKROUHLOVANI v0.6.5.11: 4 platne cislice, ale nikdy
# nezaokrouhlovat na desitky/stovky (nejhrubeji na cela cisla).
# Priklady: 1111111.111 -> 1111111; 1.111111 -> 1.111;
# 0.000011111111 -> 0.00001111; 11.111111 -> 11.11.
# ZASADNI: pouze vystupni hodnoty; vypocet geometrie zustava v double.
# Nulove hodnoty a cela cisla neskryvaji desetinna mista.
format_4platne <- function(v) {
  if (!is.finite(v)) return(NA_character_)
  if (v == 0) return("0")
  desetinna <- max(0L, as.integer(3 - floor(log10(abs(v)))))
  # formatC("f") nepouzije vedecky zapis ani pro male hodnoty.
  # Pro soucasne vstupy se pocet mist vejde do standardni numericke presnosti.
  y <- formatC(v, format="f", digits=desetinna, decimal.mark=".")
  if (desetinna > 0L) y <- sub("\\.?0+$", "", y)
  y
}
# Jediny zdroj pravdy pro ZAOKROUHLENE HODNOTY ve vsech verejnych
# prezentacich: hlavni XLSX, web JSON, popisky, webova tabulka a export.
# V geometrii (detail/summary/oopp) se stale pocita v plne presnosti.
zaokrouhli_4platne <- function(v) vapply(as.numeric(v), function(x) {
  if (!is.finite(x)) return(NA_real_)
  as.numeric(format_4platne(x))
}, numeric(1))
format_ha <- function(m2) gsub(".", ",", format_4platne(as.numeric(m2)/10000), fixed=TRUE)
format_pct <- function(x) gsub(".", ",", format_4platne(as.numeric(x)), fixed=TRUE)
# Pocty desetinných míst odpovidaji PRESNE kanonickemu textu hodnoty:
# Excel NESMI aplikovat 0.### (casto ukazuje osamelou desetinnou carku).
desetinna_4platne <- function(v) vapply(as.numeric(v), function(x) {
  if (!is.finite(x)) return(0L)
  z <- format_4platne(x)
  if (!grepl(".",z,fixed=TRUE)) return(0L)
  as.integer(nchar(sub("^.*\\.","",z)))
}, integer(1))
