*==============================================================================
* Estadísticas descriptivas – Panel estatal México 2015-2024
* Montos en millones de pesos de 2018 (variables en niveles)
*==============================================================================
clear all
set more off
version 16

* --- Ajusta rutas -------------------------------------------------------------
global ruta   "C:/tu/carpeta"
global datos  "$ruta/base_estados.xlsx"      // o .csv
global salida "$ruta/descriptivas.xlsx"

capture log close
log using "$ruta/descriptivas.log", replace text

*------------------------------------------------------------------------------
* 1. Importación
*------------------------------------------------------------------------------
import excel using "$datos", firstrow clear
* Si es CSV:
* import delimited using "$datos", varnames(1) encoding("utf-8") clear

capture rename año anio
capture rename ao  anio

*------------------------------------------------------------------------------
* 2. Limpieza: "Sin información", vacíos y separadores de miles
*------------------------------------------------------------------------------
local vars vab_real ied_total ied_baja ied_mediabaja ied_media ied_mediaalta ///
    ied_alta ied_manuf ied_nomanuf patentes_100kpea eci pibpc invpub_A invpub_B ///
    tasa_homic acc_credito invest_snii total_hogares_internet ///
    proteccion_derechos_propiedad proteccion_derechos_propiedad_cm ///
    tasa_informalidad workforce_baja workforce_mediabaja workforce_media ///
    workforce_manuf workforce_nomanuf horas_sem_baja horas_sem_mediabaja ///
    horas_sem_media horas_sem_manuf horas_sem_nomanuf

foreach v of local vars {
    capture confirm string variable `v'
    if !_rc {
        replace `v' = trim(`v')
        replace `v' = "" if inlist(lower(`v'), "sin información", "sin informacion", "n.d.", "nd", "-")
        destring `v', replace ignore(",")
    }
}

encode estado, gen(id_estado)
xtset id_estado anio

*------------------------------------------------------------------------------
* 3. Etiquetas
*------------------------------------------------------------------------------
label var vab_real                         "VAB real (mdp 2018)"
label var ied_total                        "IED total (mdp 2018)"
label var ied_baja                         "IED baja complejidad"
label var ied_mediabaja                    "IED media-baja complejidad"
label var ied_media                        "IED media complejidad"
label var ied_mediaalta                    "IED media-alta complejidad"
label var ied_alta                         "IED alta complejidad"
label var ied_manuf                        "IED manufacturera"
label var ied_nomanuf                      "IED no manufacturera"
label var patentes_100kpea                 "Patentes por 100 mil PEA"
label var eci                              "Índice de complejidad económica"
label var pibpc                            "PIB per cápita (pesos 2018)"
label var invpub_A                         "Inversión pública A"
label var invpub_B                         "Inversión pública B"
label var tasa_homic                       "Tasa de homicidios"
label var acc_credito                      "Acceso a crédito"
label var invest_snii                      "Investigadores SNII"
label var total_hogares_internet           "Hogares con internet"
label var proteccion_derechos_propiedad    "Protección derechos de propiedad"
label var proteccion_derechos_propiedad_cm "Protección derechos de propiedad (CM)"
label var tasa_informalidad                "Tasa de informalidad (%)"
label var workforce_baja                   "Ocupados baja complejidad"
label var workforce_mediabaja              "Ocupados media-baja complejidad"
label var workforce_media                  "Ocupados media complejidad"
label var workforce_manuf                  "Ocupados manufactura"
label var workforce_nomanuf                "Ocupados no manufactura"
label var horas_sem_baja                   "Horas semanales baja"
label var horas_sem_mediabaja              "Horas semanales media-baja"
label var horas_sem_media                  "Horas semanales media"
label var horas_sem_manuf                  "Horas semanales manufactura"
label var horas_sem_nomanuf                "Horas semanales no manufactura"

*------------------------------------------------------------------------------
* 4. Descriptivas generales (pool 2015-2024)
*------------------------------------------------------------------------------
tabstat `vars', stats(n mean sd cv min p25 p50 p75 max) ///
    columns(statistics) format(%14.2fc) varwidth(32)

tabstat `vars', stats(n mean sd cv min p25 p50 p75 max) save
matrix S = r(StatTotal)'
putexcel set "$salida", sheet("General") replace
putexcel A1 = matrix(S), names nformat("#,##0.00")
putexcel A1 = "Variable"

*------------------------------------------------------------------------------
* 5. Descomposición panel: overall / between / within
*------------------------------------------------------------------------------
xtsum `vars'

*------------------------------------------------------------------------------
* 6. Valores faltantes
*------------------------------------------------------------------------------
misstable summarize `vars'

*------------------------------------------------------------------------------
* 7. Medias y N por año
*------------------------------------------------------------------------------
preserve
    collapse (mean) `vars', by(anio)
    export excel using "$salida", sheet("Media_anio") sheetmodify firstrow(variables)
restore

preserve
    collapse (count) `vars', by(anio)
    export excel using "$salida", sheet("N_anio") sheetmodify firstrow(variables)
restore

*------------------------------------------------------------------------------
* 8. Medias por estado
*------------------------------------------------------------------------------
preserve
    collapse (mean) `vars', by(estado)
    export excel using "$salida", sheet("Media_estado") sheetmodify firstrow(variables)
restore

*------------------------------------------------------------------------------
* 9. Valores negativos (desinversión en IED)
*------------------------------------------------------------------------------
foreach v of varlist ied_* {
    quietly count if `v' < 0
    display as text %-20s "`v'" as result %6.0f r(N) " obs. negativas"
}

log close
