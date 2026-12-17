#heading(numbering: none, "Išvados ir rezultatai")

#heading(numbering: none, "Rezultatai", level: 2)

Šiame darbe buvo įgyvendinti šie uždaviniai:

- Sukonstruotas matematinis YAG sintezės modelis remiantis pilnomis cheminėmis reakcijomis

- Remiantis matematiniu modeliu, sudarytas skaitinis modelis

- Sudaryta modulinė kompiuterinio modelio architektūra, leidžianti pasirinkti laiko žingsnio, sprendinio saugojimo, reakcijos stabdymo ir kitus komponentus

- Naudojant C++ kalbą įgyvendintas kompiuterinis YAG sintezės modelis
- Sukurtos kompiuterinio modelio sąsajos Python kalbai

- Verifikuoti skaitinio modelio rezultatai. Vienas svarbiausių verifikavimo rezultatų -- YAG sintezės modelis tenkina masės tvermės dėsnį

- Sudarytos padidintų pradinių sąlygų konstrukcijos ir ištirtos jų savybės

- Naudojant VU MIF HPC infrastruktūrą buvo rasti modelio parametrų rinkiniai skirtingiems padidintų pradinių sąlygų konstrukcijų egzemplioriams, su kuriais modelio apskaičiuotos masės dalys atitinka eksperimentinius duomenis (skiriasi mažiau nei 3 procentiniais punktais)

#heading(numbering: none, "Išvados", level: 2)

- Sukurtas modelis ir rasti parametrų rinkiniai atkartoja bendrą reakcijos eigą ir eksperimento metu pastebimą medžiagų masės dalių pasiskirstymą, tačiau skirtumai išlieka pastebimi: modelio apskaičiuotos medžiagų masės dalys nuo tikrųjų reikšmių gali skirtis iki 3 procentinių punktų (absoliuti paklaida).

- Sukurtas modelis buvo pritaikytas tik galutinėms medžiagų masės dalims prognozuoti, nes eksperimentinių duomenų apie jų kitimą reakcijos eigoje nėra.

- Nepriklausomai nuo pradinės sąlygos, rasti reakcijos greičio koeficientai turi panašias reikšmes, kurios ir tarp skirtingų to paties tipo pradinės sąlygos egzempliorių beveik visais atvejais skiriasi nežymiai. Tai rodo, kad eksperimentiniai duomenys, nors ir mažos apimties, suteikia pakankamai informacijos reakcijos greičiui nustatyti.

- To negalima pasakyti apie difuzijos koeficientus: nustatytos tos pačios medžiagos difuzijos konstantos gali skirtis keliomis eilėmis, todėl tikslesniam jų nustatymui reikia kitokio pobūdžio duomenų.

- Nepriklausomai nuo pradinės sąlygos, rasti parametrų rinkiniai atkartoja eksperimentinius rezultatus panašiu tikslumu ($cal(L)$ reikšmės svyruoja nuo $1.22$ iki $2.44$). Tai rodo, kad pradinės sąlygos konstrukcija neturi didelio poveikio rezultatams, todėl gali būti pasirinkta remiantis kitais kriterijais.

// - Perlino triukšmu grįstos pradinės sąlygos modeliavimas atskleidė keletą naudingų savybių -- ši pradinė sąlyga yra paranki modeliuojant didesnes erdves, kai viena iš dažniausiai kylančių praktinių problemų yra sprendimo greitis.

- Didėjant modeliuojamai erdvei, Perlino triukšmu grįstos pradinės sąlygos reakcijos trukmės mediana, artėdama prie ribinės reikšmės, nežymiai sumažėja. Tai padeda valdyti eksperimento trukmę, priešingai nei pradinės sąlygos, kurių reakcijos trukmės mediana auga (pavyzdžiui, atsitiktinis idealių dalelių išdėstymas).

- Didėjant modeliuojamai erdvei, Perlino triukšmu grįstos pradinės sąlygos reakcijos trukmės deviacija greitai nyksta, todėl statistiškai patikimiems rezultatams pakanka mažiau bandymų nei su pradinėmis sąlygomis, kurios šia savybe nepasižymi.

- Atsitiktinai išdėstytų idealių dalelių konstrukcija yra pagal apibrėžimą nedeterministiška, tačiau dėl to, kad dalelės yra modeliuojamos kaip idealūs kvadratai, mažas modeliuojamos erdvės pasirinkimas lemia nedidelį struktūriškai skirtingų pradinių sąlygų skaičių, dėl kurio reakcijos trukmės pasiskirstymas įgauna kelias viršūnes. Ši problema dingsta didinant modeliuojamos erdvės dydį.

- Atsitiktinai išsidėsčiusių idealių dalelių pradinės sąlygos gali būti ypač nepalankios -- reakcijos trukmė gali būti stipriai padidėjusi. Šie atvejai yra reti, tačiau gali iškreipti vidurkį, todėl atliekant analizę verta žiūrėti į medianą.
