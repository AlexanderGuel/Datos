*==============================================================================
* Limpieza y estadísticas descriptivas (base ya cargada en Stata)
*==============================================================================

*------------------------------------------------------------------------------
* 1. Limpieza: texto -> numérico
*------------------------------------------------------------------------------
* Variables que Stata leyó como texto (excepto estado)
ds estado, not
ds `r(varlist)', has(type string)
local texto `r(varlist)'

foreach v of local texto {
    replace `v' = strtrim(`v')
    replace `v' = "" if inlist(lower(`v'), "sin información", "sin informacion", "n.d.", "nd", "-", ".")
    destring `v', replace ignore(",")
}

* Verificación: debe quedar solo "estado" como texto
ds, has(type string)

*------------------------------------------------------------------------------
* 2. Lista de variables
*------------------------------------------------------------------------------
local vars vab_real ied_total ied_baja ied_mediabaja ied_media ied_mediaalta ///
    ied_alta ied_manuf ied_nomanuf patentes_100kpea eci pibpc invpub_A invpub_B ///
    tasa_homic acc_credito invest_snii total_hogares_internet ///
    proteccion_derechos_propiedad proteccion_derechos_propiedad_cm ///
    tasa_informalidad workforce_baja workforce_mediabaja workforce_media ///
    workforce_manuf workforce_nomanuf horas_sem_baja horas_sem_mediabaja ///
    horas_sem_media horas_sem_manuf horas_sem_nomanuf

*------------------------------------------------------------------------------
* 3. Estadísticas descriptivas
*------------------------------------------------------------------------------
tabstat `vars', stats(n mean sd min p50 max) columns(statistics) ///
    format(%14.2fc) varwidth(32)

* Faltantes por variable
misstable summarize `vars'

* (Opcional) descomposición panel overall / between / within
encode estado, gen(id_estado)
xtset id_estado año
xtsum `vars'

*------------------------------------------------------------------------------
* 4. (Opcional) exportar a Excel
*------------------------------------------------------------------------------
tabstat `vars', stats(n mean sd min p50 max) save
matrix S = r(StatTotal)'
putexcel set "descriptivas.xlsx", sheet("Descriptivas") replace
putexcel A1 = matrix(S), names nformat("#,##0.00")
putexcel A1 = "Variable"
