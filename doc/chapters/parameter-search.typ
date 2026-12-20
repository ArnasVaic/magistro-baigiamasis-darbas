#import "../config/todo.typ": todo, todo-inline

= Modelio parametrų paieška <parameter-search>

== Eksperimentiniai duomenys

#let it-ox = $"Y"_2"O"_3$
#let al-ox = $"Al"_2"O"_3$
#let yap = $"YAlO"_3$
#let yam = $"Y"_4"Al"_2"O"_9$
#let yag = $"Y"_3"Al"_5"O"_12$

#figure(
  table(
    columns: 4,
    [Temperatūra], [1300 $degree$C], [1400 $degree$C], [1600 $degree$C],
    [Praėjęs laikas], [24 val.], [6 val.], [19 val.],
    [#al-ox masės dalis (%), $p_1$], [29.26], [29.48], [29.21],
    [#it-ox masės dalis (%), $p_2$], [18.27], [19.32], [19.37],
    [(YAM) masės dalis (%), $p_3$], [15.10], [14.84], [15.08],
    [(YAP) masės dalis (%), $p_4$], [30.76], [24.30], [24.06],
    [(YAG) masės dalis (%), $p_5$], [6.61], [12.05], [12.27],
  ),
  caption: [
    Eksperimentiniai duomenys, kuriuos paruošė Vilniaus universiteto Chemijos ir geomokslų fakulteto mokslininkai, atlikdami YAG sintezės reakciją laboratorijoje. Lentelėje pateiktos skirtingų medžiagų procentinės masės dalys $p_i$ praėjus tam tikram laikui nuo reakcijos pradžios, kai reakcija vykdoma skirtingose temperatūrose.
  ],
) <experimental-data>

@experimental-data vaizduoja eksperimentinius duomenis, kuriais vadovaudamiesi bandysime rasti optimalius modelio parametrus, t. y. bandysime rasti tokius modelio parametrus, kurie minimizuoja vidutinės kvadratinės paklaidos (angl. _mean squared error_) kainos funkciją:

$
  cal(L)(bold(p), hat(bold(p))) = 1/5 sum_(i=1)^5 (p_i-hat(p)_i)^2
$ <cost-function>

Čia $hat(bold(p))$ yra modelio prognozuojamos medžiagų masės dalys. Šiam tikslui pasiekti pasinaudosime VU MIF HPC infrastruktūra, kuria naudodamiesi galėsime leisti daugelį skaičiavimo eksperimentų lygiagrečiai, tokiu būdu sutrumpinant laiką, kurio reikia norint optimizuoti modelio parametrus. Modeliams optimizuoti naudosime Optuna @akiba2019optuna -- tai atviro kodo hiperparametrų optimizavimo karkasas, skirtas Python kalbai. Kai eksperimentas vykdomas prie $1300 degree$C, gaunamas YAG procentas yra gana nedidelis, o $1400 degree$C ir $1600 degree$C eilučių duomenys skiriasi nežymiai, todėl parametrų paiešką atliksime su reakcijos, vykusios $1400 degree$C temperatūroje, duomenimis.

#let Dunit = $mu m^2 dot h^(-1)$
#let Kunit = $mu "m"^3 \/ ("mol h")$

// #figure(
//   table(
//     columns: 2,
//     [*Parameteras*], [*Reikšmė*],
//     [$D_1 (#al-ox)$], [ $1.0850 times 10^(-7) #Dunit$ ],
//     [$D_2$ (#it-ox)], [ $3.9213 times 10^(-7) #Dunit$ ],
//     [$D_3$ (YAM)], [ $2.9699 times 10^(-6) #Dunit$ ],
//     [$D_4$ (YAP)], [ $4.1412 times 10^(-8) #Dunit$],
//     [$D_5$ (YAG)], [ $3.1037 times 10^(-7) #Dunit$ ],
//     [$k_1$], [ $1.4166 times 10^13 #Kunit$ ],
//     [$k_2$], [ $6.2080 times 10^13 #Kunit$],
//     [$k_3$], [ $9.2367 times 10^12 #Kunit$],
//   ),
//   caption: [ Modelio parametrų optimizavimo rezultatai. Parametrų paieška vykdyta VU MIF HPC. Paieškai buvo naudota 16 lygiagrečiai veikiančių darbininkų (_angl. worker_), kiekvienas kurių atliko $100$ bandymų. Parametrų paieška užtruko 13 min 35s. ],
// ) <optim-results>

// @optim-results vaizduoja rastą parametrų rinkinį, su kuriais kainos funkcija pasiekė mažiausią reikšmę -- 1.9634. Galime palyginti medžiagų masės dalis tarpusavyje:

// #figure(
//   table(
//     columns: 6,
//     [],
//     [#al-ox masės dalis (%), $p_1$],
//     [#it-ox masės dalis (%), $p_2$],
//     [(YAM) masės dalis (%), $p_3$],
//     [(YAP) masės dalis (%), $p_4$],
//     [(YAG) masės dalis (%), $p_5$],

//     [Modelis], [26.59], [20.26], [14.78], [24.02], [14.35],
//     [Eksperimentas], [29.21], [19.37], [15.08], [24.06], [12.27],
//     [*Skirtumas*], [-3.38%], [+0.89%], [-0.3%], [-0.04%], [+2.08%],
//   ),
//   caption: [Eksperimento ir modelio rezultatų palyginimas. Medžiagų masės dalys, kai reakcija vyksta 1400 $degree$C temperatūroje 6 val. Paskutinėje eilutėje žymi skirtumą tarp modelio ir eksperimento masės dalių.],
// ) <percentage-compare>

// @percentage-compare matome, kad tarp tikrųjų ir modelio prognozuojamų masės dalių nėra dideli, tačiau praktiniam panaudojimui išlieka reikšmingi, ypač produkto YAG ir #al-ox masės dalies procentai. Tai galėtų lemti keletas priežasčių -- modelis yra per paprastas ir neapima reikšmingų cheminių arba fizinių procesų, vykstančių reakcijos metu, taip pat ieškant parametrų galėjo būti atliekama daugiau bandymų.

== Pradinių sąlygų pasirinkimas

Turime tris skirtingus pradinės sąlygos konstrukcijos metodus ir kainos funkciją, kuri nusako, kaip tiksliai duotas parametrų rinkinys atitinka realius duomenis. Kitas žingsnis būtų atlikti daugybę bandymų su kiekviena konstrukcija ir rasti pakankamai gerą parametrų rinkinį, tačiau susiduriame su problema -- ideali pradinė sąlyga yra deterministinė, todėl jai toks algoritmas tiktų, tačiau kiti du apibrėžti konstrukcijos būdai šios savybės neturi. Tai reiškia, kad, atlikdami bandymus, kiekvieną kartą naudotųme skirtingą parametrų rinkinį ir skirtingą pradinę sąlygą -- tai apsunkintų parametrų paiešką, nes tas pats parametrų rinkinys beveik visada grąžintų skirtingą reakcijos trukmę. Kad tai kompensuotume, su šiomis pradinėmis sąlygomis reikėtų atlikti daug daugiau bandymų.

Šią problemą spręsime paprastu būdu: @random-squares-duration-histograms bei @perlin-distribution-histogram atlikome daug eksperimentų, kurių metu radome pradinių sąlygų reakcijos trukmės medianas. Kiekvienai pradinei sąlygai pasirinksime 3 konkrečius egzempliorius. Pirmą egzempliorių pasirinksime tokį, kurio reakcijos trukmė yra arčiausiai medianos. Antras ir trečias egzemplioriai bus atitinkamai pasirenkami vietoje medianos taikantis į pirmąjį ir trečiąjį kvartilius. Visiems šiems egzemplioriams parametrų paiešką vykdysime atskirai. Pasirinktus egzempliorius matome @end-time-quartile-examples

// #todo[
//   Key details for the text about @end-time-quartile-examples:
//   - Goal: pick representative initial conditions for the parameter search, i.e. ones whose reaction end time is typical for their distribution.
//   - Largest size $n = 16$ ($16 times 16 mu m$), 1000 trials per IC type, same data as @random-squares-end-time-distribution and @perlin-end-time-distribution (same model parameters, $20n times 20n$ mesh, same time step, end at 10% of reagent mass).
//   - For each IC type, the trial whose end time is closest to $Q_1$, the median and $Q_3$ is chosen.
//   - Random squares: $Q_1$ trial 814 ($123.4$ s), median trial 287 ($161.2$ s), $Q_3$ trial 383 ($218.0$ s).
//   - Perlin ($n = 16$ lattice, $t = 0.5$): $Q_1$ trial 2 ($21.6$ s), median trial 12 ($22.6$ s), $Q_3$ trial 18 ($23.6$ s).
//   - Perlin end times only take values $0.2$ s apart (the step has reached $Delta t_"max"$), so many trials tie; the lowest trial number among them is taken.
//   - Visible in the figure: Perlin regions are smaller than a $1 mu m$ particle, random squares join into clusters several particles wide.
//   - Script: `py/results/reaction_end_time_based_on_size/quartile_examples.py`.
// ]

#figure(
  image("../assets/diagrams/end-time-quartile-examples.png", width: 85%),
  caption: [
    Pasirinkti reprezentatyvūs pradinių sąlygų egzemplioriai parametrų paieškai. Pirma eilutė -- atsitiktinai išdėstytos idealios dalelės, antra eilutė -- Perlino triukšmu grįsta pradinė sąlyga. Plotų atspalvis žymi skirtingas medžiagas. Dalelių skaičius per ašį $n=16$, o $t$ žymi kiekvieno egzempliorio reakcijos trukmę.
  ],
) <end-time-quartile-examples>

== Darbas su VU MIF HPC

#include "../assets/diagrams/parameter-search/hpc-setup.typ"

// #todo[
//   Key details for the text about the HPC setup (@hpc-setup):
//   - One SLURM job array of 7 tasks (`script/fit_ic_params_hpc.sh`, `--array=0-6`), one task per initial condition: the ideal one and the Q1, median and Q3 instances of random squares and Perlin noise.
//   - Each task: 1 node, 32 CPUs, 4 h limit. One Python process runs one Optuna study with 32 threads; the solver is single threaded and releases Python's GIL, so the 32 solves run in parallel.
//   - Each thread runs trials one after another, about 47 each, until the study holds 1500 finished trials (completed + failed).
//   - Sampler: TPE (multivariate) with constant liar, so parallel threads do not propose the same point. The first trial is the earlier fit on the 1 #sym.times 1 $mu$m checkerboard.
//   - Every study has its own journal (`optuna-journal.log`); threads instead of processes so only one process writes it (file locks are slow on Lustre). A timed out task resumes from the journal when resubmitted.
//   - One trial: 8 parameters (log-uniform $D_1, ..., D_5$, $k_1, k_2, k_3$) #sym.arrow solve for 6 h of simulated time ($Delta t = 1$ s) on 16 #sym.times 16 particles (20 cells per particle) #sym.arrow mass fractions $hat(bold(p))$ #sym.arrow loss against @experimental-data. Trials with blow-ups or negative concentrations fail.
//   - Temperature is not a model input: the fitted $D_i, k_j$ are the values at 1400 #sym.degree\C only because they are fitted to the 1400 #sym.degree\C experiment.
//   - Cost: about 45 s per solve, about 40 min per case.
// ]

Prieš atlikdami parametrų paiešką naudodami HPC, pasiruošiame 7 pradines sąlygas -- vieną idealios pradinės sąlygos egzempliorių (užtenka vieno, nes jis visada toks pat) ir du rinkinius nedeterministinėms pradinėms sąlygoms. @hpc-setup "Atsitiktinė" žymi pradinę sąlygą, kurioje atsitiktinai išdėstytos idealios dalelės, o "Perlino" žymi Perlino triukšmu grįstą pradinę sąlygą. Abu šiuos rinkinius sudaro pradinių sąlygų egzemplioriai, kurie yra arčiausiai pirmojo ar trečiojo kvartilio arba medianos pagal reakcijos trukmę, kaip pavaizduota @end-time-quartile-examples

Kiekvienam pradinės sąlygos egzemplioriui yra skiriamas vienas SLURM darbas (angl. _SLURM job_). Tai yra superkompiuterio abstrakcija, skirta nepriklausomiems skaičiavimams paleisti. Šiuo atveju visų 7 pradinių sąlygų egzempliorių bandymai vyksta nepriklausomai.

Kiekvienai pradinei sąlygai atliekama 1500 bandymų, kurių metu yra sprendžiama YAG sintezės reakcijos lygčių sistema su skirtingais fizikinių parametrų rinkiniais -- difuzijos $D_1, dots, D_5$ ir reakcijos $k_1, k_2, k_3$ konstantomis, bendrai diagramoje pažymėtomis $bold(theta)$. Iš kiekvieno bandymo rezultatų galime apskaičiuoti masės dalis $hat(bold(p))$, kurias lyginant su tikrosiomis gauname kainos funkcijos $cal(L)$ reikšmes. Bandymai buvo atliekami lygiagrečiai naudojant 32 loginius procesorius.

Rezultatams saugoti, bandymams organizuoti ir parametrams parinkti naudojame Optuna @akiba2019optuna karkasą, kuris atlieka Bajeso stiliaus paiešką (angl. _Bayesian style search_) su duota kainos funkcija. Šiuo atveju naudosime funkciją, apibrėžtą @cost-function[lygtyje]. Optuna visų bandymų kainos reikšmes ir papildomus metaduomenis išsaugo artefakte, kuris dar vadiniamas žurnalu. Pagrindinis procesas, kuris orkestruoja visą šį darbą, yra vadinamas Optuna tyrimu.

== Pirminiai paieškos rezultatai

#figure(
  table(
    columns: 9,
    align: (left, ..((center + horizon),) * 8),
    table.header(
      table.cell(rowspan: 2)[],
      table.cell(rowspan: 2)[*Ideali*],
      table.cell(colspan: 3)[*Atsitiktinė*],
      table.cell(colspan: 3)[*Perlino*],
      table.cell(rowspan: 2)[*Iš viso*],
      [$Q_1$], [Mediana], [$Q_3$], [$Q_1$], [Mediana], [$Q_3$],
    ),
    [Realus laikas, val.], [3.06], [3.24], [3.24], [3.20], [3.24], [3.19], [3.21], [3.24],
    [CPU laikas, val.], [96.8], [102.7], [102.7], [101.7], [102.9], [101.3], [101.8], [709.9],
    [Vid. sprendimo trukmė, s], [228], [242], [242], [239], [242], [238], [239], [239],
  ),
  caption: [Atliktų bandymų statistika su skirtingomis pradinėmis sąlygomis ir jų egzemplioriais.],
) <hpc-compute-cost>

@hpc-compute-cost vaizduoja atliktų bandymų statistiką -- skaičiavimas užtruko daugiau nei 3 valandas tikro laiko, per kurį 32 loginiai procesoriai vykdė 1500 bandymų kiekvienai iš 7 pradinių sąlygų. Iš viso sunaudota apie 710 val. CPU laiko. Vidutinė vieno bandymo trukmė siekia apie 4 min.

// #todo[
//   Key details for the text about @search-history:
//   - 5:3 run, data `py/results/ic_param_search/data/`. Grey dots: loss $cal(L)$ of every finished trial (log scale); lines: best loss so far per instance.
//   - Trial 0 (the enqueued earlier fit) is left out; the TPE sampler still used it as an observation.
//   - All cases: best loss falls from about $5 dot 10^2$ to about 40 within the first ~100 trials.
//   - Then a shared plateau at $cal(L) approx 38$ for about 500–800 trials, the same value in every case (likely a common local minimum, not checked).
//   - Break-off from the plateau between trials ~550 (random squares $Q_3$) and ~1200 (Perlin median), ending at $cal(L) approx 1$–$2.5$.
//   - Random squares median and Perlin median still improve near trial 1300, so 1500 trials may not be enough for them.
//   - Script: `py/results/search_visuals/history.py`.
// ]

#figure(
  image("../assets/diagrams/parameter-search/search-history.png", width: 100%),
  caption: [
    Pradinių sąlygų ir jų egzempliorių paieškos procesas -- kainos funkcijos reikšmės priklausomybė nuo atliktų bandymų skaičiaus. Ryškios linijos vaizduoja geriausią kainos funkcijos reikšmę iki to momento.],
) <search-history>

@search-history galime pastebėti kelius įdomius momentus -- visos septynios pradinės sąlygos pasižymi tuo, kad paieškos procesas po maždaug pirmo šimto eksperimentų pasiekė plokštumą, kurioje kainos funkcijos reikšmė vis dar buvo gana didelė, tačiau praėjus keliems šimtams bandymų pavyko rasti tokius parametrų rinkinius, su kuriais skirtumai nuo tikrųjų reikšmių skiriasi daugiausiai apie 2.5 procentinio punkto, kaip pavaizduota @mass-parts Taip pat galime pastebėti, kad abiejų nedeterministinių pradinių sąlygų atveju, vykdant paiešką su medianos egzemploriumi, įveikti šią plokštumą prireikė gerokai daugiau eksperimentų negu $Q_1$ arba $Q_3$ atveju.

// #todo[
//   Key details for the text about @mass-parts:
//   - 5:3 run, best trial of every instance (trial 0, the earlier fit, left out). Each point: predicted minus experimental mass fraction $hat(p)_i - p_i$ in percentage points; zero line = experiment. Under each species: its experimental value $p_i$.
//   - Lines only help follow one instance across the species, the order of the species means nothing.
//   - Al#sub[2]O#sub[3] is 1.7–2.5 p.p. too low in every instance and Y#sub[2]O#sub[3] 0.4–1.8 p.p. too high in every instance: the same in all IC types, so not a D/k effect. Likely the 5:3 starting composition, while the experiment's percentages imply about 5:2.79 (the 5:2.79 run reaches best $cal(L)$ 0.10–0.63 against 1.22–2.44 here).
//   - YAM, YAP, YAG: within about ±2.5 p.p., no IC type is consistently better. Largest misses: random squares median YAP (+2.4), ideal YAM (+2.1).
//   - Perlin instances agree with each other more closely than the random squares instances.
//   - Best losses 1.22–2.44 are close, but each reaches them with a different error pattern over the species.
//   - Script: `py/results/search_visuals/mass_parts.py`.
// ]

#figure(
  image("../assets/diagrams/parameter-search/mass-parts.png", width: 100%),
  caption: [Skirtumai tarp tikrųjų masės dalių reikšmių ir tų, kurios buvo apskaičiuotos modeliuojant reakciją su parametrų rinkiniais, kurių kainos funkcijų reikšmės yra mažiausios. Linijos jungia to paties egzemplioriaus masės dalių skirtumų reikšmes skirtingoms medžiagoms.],
) <mass-parts>

@mass-parts matome skirtumus tarp kompiuteriniu modeliu gautų ir tikrųjų masės dalių procentų po 6 h reakcijos naudojant pradinę sąlygą su $5 : 3$ reagentų santykiu. Šie rezultatai rodo, kad modeliuojant skirtingas pradines sąlygas paklaida išlieka gana maža, tik apie 2.5 procentinio punkto. Verta pastebėti, kad skirtumai tarp skirtingų tos pačios sąlygos egzempliorių dažnai yra didesni negu tarp to paties tipo egzempliorių skirtingo tipo sąlygose, pavyzdžiui, skirtumas tarp Perlino egzempliorių $Q_3$ ir medianos yra $Delta cal(L) = 0.05$, o tarp $Q_3$ atsitiktinių dalelių ir Perlino egzempliorių $Delta cal(L) = 0.01$.

#todo["dažnai" is shaky: the same quartile across the two types differs by 0.01 ($Q_3$), 0.42 ($Q_1$) and 1.16 (median). The within-type ranges are a fairer comparison: random squares $cal(L) = 1.22 dots 2.44$, Perlin $1.23 dots 1.81$. With one search per instance, differences of a few hundredths are within search noise.] 

// Bendrai tai rodo, kad egzemplioriaus kvartilės pasirinkimas turi daugiau įtakos rezultatui nei pradinės sąlygos tipas.

// #todo[
//   Key details for the text about @best-params and @best-params-table:
//   - 5:3 run, best trial of every instance (trial 0, the earlier fit, left out): trials 1319 (ideal), 945 / 1321 / 1263 (random squares $Q_1$ / median / $Q_3$), 1406 / 1277 / 1119 (Perlin). Values are $log_(10)$, $D$ in µm#super[2]/s, $k$ in µm#super[3]/(mol s) (the search itself runs in m, +12 / +18 orders). Figure y ranges = search ranges ($D$: $-8 dots 0$, $k$: $6 dots 12$). Lines only help follow one instance.
//   - $k$ is pinned down: $k_2 approx 10^(9.8)$ and $k_3 approx 10^(8.6 dots 8.9)$ in all 7 instances, $k_1$ within one order ($9.8 dots 10.8$).
//   - $D$ spreads over 6–7 orders: $D_1$, $D_2$ between $10^(-5)$ and $10^(-8)$, $D_3$ … $D_5$ between $10^0$ and $10^(-6)$.
//   - Still a common shape: $D_1$, $D_2$ low, $D_3$ high, $D_4$ low, $D_5$ high; the $Q_1$ instances deviate most. Likely each $D$ only has to be on the right side of a threshold, not a specific value.
//   - $D_3$ sits at the upper search limit ($approx -0.3$ vs $0$) in 4 instances. Above about $10^(-2)$ µm#super[2]/s the result no longer depends on $D$ (domain mixes faster than it reacts, see `cases.py`), so only "large" is determined.
//   - Argument: the mass fractions after 6 h determine the reaction rates but hardly the diffusion coefficients; $D$ needs other data, e.g. several time points or spatially resolved measurements.
//   - Script: `py/results/search_visuals/best_params.py`.
// ]

#figure(
  image("../assets/diagrams/parameter-search/best-params.png", width: 100%),
  caption: [
    Geriausių parametrų rinkiniai nagrinėtoms pradinėms sąlygoms. Skirtingų pradinių sąlygų rinkiniai vaizduojami atskirai. Difuzijos ir reakcijos koeficientai taip pat pavaizduoti atskirai.
  ],
) <best-params>

@best-params matome, kad skirtumas tarp reakcijos koeficientų $k_i$, gautų modeliuojant skirtingas pradines sąlygas (diagramoje vertikalus skirtumas tarp greta esančių skirtingos spalvos taškų), nėra didelis -- daugeliu atveju skirtumas nesiekia vienos eilės. Taip nutinka dėl to, kad pasirinkti reakcijos parametrai turi tiesioginį poveikį masės dalių procentams reakcijos pabaigoje. Tuo tarpu difuzijos koeficientų skirtumai visais atvejais yra ganėtinai dideli -- ypač gerai tai galima matyti atsitiktinių dalelių atveju, kai skirtumas tarp difuzijos koeficiento $D_2$, gauto modeliuojant $Q_1$ egzempliorių, ir medianos egzempliorių yra apie 3 eilės. Taip galėtų nutikti dėl to, kad turimi eksperimentiniai duomenys nesuteikia informacijos ir apribojimų medžiagų difuzijai. Apytikslės gautų parametrų reikšmės yra pateiktos lentelėje @best-params-table[].

#figure(
  {
  set text(size: 10pt)
  table(
    columns: 8,
    align: (left, ..((center + horizon),) * 7),
    table.header(
      table.cell(rowspan: 2)[],
      table.cell(rowspan: 2)[*Ideali*],
      table.cell(colspan: 3)[*Atsitiktinė*],
      table.cell(colspan: 3)[*Perlino*],
      [$Q_1$], [Mediana], [$Q_3$], [$Q_1$], [Mediana], [$Q_3$],
    ),
    [$D_1$], [$1.62 dot 10^(-6)$], [$6.12 dot 10^(-6)$], [$6.01 dot 10^(-7)$], [$1.71 dot 10^(-7)$], [$1.15 dot 10^(-6)$], [$7.75 dot 10^(-7)$], [$1.98 dot 10^(-8)$],
    [$D_2$], [$3.27 dot 10^(-7)$], [$2.91 dot 10^(-8)$], [$1.05 dot 10^(-5)$], [$1.41 dot 10^(-5)$], [$4.41 dot 10^(-7)$], [$1.58 dot 10^(-6)$], [$3.70 dot 10^(-6)$],
    [$D_3$], [$1.28 dot 10^(-2)$], [$6.32 dot 10^(-3)$], [$4.93 dot 10^(-1)$], [$4.00 dot 10^(-1)$], [$2.85 dot 10^(-2)$], [$5.02 dot 10^(-1)$], [$5.36 dot 10^(-1)$],
    [$D_4$], [$1.12 dot 10^(-5)$], [$1.34 dot 10^(-6)$], [$1.01 dot 10^(-5)$], [$2.38 dot 10^(-5)$], [$2.63 dot 10^(-4)$], [$3.62 dot 10^(-5)$], [$5.38 dot 10^(-5)$],
    [$D_5$], [$5.58 dot 10^(-3)$], [$1.40 dot 10^(-1)$], [$3.40 dot 10^(-3)$], [$5.81 dot 10^(-3)$], [$2.38 dot 10^(-2)$], [$1.16 dot 10^(-2)$], [$1.30 dot 10^(-2)$],
    table.hline(),
    [$k_1$], [$6.32 dot 10^(9)$], [$9.39 dot 10^(9)$], [$1.91 dot 10^(10)$], [$1.05 dot 10^(10)$], [$6.87 dot 10^(10)$], [$1.46 dot 10^(10)$], [$1.87 dot 10^(10)$],
    [$k_2$], [$6.10 dot 10^(9)$], [$6.18 dot 10^(9)$], [$5.99 dot 10^(9)$], [$5.75 dot 10^(9)$], [$6.00 dot 10^(9)$], [$6.25 dot 10^(9)$], [$5.81 dot 10^(9)$],
    [$k_3$], [$7.44 dot 10^(8)$], [$6.16 dot 10^(8)$], [$4.25 dot 10^(8)$], [$5.60 dot 10^(8)$], [$7.86 dot 10^(8)$], [$7.20 dot 10^(8)$], [$7.64 dot 10^(8)$],
    table.hline(),
    [$cal(L)$], [1.82], [1.39], [2.44], [1.22], [1.81], [1.28], [1.23],
  )
  },
  caption: [Apytikslės rastų parametrų rinkinių reikšmės skirtingoms pradinėms sąlygoms, jų egzemplioriams ir kainos funkcijos reikšmės kiekvienam rinkiniui. Konstantų matavimo vienetai: $[D_i] = mu"m"^2 \/ "s"$, $[k_i] = mu"m"^3 \/ ("mol" dot "s")$.],
) <best-params-table>
