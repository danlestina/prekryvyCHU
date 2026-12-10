## v0.6.5.18 – oprava falešného nesouladu RP v kontrolním testu (10. 12. 2026)

- GitHub Actions dokončil celostátní GIS výpočet a sestavení XLSX za méně než 28 minut, ale publikaci zablokoval následný test RP pro `OP_PR:2127` (ochranné pásmo PR Vápenice).
- Test chybně porovnával **zaokrouhlené** `RP_AOPK_prekryv_pct` s přesnou hodnotou 100 pomocí `abs(pct-100)>0.01`. Pro zobrazených 99,99 % tak kvůli aritmetice double vycházel rozdíl `0.010000000000005116 > 0.01`, přestože je skutečně nepokrytý podíl pod mezí.
- Nově se ze samostatného listu `RP_uzemni_obvody` sečtou **přesné** plochy i procentní podíly. S hlavním Excelem se srovnají **po stejném výstupním zaokrouhlení**, nikoli s idealizovanými 100 %. Pokrytí se nadále kontroluje ze součtu přesných detailních podílů, s pouze numerickou tolerancí `1e-8` procentního bodu. Povinná geometrická kontrola během výpočtu (`rp_aopk_prehled`, včetně limitu absolutní mezery) zůstává beze změny.
- Přidán regresní případ pro 99,99 % a podrobnější diagnostické hlášení při skutečném nesouladu (počet, plocha, přesné i zobrazené procento a mezera).
- **Bez změny** geometrie, pravidel OOP, podkladů, webového zobrazení a výpočtu RP. Terminologické a tabulkové úpravy zůstávají na další funkční verzi.
- Oprava vyžaduje místní R test a úplný workflow na GitHubu; v prostředí tvorby ZIPu není instalovaný R.

## v0.6.5.17 – optimalizace tvorby XLSX a měření času (10. 12. 2026)

- Analýza běhu 9. 12. 2026: geometrie 6 min 44 s, OOP/RP 23 min 25 s, krok XLSX přes 5 h 26 min a následné ukončení limitem GitHub Actions. Hlášení „Ukládám XLSX“ zahrnovalo i *sestavování* jednotlivých listů, nikoli jen finální `saveWorkbook()`.
- `openxlsx::writeFormula()` zapisuje vzorce HYPERLINK dávkově po souvislých řádcích, nejvýše 2000 na dávku. Neplatné a chybějící odkazy zůstávají bez hyperlinku.
- Odstraněno globální `addStyle(...gridExpand=TRUE,stack=TRUE)` přes každou buňku velkých tabulek; zalamují se jen textové sloupce obsahující dlouhé seznamy.
- Číselné formáty zachovávají pravidlo 4 platných číslic a barvy kategorií, ale nejsou na statisících buněk draze skládány s předchozími styly (`stack=FALSE`).
- Nový rychlý regresní test dávkového zápisu odkazů před úplným výpočtem. Nové časové logy po zápisu dat, stylech, hyperlinkech a každém dokončeném listu i při finálním ukládání XLSX; GitHub workflow má `timeout-minutes: 120`, aby nehospodárný běh zbytečně nezabral šest hodin.
- Věcné GIS výpočty a model OOP/RP beze změny. Výkonnostní oprava vyžaduje ostrý běh, protože zde není nainstalovaný R; časy, správné odkazy a hodnoty se musí potvrdit kontrolními testy před publikací.
- Požadované terminologické sjednocení „působnost RP AOPK / příslušný OOP“ a uspořádání kategorií bezprostředně před názvy tabulek zůstávají na další funkční aktualizaci; tato verze je izolovaná výkonová oprava.

## v0.6.5.16 – oprava geometrického autotestu 7/10 (9. 12. 2026)

- Opraven falešný pád GitHub Actions v autotestu `7/10`: fiktivní polygony s kódy `NP_TEST` a `CHKO_TEST` vyvolávaly kontrolu úplnosti **reálné** celostátní evidence (čtyři NP a dvě zvláštní CHKO), kterou z principu nemohly splnit.
- Pouze tento interní syntetický test explicitně vypíná kontrolu úplnosti kódů. Produkční volání `maska_pusobnosti_aopk()` a diagnostika ji nadále vyžadují; při neúplných skutečných vrstvách zůstává zastavení výpočtu povinné.
- Doplněna negativní regresní kontrola: stejné neúplné fiktivní vrstvy **musí** při standardním produkčním volání vyvolat chybu. Výpočet OOP, podklady, algoritmus RP, web a XLSX zůstávají beze změny.
- Plný běh v GitHub Actions a geometrický autotest musí být po nasazení znovu ověřeny; v prostředí přípravy balíčku není nainstalovaný R.

## v0.6.5.15 – územní obvody RP AOPK na celé ČR (9. 12. 2026)

- **Věcná oprava v0.6.5.14:** územní příslušnost RP AOPK není totožná s působností AOPK jako OOP. Celé územní obvody RP se nově protínají s každým cílovým územím **nezávisle na modelu OOP**; včetně NP, OP NP, vojenských újezdů a území, kde OOP vykonává krajský úřad.
- Zachován výchozí vypnutý stav skupiny RP, výpis všech překryvů chráněných území i volitelný výpis vybraných překryvů. RP nezvyšují počet chráněných území.
- Nový list `RP_uzemni_obvody` v hlavním XLSX (jednotlivá RP, kódy, výměry, procenta); nezaměňovat s `OOP_podle_uradu`. Webový export zobrazuje RP jako volitelnou kategorii sloupců.
- Samostatný geometrický výpočet v `lib/rp_aopk_prehled.R`, syntetické regresní testy pokrytí NPR/NP/VÚ/EVL, kontrola součtů, nezáměny OOP a významných mezer. Workflow blokuje vydání při nesouladu.
- Upraveny vysvětlivky v README, metodice webu a obou XLSX exportech. Původní tvrzení o RP vycházejícím z prioritního přiřazení OOP je neplatné a opravené.

# v0.6.5.14 — výpis vybraných překryvů a volitelná působnost RP AOPK (19. 11. 2026)

- Původní **Výpis všech překryvů** zůstává a nezávisí na tom, které kategorie uživatel zaškrtl ve sloupcích. Přibyl nový základní sloupec **Výpis vybraných překryvů** (výchozí stav vypnuto), který filtruje jednotlivé průniky podle právě zvolených kategorií sloupců. Respektuje klikací odkazy a přepínání hodnot v závorkách; stejné hodnoty zapisuje i do webového XLSX.
- **Působnost RP AOPK** je nově volitelná sloupcová skupina (výchozí stav vypnuto): počet modelově přiřazených RP, názvy, plocha a podíl území. Vychází z existujícího prioritního výpočtu OOP včetně pravidel pro správu NP, nikoli z pouhého protnutí zdrojových polygonů RP. Ve výpisu vybraných překryvů se objeví jen při výběru této skupiny.
- RP není 16. kategorií CHÚ: nepřidává se mezi cílová území, do referenčních průniků CHÚ, do výpisu všech překryvů ani do celkového počtu překryvů CHÚ. Hlavní Excel nově obsahuje samostatné doplňkové sloupce RP AOPK pro úplné analytické pokrytí.
- Doplňeny vysvětlivky na webu, v README a ve vysvětlivkových listech obou XLSX exportů. Zachována pravidla zaokrouhlování, DR ÚSOP odkazy i interní diagnostika.
- Regresní test vybraných překryvů a agregací RP AOPK; povinná kontrola v GitHub Actions před publikací.

# v0.6.5.13 — klikací názvy jednotlivých překryvů (19. 11. 2026)

- Webová tabulka i modal zobrazují každý název překrývajícího se území jako samostatný odkaz na jeho evidenční kartu v DR ÚSOP, pokud je k dispozici `URL_USOP` **referenčního** objektu. Odkaz nelze omylem zaměnit s URL území v řádku; HTML názvy a URL se bezpečně escapují a ověřuje se doména.
- URL referenčního objektu se přenáší ze vstupní vrstvy přes detail jednotlivých průniků do veřejného JSON; odkaz se nikdy nehádá podle názvu nebo kódu.
- Hlavní Excel: odkazy přímo na názvech v listu `Jednotlive_prekryvy` a na samostatném listu `Odkazy_na_prekryvy`. Souhrnné buňky se seznamy zůstávají čitelné a nezměněné. List s odkazy má jeden řádek pro každou dvojici území.
- Webový export XLSX: třetí list `Odkazy na překryvy` pro všechny právě vyfiltrované řádky; jeden samostatný klikací název na řádek, při zachování hektarů a procent. Odkazy se ukládají jako standardní externí hyperlinky OOXML.
- Přidán regresní test `tests/overeni_odkazu_v06513.R` s kontrolou URL každého referenčního území oproti vlastní evidenční kartě; GitHub Actions spouštějí kontrolu před publikací.
- Pravidla geometrie, zaokrouhlování, OOP a způsob výpočtu souhrnných ploch beze změn.

# v0.6.5.12 — audit pravidel OOP, metadat a přenositelnosti (18. 11. 2026)

- Diagnostická maska AOPK vylučuje také OP NP, stejně jako provozní model; vazba je podle shodného kódu ÚSOP a při nejednoznačnosti se výpočet zastaví.
- Správy NP a zvláštní CHKO Šumava / Labské pískovce jsou určeny kódem ÚSOP; název již neslouží k identifikaci kompetence.
- Společná konstanta verze v `lib/verze.R`, datum a Git commit v hlavním XLSX, manifestu, veřejné stránce a webovém XLSX.
- V českých výpisech se používá desetinná čárka, číselné výpočty nadále zůstávají v plné přesnosti.
- Zrušeny neúčinné parametry `--op-mzchu`, `--drusop-max`, `--drusop-cache-days`; jsou explicitně odmítnuty. Odstraněna překrytá stará definice `najdi_oop_v_exportu`.
- Načítání zdrojových modulů a šablony relativně k poloze skriptu, kontrola UTF-8, odstranění zastaralých metodických tvrzení.
- Webový XLSX nikdy tiše nekrátí dlouhé texty, místo toho vytváří pokračovací sloupce; nadlimitní jednotlivý nedělitelný údaj způsobí chybu.
- Workflow nyní dává plnému výpočtu pouze čtecí oprávnění; samostatné joby získávají oprávnění jen pro Pages či Release. Přidán test kompetenčních priorit OOP.
- Větší modularizace celého výpočetního skriptu a pinování akcí na ověřené SHA odloženy na samostatný audit bez zásahu do GIS algoritmu.

## v0.6.5.11 – jednotné zaokrouhlování v celém výstupním řetězci (18. 11. 2026)

- Výpočetní mezivýsledky (`detail`, `summary`, geometrické OOP) si uchovávají plnou přesnost; široký souhrn nyní také pracuje s přesnými hodnotami **až do zápisu výstupu**.
- Zaokrouhlování na 4 platné číslice, nikdy hrubší než na celé jednotky, je implementováno na **jednom místě v R** (`lib/formatovani_cisel.R`). Hlavní veřejný Excel i webová JSON data z něj dostávají identické zaokrouhlené numerické hodnoty.
- Původní výjimka ve webové tabulce, která při jediném překryvu nahrazovala chybný souhrn individuální hodnotou, je odstraněna. Případný nesoulad způsobí **zastavení výpočtu před publikací**.
- V hlavním Excelu mají číselné buňky jednotný formát na konkrétní počet desetinných míst; například 604 bez desetinné čárky, 1,111 se třemi místy. Detailní listy mají stejně zaokrouhlené **zobrazení**, ale uchovávají přesnou číselnou hodnotu.
- Regresní test `tests/overeni_zaokrouhlovani_v06511.R` kontroluje pravidlo zaokrouhlení, shodu jednotlivých překryvů a kategoriových souhrnů i numerické hodnoty hlavního XLSX proti vloženému JSON webu. GitHub Actions test spouští před výpočtem i po něm.

## v0.6.5.10 – sjednocení přesnosti webu a názvů sloupců (18. 11. 2026)

- Odstraněn duplicitní úvodní odstavec o procentech nad ovládáním; vysvětlení zůstává na začátku metodiky a na samostatném listu uživatelského exportu XLSX.
- Webová data nově přebírají **nezaokrouhlené** plochy a procenta přímo z geometrického souhrnu a z původních výměr území, nikoli z již zaokrouhleného hlavního Excelu. Vlastní zaokrouhlování probíhá až při zobrazení a exportu.
- Je-li v kategorii jediný překryv, samostatná plocha i procento vycházejí ze stejných přesných hodnot jako závorka u názvu překrývajícího se území. Při více překryvech zůstává zdrojem skutečná plocha geometrického sjednocení.
- Záhlaví samostatných plošných sloupců na webu, v uživatelském exportu XLSX i v hlavním výstupu: **„Plocha překryvu s XXX celkem (ha)“**.
- Aktualizováno číslo verze uváděné ve veřejných metadatech.

## v0.6.5.9 – popisy ploch a procent, odkazy ÚSOP, licence (18. 11. 2026)

- Texty jednotlivých překryvů a geometrického OOP standardně obsahují **plochu v ha i procento plochy lokality v řádku**. Web umožňuje obojí nezávisle skrýt či zobrazit v textových popisech; numerické sloupce zůstávají.
- Úvodní nápověda důrazně vysvětluje jmenovatel procent a význam podílů OOP.
- **Kód a odkaz ÚSOP**: klikací kód vede na evidenční kartu podle `URL_USOP` ve vstupních vrstvách AOPK; chybějící odkazy se nedoplňují odhadem. Klikací odkazy také v exportu XLSX.
- Web: metodika, omezení a atribuce dat AOPK ČR a ČÚZK včetně licencí; uživatelský export XLSX doplněn o samostatný list `Vysvětlivky a licence`.
- Veřejný Excel generovaný skriptem: sloupec „Kód a odkaz ÚSOP“ je klikací a hlavní souhrn nepřidává duplicitní adresní sloupec; samostatný list s vysvětlivkami a licencemi.
- README: vysvětlení procent, podrobné omezení týkající se pozemků a staveb tvořících součást objektů důležitých pro obranu státu mimo vojenské újezdy (PUOS), seznam zkratek.

# Historie změn – Překryvy chráněných území ČR

## 18. 11. 2026 – úprava veřejné dokumentace

- `README.md` přepracován na stručnější úvod do účelu, principu a použití projektu.
- Plný obsah předchozího `README.md` přesunut níže do historického archivu; nic z původních instrukcí nebylo vypuštěno.
- Licence MIT původního kódu zachována, doplněno oddělení externích dat AOPK ČR a ČÚZK (CC BY 4.0).
- Historický archiv níže může obsahovat starší příkazy a neaktuální omezení; pro běžné použití platí současný README a kód.

## v0.6.5.1–v0.6.5.8 – dokončování diagnostiky a veřejného webu

- **v0.6.5.1:** opraveno povinné vytváření listu `Nesoulady_po_uzemich` a kontroly diagnostického Excelu; místní test `overeni_v063.R` následně prošel.
- **v0.6.5.2:** hromadné ovládání voleb, rozbalení obsahu buněk, oprava víceúrovňových záhlaví a formátovanější klientský export XLSX.
- **v0.6.5.3:** hierarchická zaškrtávátka pro výběr řádků i kategorií překryvů včetně společných voleb sloupců.
- **v0.6.5.4:** kompaktnější rozložení formuláře; `OP VZCHÚ` nahrazeno jednotlivou kategorií `OP NP`.
- **v0.6.5.5:** logické výchozí pořadí kategorií a řazení kliknutím na záhlaví všech sloupců, včetně exportu v aktuálním pořadí.
- **v0.6.5.6:** jednotnější zaokrouhlování celkových ploch a procent OOP a obnovení barevného členění kategorií.
- **v0.6.5.7:** oprava číselných formátů v exportu XLSX tak, aby u celých čísel nezůstávala osamocená desetinná čárka; numerické hodnoty zůstávají číselné.
- **v0.6.5.8:** SCHÚ a vojenské újezdy mají ve formuláři oddělené skupinové boxy.

---

## v0.6.5.1 – oprava diagnostického souhrnu a testu

- List `Nesoulady_po_uzemich` se vytváří vždy (i prázdný), nikoli jen při splnění tiché podmínky.
- Pokud chybějí potřebné sloupce v `katalog_nesouladu.xlsx`, skript skončí s přesným seznamem chybějících a přítomných sloupců; nevytvoří neúplný souhrnný Excel.
- Test uvádí konkrétní chybějící listy a odstraňuje se neškodné varování `grepl()` ve webovém generátoru.
- Výpočet překryvů a OOP je beze změn. Ověřeno staticky, nikoli během R.

## v0.6.3 – srozumitelnost OOP, mikrofragmenty, cache (neověřeno běžícím R)

- Veřejný OOP souhrn ignoruje současně <1 m² a <0,001 %; detailní geometrie zůstává.
- Interní stavy a vysvětlení porovnání OOP DR ÚSOP vs. geometrie, bez přebírání evidovaného OOP do výpočtu.
- Popisné české hlavičky Excelů se strojovým názvem v hranatých závorkách.
- Souhrn geometrických nesouladů podle území a názvy diagnostických vrstev.
- Datum poslední změny ručního exportu DR ÚSOP a jasné upozornění na jeho omezení.
- GitHub Actions: omezená obnovitelná cache s online ověřením zdroje a konzervativním obnovením při chybě změnových metadat.

## v0.6.2 (11. 11. 2026)
- Opraveno: `--diagnostic-dir` se vytváří před prvním diagnostickým zápisem.
- XLSX/GPKG se sestavují v lokálním dočasném adresáři mimo Nextcloud.
- Hotový soubor se bezpečně předá do cílového adresáře; při zámku zůstane nový výstup pod alternativním názvem.
- `diagnostika/` uvnitř pracovního repozitáře zůstává výchozím trvalým úložištěm.
- Žádný výpočet nebyl v tomto prostředí spouštěn (R není dostupné).

## v0.6.1 – oprava zamykani Windows / Nextcloud
- Bezpecny zapis internich XLSX/GPKG se tremi pokusy a nahradnim jedinecnym jmenem pri zamku; zachovani predchoziho souboru.
- Souhrn diagnostiky nacita skutecne vytvorene cesty, GPKG topologie je identifikovan v listu Informace.
- Hlavni verejny vypocet a jeho format beze zmeny.

## v0.6.0 – 11. 11. 2026

- Samostatný veřejný a interní Excel, bez sloupců či listů DR ÚSOP v publikaci.
- Interní diagnostika vzájemných překryvů MZCHÚ, VZCHÚ a EVL v tabulkách a GeoPackage.
- Sdružený diagnostický XLSX včetně hlášení neznámého data ručního exportu DR ÚSOP.
- Diagnostika celé ČR nezávislá na testovacím vzorku; veřejný GitHub Actions běh zůstává bez interních dat.
- Neověřeno spuštěním R v tomto prostředí; vyžaduje lokální test.

# v0.5.9 (11. 11. 2026)

- Nový výchozí import jednoho `drusop_oop.txt` ze všech evidencí, CP1250/TSV; kontrola patičky COUNT.
- Párování KÓD ÚSOP + KATEGORIE, včetně ověření názvů; ochranná pásma a vojenské újezdy mají explicitní stav bez samostatného záznamu.
- Srovnání sad několika OOP, normalizace základních úředních variant názvů, přehled úřadů jen ve zdroji vs. jen v GIS.
- Čitelný protokol importu a test `tests/overeni_jednotneho_DRUSOP.R`.
- Nezveřejňovat zdrojový TXT v repozitáři (.gitignore).
- GIS geometrické výpočty, CRS EPSG:5514 i jejich metodika z v0.5.8 jsou beze změny.

# v0.5.8 – 10. 11. 2026

- OOP: zabránění věcně nepřípustného přiřazení krajského úřadu uvnitř kategorií CHKO, NPR, NPP a jejich relevantních OP, NP/OP_NP, bez plošného filtru; diagnostický GPkg pro kandidátní fragmenty.
- Geometrie vs. numerika: při plošně téměř úplném překryvu kontrola skutečného rozdílu polygonů; explicitní stav přesnosti v souhrnu kategorií.
- DR ÚSOP: import hromadných exportních tabulek podle ÚSOP kódu, místo neúspěšného procházení jednotlivých HTML detailů; duplicita URL odstraněna.
- Excel: čitelnější pastelové bloky kategorií, 25bodová výška řádků, tučné záhlaví a první dva sloupce, zmrazení C2 a užší druhý sloupec.
- Testy: testy XLSX a parseru exportů v samostatných R skriptech.

## Nehotové

Automatické HTTP stažení výstupu z PHP exportního formuláře DR ÚSOP nebylo ověřeno; v této verzi se používá ručně vyexportovaná tabulka. Všechny nové R části vyžadují lokální spuštění, prostředí tvorby nemá R.

## v0.6.4 – interaktivní veřejný přehled
- Samostatný HTML (lokální otevření i GitHub Pages); filtry řádků a sloupců; klientský XLSX export vybraného pohledu.
- Kód ÚSOP jako první sloupec; zúžení číselných sloupců.

## v0.6.5 – 4 platné číslice
- HTML zobrazení a XLSX export uživatelského výběru: sjednocené zaokrouhlení na 4 platné číslice, nikdy na desítky a hrubší.
- XLSX export obsahuje skutečné numerické buňky s odpovídajícím formátem až do 30 desetinných míst (pro extrémní rozsahy text).
- R funkce pro zobrazované plochy v ha a procenta sjednoceny se stejným pravidlem.
- Přiložen samostatný celostátní HTML náhled z posledního dostupného výpočtu a návod po návratu.

---

## Archiv původního `README.md` (obsah před přepracováním, beze změn)

> **Historický dokument.** Následující text je úplná kopie dřívějšího README. Je určen pro dohledání změn a starších provozních doporučení, nikoli jako aktuální úvodní návod.

# Překryvy chráněných území – v0.6.3 (k ověření v R)

## Novinky v0.6.3

- **Geometrické OOP a DR ÚSOP zůstávají nezávislé.** Evidence nikdy nepřepisuje GIS. Souhrnný počet OOP a řetězec `OOP_souhrn` nyní vynechává mikrofragmenty (`plocha < 1 m²` **a současně** `< 0,001 % plochy území`). Přesná výměra těchto fragmentů zůstává v detailním listu `OOP_podle_uradu` a v interní `DRUSOP_kontrola`.
- Interní stavy: `SHODA`, `MIKROFRAGMENT`, `DILCI_PUSOBNOST`, `ROZDIL_K_PROVERENI`, další stavy pro chybějící export. `DILCI_PUSOBNOST` pouze znamená, že geometricky existuje další významný OOP vedle evidovaného; skutečný právní důvod se musí ověřit. Případy PUOS **nevyhodnocujeme**.
- **Dlouhé české hlavičky v Excelu**: původní strojový název každého pole zůstává v `[hranatých závorkách]`. Mění se pouze hlavičky exportu, ne názvy proměnných ani veřejné JSON API. Návazné externí skripty čtoucí Excel podle přesného názvu původního sloupce je potřeba upravit.
- Interní `Nesoulady_po_uzemich`: součet ploch a počet fragmentů za území a typ geometrického nesouladu. Opraveny názvy vrstev v diagnostice přesahů.
- Datum DR ÚSOP: bez explicitního parametru použijeme z vlastnosti souboru **datum poslední změny**, nikoli doložené datum exportu. Kopírování jej může změnit. Ruční export je nadále třeba aktualizovat.
- GitHub: obnovitelná ověřená mezipaměť, horní limit uloženého objemu 250 MiB. Před použitím cache se ověří `editingInfo.lastEditDate` nebo `zmenaG` a identifikátory. Pokud žádný spolehlivý změnový údaj služba neposkytuje, vrstva se plně stáhne. Starší nevyužité verze cache nechává uklidit GitHub. GitHub Actions i bez cache musí fungovat.
- Pro offline otevření webu nadále platí samostatný lokální HTML export z minulé verze; standardní `site/index.html` používá JSON a vyžaduje HTTP server nebo GitHub Pages.

### Příkazy v Git Bash (Windows)

```bash
Rscript -e "invisible(parse(file='prekryvy_uzemi.R')); cat('SYNTAXE OK\n')"
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --drusop-file=drusop_oop.txt --out=test_v063.xlsx
Rscript tests/overeni_v063.R test_v063.xlsx diagnostika/diagnostika_aktualni.xlsx
```

**Před prvním testem zavřete otevřené Excely diagnostiky**; při uzamčení Nextcloud je nový soubor uložen s příponou `_pripraveno_...xlsx` a pro třetí příkaz se musí použít tento skutečný název. Neprovádět automaticky plný běh, dokud test neprojde.

### GitHub

GitHub Actions běží jen s `--mode=public` a nikdy nesmí publikovat `diagnostika/` ani `drusop_oop.txt`. Cache je kontrolována proti zdroji; absence změnového údaje automaticky znamená nové stažení. Nasazení na GitHubu je třeba jednou ověřit ručně.

---

# Oprava v0.6.2 – Nextcloud je cílové úložiště

Výchozí adresář diagnostiky je stále `diagnostika/` uvnitř repozitáře na Nextcloudu. `C:/GIS_diagnostika` není potřebný, automaticky se nečistí a nemusí se vůbec používat. Program nyní předem vytváří cílovou složku a ověřuje její existenci. Pracovní soubory XLSX/GPKG vznikají v místním systémovém `tempdir()` mimo Nextcloud. Až po jejich úplném dokončení je program kopíruje do jedinečně pojmenovaného hotového souboru v cílové složce a pokouší se nahradit stabilní název. Pokud jej Windows/Nextcloud blokuje, nová verze zůstane uložená pod jednoznačným náhradním názvem a její cestu program vypíše. Starý stabilní soubor se pak nepovažuje za aktuální. Lokální pracovní soubory program po úspěšném předání odstraňuje. Pro veřejné XLSX nadále platí předchozí mechanismus zápisu, proto jej při otevřeném Excelu zavřít.

Doporučený test v Git Bash, v existující složce `~/Nextcloud/git/prekryvy_uzemi`:

```bash
Rscript -e "invisible(parse(file='prekryvy_uzemi.R')); cat('SYNTAXE OK\n')"
Rscript prekryvy_uzemi.R --mode=diagnostic
```

Výstup: `diagnostika/diagnostika_aktualni.xlsx` a diagnostické GPKG, případně jiné názvy výslovně vypsané při konfliktu. V tomto režimu se **nekontroluje DRÚSOP ani geometrické přiřazení OOP** – ty vyžadují `--mode=both`. V případě potřeby druhý test:

```bash
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --drusop-file=drusop_oop.txt --out=test_v062.xlsx
Rscript tests/overeni_v060.R test_v062.xlsx diagnostika/diagnostika_aktualni.xlsx
```

U obou příkazů zachovat již vytvořenou cache; čas získání podkladů se řídí stávajícím pravidlem. V R není zde v prostředí dostupný interpret, proto vyžadují skutečné ověření na Windows.

## Historie předchozích verzí

Výchozí provozní režim počítá překryvy všech území se všemi; testovací režim vybírá 10 cílů z každé kategorie proti úplným referenčním vrstvám. Interní diagnostika zachovává původní geometrie. Všechny GIS operace probíhají v EPSG:5514. Při chybě povinných vrstev se finální XLSX nevytvoří.

## Oprava v0.6.1 – Nextcloud a uzamcene diagnosticke soubory

Na Windows muze Nextcloud, Excel ci GIS docasne uzamknout cilovy XLSX/GPKG. Skript se pokusi o bezpecnou vymenu 3x. Pokud cil stale nelze prepsat, novy **interni** soubor ulozi pod jedinecnym nazvem do `diagnostika/`, vypise `ZAMENY SOUBORU` a **stary soubor s nazvem `*_aktualni` neni aktualni**. Interni souhrn cte skutecne nove soubory a uvadi skutecne jmeno GPKG topologie. Nezamenujte tedy vychozi stary soubor s novym. Pri prvnim overeni doporucujeme vypnout synchronizaci nebo pouzit lokalni diagnosticky adresar mimo Nextcloud: `--diagnostic-dir=C:/GIS_diagnostika` (parametry se pisou s pomlckami; pomocny parser je prevadi na podtrzitka).

## Novinky v0.6.0 – oddělení publikace od diagnostiky

- `--mode=public`: pouze veřejný Excel a `site/`; žádná kontrola DR ÚSOP ani interní geometrie. Veřejný souhrn neobsahuje `OOP_DRUSOP`, `OOP_shoda`, `DRUSOP_*`, `OOP_pouze_*` ani listy `DRUSOP_kontrola` a `OOP_kontrola`. Geometricky vypočítané OOP a jejich podíly zůstávají.
- `--mode=both`: navíc interní `diagnostika/diagnostika_aktualni.xlsx` s kontrolami DR ÚSOP, stavem geometrického modelu OOP, neplatnými geometriemi, dalšími nesoulady a třemi topologickými kontrolami; související geometrie jsou v oddělených GeoPackage souborech.
- `--mode=diagnostic`: pouze interní kontrola geometrií a vzájemných překryvů všech evidovaných území bez veřejného výsledku. Kontrola DR ÚSOP / geografického OOP v tomto zrychleném režimu neprobíhá, protože se nepřepočítává model OOP; pro tuto kontrolu použít `both`.
- Topologie: `Prekryvy_MZCHU` (NPR/NPP/PR/PP), `Prekryvy_VZCHU` (NP/CHKO), `Prekryvy_EVL` (EVL). Srovnává se každá dvojice odlišných území bez ohledu na vzorkování cílů; společná hranice bez plochy se nezapisuje. Rozlišení mikropřekryvů lze měnit `--diagnostic-min-area-m2` (výchozí 0,01 m²). Nález automaticky neznamená právní chybu.
- **Datum exportu DR ÚSOP je ruční údaj**: předejte `--drusop-export-date=YYYY-MM-DD` (den pořízení exportu, nikoli den importu). Není-li uvedeno, bude `NEZJISTENO`. Interní list `Informace` výslovně upozorňuje, že se export automaticky neaktualizuje.
- Dosavadní jednotlivé soubory interních kontrol zůstávají pro mapovou diagnostiku; `diagnostika_aktualni.xlsx` je jejich společný tabulkový rozcestník.

Příklad lokálního testu:

```bash
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true \
  --drusop-file=drusop_oop.txt --drusop-export-date=2026-11-11 --out=test_v060.xlsx
Rscript tests/overeni_v060.R test_v060.xlsx diagnostika/diagnostika_aktualni.xlsx
```

**GitHub:** existující `.github/workflows/tydenni-vypocet.yml` již obsahuje pondělní automatický běh `--mode=public` a přímé publikování artefaktu z `site/` na GitHub Pages. Není nutné přepínat Pages na `/docs`; v nastavení Pages zvolte zdroj **GitHub Actions**. Před prvním zveřejněním zkontrolujte veřejné soubory a spusťte plný výpočet.

**Omezení ověření:** zde nebylo dostupné R/Rscript; změny vyžadují spuštění výše uvedených testů v prostředí s R, sf a ostatními knihovnami. Verze zatím není validovaná provozním během.

## Novinky v0.5.9

- **Jediný společný soubor DR ÚSOP:** uložit `drusop_oop.txt` do pracovní složky, spustit `--drusop=true` (nebo výslovně `--drusop-file=drusop_oop.txt`). Skript načte všechny kategorie v jednom exportu; kontroluje počty přes `COUNT:`, rozlišuje kód **i kategorii**, srovnává více OOP a eviduje odlišné pojmenování. Vypočtený geografický OOP nikdy nepřepisuje. Starý režim s 5 exporty zůstává jako alternativa, pokud `drusop_oop.txt` ve WD není.
- **Třetí strana pro kontrolu:** `tests/overeni_jednotneho_DRUSOP.R` lze spustit bez GIS a internetu, aby se chyba vstupního souboru projevila před několikahodinovým výpočtem.

## Ostatní změny z v0.5.8

- **OOP podle věcné příslušnosti:** krajský úřad se nikdy nesmí objevit jako OOP pro CHKO, NPR, NPP, OP_NPR, OP_NPP, NP nebo OP_NP. Nejde o potlačení podle malé velikosti. Nepřiřazené fragmenty se nevydávají za jiný úřad. Je-li v testovaném cíli nalezen geometrický kandidát KÚ, ale jeho přiřazení je podle kategorie nepřípustné, uloží se v režimu `both` do `diagnostika/nepripustne_OOP_kraje.gpkg` k mapové kontrole. Není-li fragment viditelný, nemusí být chybně vyhlášeno území; může jít o numerický mikrozbytek.
- **Blízkost 100 %:** při velmi těsné shodě výměr se dodatečně prověří rozdíl skutečných geometrií. V listu `Souhrn_po_kategoriich` je `presnost_vypoctu`: geometricky úplné pokrytí s numerickým rozdílem výměry vs. skutečný rozdílový polygon. Velmi malé polygony se neoznačují automaticky jako chyby jen proto, že jsou malé. V detailních listech zůstávají nezaokrouhlené hodnoty.
- **Excel:** první řádek a první dva sloupce tučně, řádky stejné výšky 25 bodů, první řádek a první dva sloupce ukotveny, druhý sloupec zúžen na šířku 29 znaků. Každý blok kategorie má odlišné čitelné tlumené podbarvení, včetně všech pokračovacích sloupců. URL na kartu DR ÚSOP je jen jednou.
- **DR ÚSOP:** místo nefunkčního čtení OOP z jednotlivých karet používáme **hromadné tabulkové exporty** se sloupci `Kód` a `Orgán(y) ochrany přírody`. Tyto údaje jsou zcela nezávislé na GIS modelu OOP.

## Rychlý test v RStudiu / Git Bash

```bash
Rscript -e "invisible(parse(file='prekryvy_uzemi.R')); cat('SYNTAXE OK\n')"
Rscript tests/overeni_jednotneho_DRUSOP.R drusop_oop.txt
Rscript prekryvy_uzemi.R --self-test-geometrie=true
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --out=test_v059.xlsx
Rscript tests/overeni_v059.R test_v059.xlsx
```

### OOP z DR ÚSOP – JEDINÝ celostátní TXT (doporučeno)

1. Ulož soubor `drusop_oop.txt` do stejné pracovní složky, v níž spouštíš `Rscript` (`getwd()` v RStudiu); není nutné jej převádět do UTF-8. Původní export je CP1250, oddělený tabulátory.
2. Ověř čistě lokální import: `Rscript tests/overeni_jednotneho_DRUSOP.R drusop_oop.txt`.
3. Spusť úplný test: `Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --drusop-file=drusop_oop.txt --out=test_v059.xlsx`.
4. Kontrolu XLSX: `Rscript tests/overeni_v059.R test_v059.xlsx`.

**Ještě rychlejší kontrola bez nového GIS výpočtu:** pro už hotový `test_v058.xlsx` je připraven samostatný pomocný skript:

```bash
Rscript kontrola_drusop_z_xlsx.R --in=test_v058.xlsx --drusop-file=drusop_oop.txt --out=kontrola_drusop_v058.xlsx
```

Výsledek je nový menší XLSX s porovnáním OOP všech 130 testovaných území. Původní soubor zůstane beze změny. Tento skript potřebuje jen `openxlsx` a nepotřebuje GIS ani internet. V aktuálním dodaném exportu: 67 shod, 17 rozdílů k prověření a 46 bez samostatného záznamu (ověřeno nezávislou kontrolou souborů).

Import ignoruje památné stromy pro náš polygonový model, ale ověřuje počet všech řádků v exportu. V samotném XLSX pro ochranná pásma a vojenské újezdy vypíše `BEZ_SAMOSTATNEHO_ZAZNAMU`, nikoliv neexistující OOP. Exportované informace mohou být starší než živá GIS data; kódy, které už v exportu nejsou, dostanou stav `KOD_NENALEZEN_V_EXPORTU` a **nepřepisují** geografický výpočet. Další položky `OOP_pouze_DRUSOP` a `OOP_pouze_geo` pomáhají konkrétně lokalizovat rozdíl.

Při publikaci na veřejném GitHubu je soubor `drusop_oop.txt` výslovně uveden v `.gitignore`; před případným publikováním hromadného exportu je třeba prověřit licenční podmínky.

### Starší možnost: exporty oddělené podle evidencí

1. V jednotlivých přehledech DR ÚSOP (EVL, PO, MZCHÚ, VZCHÚ, SCHÚ) zvolte `Export` → `Vše`, zaškrtněte minimálně **Kód** a **Orgán ochrany přírody**, uložte ve formátu `Excel (Tabbed)` (nebo `xlsx/csv`). Ideálně také `Kategorie`, pokud existuje.
2. Nerozbalené exportní tabulky dejte do `drusop_exporty/` s názvy obsahujícími `EVL`, `PO`, `MZCHU`, `VZCHU`, `SCHU` (např. `EVL.xls`, `PO.xls`). U `Excel (Tabbed)` může jít o tabulátory oddělený text, i když má soubor příponu `.xls`.
3. Spusťte:

```bash
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --drusop-export-dir=drusop_exporty --out=test_v058_drusop.xlsx
Rscript tests/overeni_v059.R test_v058_drusop.xlsx
```

Pokud export chybí, stav OOP v DR ÚSOP bude `EXPORT_CHYBI`, nikdy domyšlená hodnota. Duplicitní kódy v jednom exportu nebo absence povinných sloupců způsobí chybu. Nejdříve je nutné vždy ověřit, zda export skutečně obsahuje všechny záznamy, a nikoliv jen aktuální stránku. Počty exportů skript vypisuje do terminálu.

**Přímé automatické stažení z webového formuláře zatím není dokončené.** AOPK dokumentuje interaktivní export, nikoli stabilní HTTP API, a dostupný webový nástroj mi neposkytl samotnou odpověď po stisku tlačítka Exportovat. Neslibuji, že lze použít adresu s `EXPORT_ALL_step=1` jako přímý soubor. Pro automatizaci budeme potřebovat zachytit skutečný exportní HTTP požadavek (například v DevTools → Network → Copy as cURL) a ověřit, zda nepotřebuje cookies/session.

### Další metodická upozornění

PUOS mimo vojenské újezdy stále nejsou zahrnuty. Území se ořezávají podle sjednocení krajů ČÚZK, jejichž geometrie je pracovním referenčním podkladem, nikoli právně rozhodujícím hraničním dokumentárním dílem. Drobné mezery mezi maskou AOPK a RP nejsou samostatným OOP; jejich geometrii ukládáme pro interní analýzu. Diagnostické GPKG nikdy nezveřejňujte automaticky na veřejném GitHubu. Kontrola aktualizací podle `ZMENA_G` ještě není implementována; používá se ověřená časová cache.

**Status:** v prostředí tvorby nebylo dostupné R, takže nová verze ještě nebyla spuštěna nad skutečnými daty a je určena nejprve k lokálnímu testu.

## Nový veřejný web (v0.6.4)
Po běhu s `--mode=public` nebo `--mode=both` vzniká `site/index.html` s plnými daty přímo v souboru. Lze otevřít dvojklikem bez lokálního serveru. Nad tabulkou lze filtrovat řádky (kategorie, seznam názvů/kódů oddělený středníky), zapínat skupiny sloupců a exportovat aktuální výběr do XLSX. Export zahrnuje i řádky mimo aktuální stránku tabulky. Webová šablona se nachází v `web/index_template.html` a musí zůstat ve složce projektu.

**Test bez opětovného plného výpočtu:** samostatný demonstrační `index.html` z minulé verze dat lze otestovat nezávisle. Nová šablona se automaticky použije při dalším běhu R skriptu.

## v0.6.5
Pravidlo zaokrouhlování a přesné příkazy: `PO_NAVRATU_POKRACOVAT_ZDE.md`.
