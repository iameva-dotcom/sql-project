SQL projekt – analýza mezd, cen potravin a HDP v České republice
Cílem projektu bylo analyzovat vývoj mezd, cen vybraných potravin a ekonomických ukazatelů v ČR a odpovědět na zadané výzkumné otázky. Pro analýzu byla využita data z tabulek czechia_payroll, czechia_price, economies a countries. Pro tyto účely byly vytvořeny 2 tabulky: primární  (t_eva_malanikova_project_SQL_primary_final) a sekundární (t_eva_malanikova_project_SQL_secondary_final). 

Primární tabulka:
Primární tabulka obsahuje údaje o průměrných mzdách v jednotlivých odvětvích a průměrných cenách vybraných potravin v letech 2006–2018. Do tabulky byla zahrnuta pouze období společná pro mzdová i cenová data. 

Sekundární tabulka:
Sekundární tabulka obsahuje ekonomické ukazatele evropských států (HDP, GINI index, daňovou zátěž  a další ukazatele) v letech 2006–2018. Tato tabulka byla využita zejména pro analýzu vztahu mezi HDP, mzdami a cenami potravin.


Otázky: 
1. Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?
V průběhu sledovaného období docházelo u některých odvětví k meziročnímu poklesu mezd. V předložených datech je 25 případů takového poklesu.
 
2. Kolik je možné si koupit litrů mléka a kilogramů chleba za první a poslední srovnatelné období v dostupných datech cen a mezd?
Prvním srovnatelným obdobím je rok 2006, posledním pak rok 2018. Za průměrnou měsíční hrubou mzdu v roce 2006 bylo možné si koupit necelých 1313 kg (1312,98 kg) konzumního kmínového chleba. Oproti tomu v roce 2018 to bylo 1365 kg (1365,16 kg). Za průměrnou měsíční hrubou mzdu v roce 2006 bylo možné si koupit necelých 1466 l (1465,73 l) mléka. Oproti tomu v roce 2018 to bylo necelých 1670 l (1669,6 l) mléka. 

3. Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší procentuální meziroční nárůst)? 
V datasetu nejsou k dispozici kategorie potravin ve smyslu skupin (např. zelenina, uzeniny, maso atd.), ale pouze jednotlivé sledované položky (cukr, banány, šunkový salám atd.). Analýza proto byla provedena na úrovni konkrétních potravin. Některé potraviny zlevňovaly: cukr krystalový (-1,92 %) a rajská jablka červená kulatá (-0,74 %). Nejpomaleji pak zdražují banány žluté (0,81 %), vepřová pečeně s kostí (0,99 %) a přírodní minerální voda uhličitá (1,02 %). 

4. Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?
V letech 2006-2018 nebyl nalezen rok, ve kterém by byl meziroční nárůst cen potravin výrazně vyšší než růst mezd. Nejvyšší rozdíl byl zaznamenán v roce 2013 a činil 6,66 procentního bodu.
 
5. Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin či mzdách ve stejném nebo následujícím roce výraznějším růstem?
Analýza neprokázala jednoznačnou závislost mezi růstem HDP a růstem mezd nebo cen potravin. V některých letech lze pozorovat podobný vývoj těchto ukazatelů (například v roce 2017), avšak v jiných letech se vyvíjely odlišně. Například v roce 2015 HDP vzrostlo o 5,39 %, zatímco průměrné ceny potravin mírně poklesly. V roce 2009 HDP meziročně kleslo o 4,66 %, přesto mzdy dále rostly. Na základě dostupných dat proto nelze potvrdit jednoznačný vliv růstu HDP na růst mezd ani cen potravin.

Mezivýsledky:
- bylo identifikováno společné období pro data mezd a cen potravin v letech 2006–2018
- primární tabulka obsahuje 6498 řádků
- sekundární tabulka obsahuje 585 řádků (45 evropských států v období 2006–2018)
- bylo nalezeno 25 případů meziročního poklesu mezd
- u některých potravin nejsou dostupná data pro celé sledované období

Omezení a specifika dat:
- analýza mezd a cen potravin byla provedena pouze pro období 2006–2018, protože se jedná o společné období dostupné v obou datových zdrojích
- některé sledované potraviny nemají data pro celé období, např. položka jakostní víno bílé (kód 212101) obsahuje záznamy pouze pro část sledovaného období
- primární tabulka obsahuje 6498 řádků, teoretický počet kombinací let, odvětví a potravin je vyšší (13 let * 19 odvětví * 27 potravin = 6669), což je způsobeno chybějícími záznamy u některých položek
- pro analýzu ohledně mezd byla použita průměrná hrubá mzda na zaměstnance (value_type_code = 5958) a přepočtený počet zaměstnanců (calculation_code = 200), který zohledňuje pracovní úvazky a umožňuje lepší srovnání mezi jednotlivými odvětvími

Shrnutí:
Analýza ukázala, že mzdy ve sledovaném období dlouhodobě rostly, avšak docházelo i k jednotlivým meziročním poklesům. Kupní síla obyvatel ve vztahu k základním potravinám mezi lety 2006 a 2018 vzrostla. Nebyl nalezen rok, ve kterém by ceny potravin rostly o více než 10 procentních bodů rychleji než mzdy. Současně nebyla potvrzena jednoznačná souvislost mezi růstem HDP a růstem mezd či cen potravin.