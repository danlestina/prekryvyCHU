# Překryvy chráněných území ČR

**Otevřený nástroj pro výpočet a prohlížení prostorových překryvů chráněných území České republiky.** Z veřejných geografických dat AOPK ČR a ČÚZK sestavuje přehled, která území se překrývají, v jakém rozsahu a které orgány ochrany přírody na jejich plochách podle geometrického modelu působí. Současně umožňuje vyhledávat nesoulady v podkladových geometriích.

Projekt je **nezávislá analytická pomůcka, nikoli úřední evidence nebo závazný právní výklad**. Výsledky závisejí na aktuálnosti a přesnosti použitých dat i na zjednodušeních popsaných níže.

## Aktuálnost a reprodukovatelnost

Každý nový výpočet uvádí **verzi programu, datum a čas výpočtu a identifikátor Git commitu** v metodice hlavního XLSX, v `site/manifest.json`, na veřejné stránce a ve vysvětlivkách uživatelského exportu. Jediným zdrojem čísla verze je `lib/verze.R`; historická označení patří do CHANGELOG. Příznak `NECOMMITOVANE_ZMENY` znamená, že místní výpočet nevznikl z čistého commitu. Výstupní datum neznamená ověření aktuálnosti každého jednotlivého právního předpisu.

Pro **OOP** mají ochranná pásma národních parků a CHKO Šumava a Labské pískovce prioritu správ příslušných NP; stejná výluka se používá i při diagnostice mezer RP. Identifikace těchto zvláštních území je přes **kódy ÚSOP**, nikoli přes názvy. Neznámá nebo nesparovaná OP se nesmí odhadovat. Regresní testy ověřují i NPR ležící v OP NP a zásadu nepřiřazovat nevyřešené části CHKO krajskému úřadu.

## Co lze zjistit

- **Překryvy území:** seznam překrývajících se lokalit, jejich počet, společnou plochu (ha) a podíl výměry cílového území (%). V závorkách za názvem každého překryvu lze nezávisle zapnout či vypnout údaj o ploše a procentu. Plochy překryvů s celou kategorií jsou počítány z **geometrického sjednocení** jednotlivých průniků, aby se stejná plocha nezapočetla vícekrát.
- **Působnost OOP:** přehled orgánů ochrany přírody geometricky přiřazených k ploše daného území, včetně výměr a jejich podílů; nepřisuzuje se automaticky jediný úřad celé lokalitě. Obě hodnoty lze ve webových popisech společně s překryvy volitelně skrývat.
- **Diagnostika dat:** neplatné geometrie, přesahy přes hranici ČR, mezery a nesoulady v geometrickém modelu OOP a vzájemné překryvy území, která se běžně překrývat nemají (MZCHÚ, VZCHÚ, EVL).
- **Volitelný výpis vybraných překryvů:** samostatný sloupec vypnutý ve výchozím nastavení. Uvádí pouze jednotlivé překryvy z kategorií zaškrtnutých ve výběru sloupců; nevypíná ani nemění „Výpis všech překryvů“. Při zapnutí skupiny RP AOPK může obsahovat také územně příslušná RP.
- **Územní obvody RP AOPK:** volitelná, standardně vypnutá skupina s počtem RP, jejich názvy, plochou a procentem z území v řádku. Jde o přímý průnik se samostatnou úplnou vrstvou hranic regionálních pracovišť AOPK ČR (AOPK/16) **na celém území ČR**, včetně NP, OP NP, vojenských újezdů i území, kde je OOP kraj. Nejde o působnost AOPK jako OOP, a proto se při výpočtu neuplatňuje priorita správních orgánů. Nevstupuje do počtu překryvů CHÚ.
- **Veřejná webová tabulka:** výběr řádků podle kategorií nebo kódů/názvů, volba kategorií překryvů a zobrazovaných údajů, řazení podle sloupců, zobrazení celého obsahu buněk a export aktuálního pohledu do XLSX. Pole **Kód a odkaz ÚSOP** otevírá evidenční kartu v DR ÚSOP, pokud poskytovatel k objektu uvádí adresu `URL_USOP`. **Každý název jednotlivého překryvu v seznamu je na webu samostatně klikací**, včetně rozbaleného obsahu buňky. Odkazy se přebírají z příslušného referenčního území, nikoli odvozují z textu názvu. Není-li odkaz dostupný, název zůstane prostým textem.

Excel standardně dovoluje jen jeden hyperlink v buňce: souhrnné společné výpisy proto zůstávají textové, ale název každého překryvu je klikací v detailním listu `Jednotlive_prekryvy` a také v samostatném listu `Odkazy_na_prekryvy` (webový export `Odkazy na překryvy`). Uživatelský XLSX navíc obsahuje samostatný list „Vysvětlivky a licence“.

Zahrnuty jsou NPR, NPP, PR, PP, NP, CHKO, EVL, ptačí oblasti, ochranná pásma ZCHÚ, smluvně chráněná území a vojenské újezdy. Kategorie jsou v přehledech seskupeny zpravidla jako **MZCHÚ → VZCHÚ → Natura 2000 → ochranná pásma → SCHÚ → vojenské újezdy**.

## Jak výpočet funguje

1. **Načtení a ověření vstupů:** veřejné vrstvy chráněných území a územních obvodů regionálních pracovišť AOPK ČR se získávají z ArcGIS REST AOPK ČR; kraje a vojenské újezdy z dat ČÚZK/RÚIAN. Cache omezuje opakované stahování, ale nesmí nahrazovat kontrolu aktuálnosti a úplnosti zdroje.
2. **Sjednocení geometrií:** výpočty probíhají v **S-JTSK (EPSG:5514)**. Podkladové polygony se ořezávají na sjednocenou hranici krajů ČÚZK, aby se v českých výměrách nezapočítávaly přesahy do zahraničí. Neplatné geometrie se pro výpočet technicky opravují a zaznamenávají v diagnostice.
3. **Prostorové průniky:** každé cílové území se porovnává se všemi referenčními územími. Vedle detailních dvojic se počítají souhrny po kategoriích.
4. **Geometrický model OOP:** z příslušných polygonových vrstev se odvozují části lokalit spadající do působnosti újezdních úřadů, správ NP, AOPK ČR a krajských úřadů. Používá se prioritní přiřazování podle územní a věcné působnosti, aby se plocha nedvojila.
5. **Nezávislá interní kontrola:** při zadání ručního exportu `drusop_oop.txt` lze vypočtené OOP porovnat s evidovanými OOP v DR ÚSOP. **Evidence DR ÚSOP nepřepisuje geometrický výpočet** a rozdíl obou zdrojů sám o sobě neznamená chybu.

### Jak číst procenta (zásadní pro interpretaci)

**Procento vyjadřuje vždy podíl plochy území uvedeného v řádku, která se překrývá s územím nebo kategorií uvedenými ve sloupci.** Jmenovatelem je vždy celková plocha území *v řádku*, nikoliv plocha území ve sloupci. Například pokud je v řádku lokalita o rozloze 100 ha a její průnik s jinou lokalitou činí 20 ha, uvede se **20 %**, bez ohledu na velikost druhé lokality. Procento se tedy při obrácení pořadí území obecně změní.

V popisech jednotlivých překryvů jsou standardně uvedeny obě hodnoty, např. `Údolí X (20 ha; 20 %)`. Dvě zaškrtávátka v části **„Údaje v závorkách“** umožní v celém zobrazení i exportu nezávisle skrýt hektary nebo procenta. Samostatné číselné sloupce tím dotčeny nejsou. Pro souhrn celé kategorie se plocha počítá z geometrického sjednocení průniků, tedy bez dvojího započtení téže části území.

U geometricky přiřazeného orgánu ochrany přírody (OOP) znamená procento podíl plochy lokality v řádku přiřazený danému úřadu; nejde o podíl lokality v územní působnosti daného úřadu. Například `AOPK ČR – RP X (80 ha; 80 %)` u území o rozloze 100 ha znamená, že model přiřazuje AOPK 80 % této lokality.

### Důležitá omezení

- **Pozemky a stavby, které tvoří součást objektů důležitých pro obranu státu mimo vojenské újezdy (PUOS), nejsou do modelu zapracovány.** Na těchto pozemcích a stavbách mohou platit jiná pravidla příslušnosti orgánů ochrany přírody než podle běžných územních hranic AOPK, správ národních parků a krajských úřadů. Proto může model na takové ploše přiřadit nesprávný úřad, i když je geometrický průnik spočítán správně. Nezohlednění těchto objektů tedy není jen zanedbatelná nepřesnost; před správním použitím je nutná individuální kontrola.
- Hranice vycházejí z digitálních zdrojů; geometrický překryv nebo neplatnost polygonu automaticky nedokazuje nesprávné právní vyhlášení.
- Velmi malé vedlejší fragmenty OOP (současně méně než 1 m² a méně než 0,001 % lokality) se nezobrazují jako další významný OOP v hlavním souhrnu, ale zůstávají v detailních datech a diagnostice.
- Referenční DR ÚSOP je **ručně pořizovaný export**. V diagnostice se uvádí datum poslední změny jeho souboru, což nemusí být datum skutečného exportu.

## Výstupy

| Umístění | Účel |
|---|---|
| `prekryvy_aktualni.xlsx` (nebo cesta z `--out`) | Veřejná analytická tabulka; hlavní list `Souhrn_po_uzemich`, detaily průniků, souhrny kategorií, geometrické OOP, metodika a zdroje |
| `site/index.html` a související soubory | Veřejný interaktivní přehled, určený i pro publikaci na GitHub Pages |
| `diagnostika/diagnostika_aktualni.xlsx` | Interní souhrn kontroly geometrie, topologie a (v režimu `both`) DR ÚSOP |
| `diagnostika/*.gpkg` | Geometrie nesouladů pro kontrolu v GIS |
| `cache/` | Pomocná mezipaměť vstupních dat, nikoli archiv finálních výsledků |

Při webovém exportu XLSX se dlouhé seznamy **nezkracují**: přesáhne-li obsah limit buňky Excelu, pokračuje v dalších sloupcích. Pokud by jeden nedělitelný záznam překročil limit, export skončí chybou místo skryté ztráty textu.

GitHub Actions zajišťují **týdenní veřejný výpočet** a zveřejnění stránky přes GitHub Pages; datované XLSX se mohou archivovat v GitHub Releases. Interní diagnostika ani ruční export DR ÚSOP se nemají publikovat. Při automatickém běhu se kontroluje úplnost vstupních i výstupních dat; při selhání se nová verze nemá publikovat. Stálá dostupnost služby však závisí na GitHubu a datových službách poskytovatelů.

## Spuštění na vlastním počítači

Vyžaduje se prostředí s funkčním **UTF-8 locale**, aby při čtení českých názvů nevznikala ztráta diakritiky. V GitHub Actions je nastaveno `C.UTF-8`. Moduly se načítají relativně k umístění skriptu, nikoli k pracovní složce; cesty k výstupům jsou naopak relativní k aktuální pracovní složce, není-li zadána absolutní cesta.

Potřebujete R a knihovny `sf`, `dplyr`, `httr`, `jsonlite` a `openxlsx` (podle použitého režimu také další balíčky). Příkazy se spouštějí ve složce projektu v terminálu RStudia nebo Git Bash, **ne** v R Console.

```bash
# Rychlá kontrola syntaxe
Rscript -e "invisible(parse(file='prekryvy_uzemi.R')); cat('SYNTAXE OK\n')"

# Test: 10 cílových území z každé kategorie, proti všem referenčním územím
Rscript prekryvy_uzemi.R --test=true --sample-n=10 --mode=both --drusop=true --drusop-file=drusop_oop.txt --out=test_v0651.xlsx

# Kontrola struktury vytvořených Excelů
Rscript tests/overeni_v063.R test_v0651.xlsx diagnostika/diagnostika_aktualni.xlsx
Rscript tests/overeni_oop_pravidel.R

# Úplný veřejný výstup bez interní diagnostiky / bez DR ÚSOP
Rscript prekryvy_uzemi.R --test=false --mode=public --out=prekryvy_aktualni.xlsx

# Úplný výstup včetně interní diagnostiky a kontroly DR ÚSOP
Rscript prekryvy_uzemi.R --test=false --mode=both --drusop=true --drusop-file=drusop_oop.txt --out=prekryvy_aktualni.xlsx

# Pouze geometrická/topologická diagnostika
Rscript prekryvy_uzemi.R --mode=diagnostic
```

Pokud Windows, Excel nebo Nextcloud při zápisu uzamkne diagnostický soubor, skript může uložit novou verzi s příponou `_pripraveno_...` a vypíše její cestu. Starý soubor pod stabilním názvem pak **nepovažujte za aktuální**.

## Datové zdroje, původ a licence

Výpočet používá především:

- **AOPK ČR – otevřené geografické vrstvy:** [Poskytování dat AOPK ČR](https://data.nature.cz/), [ArcGIS REST Opendata](https://gis.nature.cz/arcgis/rest/services/Aplikace/Opendata/MapServer). Příslušné otevřené datové sady jsou zveřejňovány pod **Creative Commons Uveďte původ 4.0 (CC BY 4.0)**; požadované označení původu je **© AOPK ČR**. Podmínky konkrétní vrstvy je třeba kontrolovat v její metadatové kartě.
- **ČÚZK – hranice krajů a vojenských újezdů z RÚIAN:** [Otevřená data ČÚZK](https://www.cuzk.gov.cz/Uvod/Produkty-a-sluzby/Otevrena-data/Otevrena-data-zakladni-informace.aspx), [licenční podmínky](https://www.cuzk.gov.cz/Predpisy/Podminky-poskytovani-prostor-dat-a-sitovych-sluzeb/Podminky-poskytovani-prostorovych-dat-CUZK.aspx). Otevřená prostorová data jsou poskytována pod **CC BY 4.0**; u výstupů se zdroj uvádí jako **„ČÚZK, [rok aktuálnosti dat]“**.

Data jsou **geometricky upravována** (ořez na ČR, opravy technicky neplatných geometrií, průniky, sjednocení a agregace); výsledky tedy nejsou nepozměněným přepisem zdrojových vrstev. Licence **MIT** v souboru [`LICENSE`](LICENSE) se týká **pouze původního programu a dokumentace**, nikoli podkladových dat AOPK/ČÚZK, případných výřezů těchto dat v testovacích souborech ani práv poskytovatelů k nim. Při šíření dat a odvozených výstupů je nutné dodržet podmínky příslušných datových sad včetně uvedení zdroje, licence, odkazu a provedených změn.

## Seznam zkratek

| Zkratka | Význam |
|---|---|
| AOPK ČR | Agentura ochrany přírody a krajiny České republiky |
| ČÚZK | Český úřad zeměměřický a katastrální |
| ÚSOP | Ústřední seznam ochrany přírody |
| DR ÚSOP | Digitální registr Ústředního seznamu ochrany přírody |
| ZCHÚ | Zvláště chráněné území |
| MZCHÚ | Maloplošné zvláště chráněné území |
| VZCHÚ | Velkoplošné zvláště chráněné území |
| NPR / NPP | Národní přírodní rezervace / národní přírodní památka |
| PR / PP | Přírodní rezervace / přírodní památka |
| NP / CHKO | Národní park / chráněná krajinná oblast |
| EVL / PO | Evropsky významná lokalita / ptačí oblast |
| OP | Ochranné pásmo |
| SCHÚ | Smluvně chráněné území |
| VÚ | Vojenský újezd |
| OOP | Orgán ochrany přírody |
| RP | Regionální pracoviště AOPK ČR |
| PUOS | Pozemky a stavby tvořící součást objektů důležitých pro obranu státu mimo vojenské újezdy |
| RÚIAN | Registr územní identifikace, adres a nemovitostí |
| S-JTSK / EPSG:5514 | Souřadnicový systém Jednotné trigonometrické sítě katastrální |
| GIS | Geografický informační systém |

## Jak projekt vznikl

Nástroj vznikal **iterativní spoluprací zadavatele projektu s ChatGPT (OpenAI)**: zadavatel formuloval požadavky na GIS analýzu, metodiku OOP, formát Excelu, diagnostiku a web; ChatGPT pomáhal navrhovat a upravovat R skripty a webové rozhraní. Následovaly skutečné místní testy, kontrola výsledků a opakované opravy na základě zjištěných chyb a připomínek. Nejde tedy o jednorázově vygenerovaný kód bez ověřování, ale zároveň žádná taková spolupráce nenahrazuje odbornou validaci dat a právního významu výstupů.

Správu repozitáře, commity a publikaci provádí jeho vlastník; ChatGPT **nemá přístup k účtu GitHub ani oprávnění samostatně odesílat změny**. Přenos aktualizací probíhá typicky jako malý ZIP obsahující jen trvalé změněné soubory, který vlastník rozbalí, zkontroluje a sám commituje.

Podrobnosti o vývoji, změnách verzí a dřívějších provozních instrukcích jsou v [`CHANGELOG.md`](CHANGELOG.md).

### Rozdíl mezi územním RP a orgánem ochrany přírody

Každé místo v ČR náleží do územního obvodu některého regionálního pracoviště AOPK ČR (RP). V nové samostatné skupině **Územní obvody RP AOPK** se tedy pro cílovou lokalitu geometricky protínají všechny územní obvody RP bez ohledu na věcnou působnost orgánů ochrany přírody (OOP). I národní park, ochranné pásmo národního parku či vojenský újezd má své RP. Když je část lokality v obvodu dvou RP, vykazují se obě a procento každého se počítá z výměry celé lokality v řádku.

**Územní příslušnost RP není právní určení OOP.** Samostatná tabulka OOP nadále používá prioritu újezdního úřadu, správy NP, AOPK a krajského úřadu. Data RP pocházejí z oficiální vrstvy „Územní obvody regionálních pracovišť AOPK ČR“ (ArcGIS REST AOPK/16). Technické drobné mezery mezi geometriemi RP se nepřidělují nejbližšímu RP, výrazné rozdíly zastavují publikaci. V hlavním XLSX je navíc detailní list `RP_uzemni_obvody`, který neobsahuje odvozenou působnost OOP.
