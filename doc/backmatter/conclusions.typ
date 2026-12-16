#heading(numbering: none, "Išvados ir rezultatai")

== Rezultatai

Šiame darbe buvo įgyvendinti šie uždaviniai:

- Sukonstruotas matematinis YAG sintezės modelis remiantis pilnomis cheminėmis reakcijomis

- Remiantis matematiniu modeliu, sudarytas skaitinis modelis

- Sudaryta modulinė kompiuterinio modelio architektūra, leidžianti pasirinkti laiko žingsnio, sprendinio saugojimo, reakcijos stabdymo ir kitus komponentus

- Naudojant C++ kalbą įgyvendintas kompiuterinis YAG sintezės modelis
- Sukurtos kompiuterinio modelio sąsajos Python kalbai

- Verifikuoti skaitinio modelio rezultatai. Vienas svarbiausių verifikavimo rezultatų -- YAG sintezės modelis tenkina masės tvermės dėsnį

- Sudarytos padidintų pradinių sąlygų konstrukcijos ir ištirtos jų savybės

- Naudojant VU MIF HPC infrastruktūrą buvo rasti modelio parametrų rinkiniai skirtingiems padidintų pradinių sąlygų konstrukcijų egzemplioriams, su kuriais modelio apskaičiuotos masės dalys atitinka eksperimentinius duomenis (skiriasi mažiau nei per 3 procentinius punktus)

== Išvados

- Sukurtas modelis ir rastas parametrų rinkinys atkartoja bendrą reakcijos eigą ir medžiagų masės dalių pasiskirstymą, pastebimą eksperimento metu, tačiau skirtumai išlieka pastebimi: modelio apskaičiuotos medžiagų masės dalys gali skirtis iki 3~% nuo tikrųjų reikšmių.

- Sukurtas modelis buvo pritaikytas tik galutinėms medžiagų masės dalims prognozuoti, nes eksperimentinių duomenų apie medžiagų masės dalių kitimą reakcijos eigoje nėra.

