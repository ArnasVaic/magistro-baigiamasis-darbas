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

- Atliekant Monte Karlo tipo bandymus su padidintomis pradinėmis sąlygomis naudoti Perlino triukšmu grįsta konstrukcija yra pravarčiau negu atsitiktinai išdėstytų idealių dalelių dėl keletos priežasčių, pagrindinės, kurių yra: didėjant modeliuojamų dalelių skaičiui mažėja reakcijos trukmė, kuri mažina ir sprendimo trukmę, tai padeda subalansuoti eksperimento trukmę, nes bendru atveju sprendimo trukmė didinat modeliuojamų  dalelių skaičių greitai auga. Kita svari priežastis yra ypač maža reakcijos trukmės dispersija, kas leidžia atlikti mažesnį kiekį eksperimentų norint gauti statistiškai reikšmingus rezultatus.

- Rezultatai rodo, kad nepriklausomai nuo nagrinėtos pradinės sąlygos rasti reakcijos greičio koeficientai turi panašias reikšmes, kurios ir tarp skirtingų to pačio tipo pradinės sąlygos egzempliorių beveik visais atvejais skiriasi nežymiai, tai rodo, kad eksperimentiniai duomenys, nors ir mažos apimties, suteikia pakankamai informacijos, kad nustatyti reakcijos greitį. To paties negalima pasakyti apie difuzijos koeficientus, eksperimentai rodo, kad skirtumai tarp nustatytų tos pačios medžiagos difuzijos greičio konstantų gali siekti kelias eiles, todėl tikslesniam šių konstantų nustatymui reikia kitokio pobudžio duomenų.

- Atsitiktinai išdėstytų idealių dalelių konstrukcija yra sukonstruota tokiu būdu, kad būtų nedeterministiška, tačiau dėl to, kad dalelės yra modeliuojamos kaip idealūs kvadratai, mažas dalelių skaičiaus pasirinkimas lemia nedidelį struktūriškai skirtingų pradinių sąlygų skaičių, dėl kurio

- Sukurtas modelis ir rasti parametrų rinkiniai atkartoja bendrą reakcijos eigą ir medžiagų masės dalių pasiskirstymą, pastebimą eksperimento metu, tačiau skirtumai išlieka pastebimi: modelio apskaičiuotos medžiagų masės dalys gali skirtis iki 3~% (absoliuti paklaida procento punktais) nuo tikrųjų reikšmių.

- Sukurtas modelis buvo pritaikytas tik galutinėms medžiagų masės dalims prognozuoti, nes eksperimentinių duomenų apie medžiagų masės dalių kitimą reakcijos eigoje nėra.

