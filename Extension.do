* Naika Jean Baptiste
* Extension for Krueger and Angrist's table

set more off
capture log close _all
clear all

global proj "/Users/naikajeanbaptiste/Documents/Eco 726/Project 2"
global raw     "$proj"
global tables  "$proj/tables"
global logs    "$proj/logs"

* Create folders if they don't exist
capture mkdir "$tables"
capture mkdir "$logs"

* ---- OPTIONAL: log file for tables ----
log using "$logs/tableVII.log", name(tb) replace 

use "$raw/raw_data.dta", clear


rename v1  age 
rename v2  ageq
rename v4  educ
rename v5  enocent
rename v6  esocent
rename v9  lwklywge
rename v10 married
rename v11 midatl
rename v12 mt
rename v13 neweng
rename v16 census
rename v18 qob
rename v19 race
rename v20 smsa
rename v21 soatl
rename v24 wnocent
rename v25 wsocent
rename v27 yob


* verifying the data 
keep if census==80
assert census==80 

replace yob = yob - 1900 if yob >= 1900

keep if inrange(yob, 40, 49)

drop if missing(lwklywge, educ, qob, yob)


gen q2 = (qob == 2)
gen q3 = (qob == 3)
gen q4 = (qob == 4)

gen ageqsq = ageq^2

**************** Part 1: Analyzing whether school re-enrollment differs by race


* Interaction term between race and education
gen educ_blk = educ * race

* Multiplying quarter dummies and race
gen q2_blk = q2 * race
gen q3_blk = q3 * race
gen q4_blk = q4 * race

* Run regression
ivregress 2sls lwklywge ///
    (educ educ_blk = q2 q3 q4 q2_blk q3_blk q4_blk) ///
    ageq ageqsq race smsa married ///
    neweng midatl enocent wnocent soatl esocent wsocent mt ///
    i.yob, first
estat firststage
eststo race_iv

* Test if school returns vary by race
test educ_blk

ssc install coefplot
* coefficient plot for educ and educ_blk only
coefplot race_iv, keep(educ educ_blk) xline(0) ///
    xtitle("Estimated return to schooling") ///
    ytitle("") ///
    rename(educ = "Return to Schooling for Non-Black Workers" ///
           educ_blk = "Difference in Return for Black Workers") ///
    title("Returns to Schooling by Race (IV Estimates)")
     graph export FigureII_ex.pdf, replace

	
* Table Results	

esttab race_iv, ///
    b(%9.4f) se(%9.4f) ///
    nodepvars nostar nobaselevels noobs alignment(r) ///
	stats(N, fmt(%9.0g) labels("Observations")) ///
    mtitles("IV with educ × Black") ///
    keep(_cons educ educ_blk race smsa married ageq ageqsq) ///
    coeflabels(_cons     "Constant" ///
               educ      "Years of Education (non-Black)" ///
               educ_blk  "Extra return × Black" ///
               race      "Black" ///
               smsa      "SMSA (1=Center City)" ///
               married   "Married(1=Married)" ///
               ageq      "Age" ///
               ageqsq    "Age-Squared")	///
	 addnotes("IV estimates use quarter of birth and race interactions as instruments. Standard errors are reported in parentheses.")
			   
			   

* LaTex file			   
esttab race_iv ///
    using ///
    "$tables/Table VII_Jean-Baptiste.tex", replace ///
    b(%9.4f) se(%9.4f) ///
    nodepvars nostar nobaselevels noobs alignment(r) ///
	stats(N, fmt(%9.0g) labels("Observations")) ///
    mtitles("2SLS (QOB Instruments)") ///
    keep(_cons educ educ_blk race smsa married ageq ageqsq) ///
    coeflabels(_cons     "Constant" ///
               educ      "Years of Education (non-Black)" ///
               educ_blk  "Extra return × Black" ///
               race      "Black" ///
               smsa      "SMSA (1=Center City)" ///
               married   "Married(1=Married)" ///
               ageq      "Age" ///
               ageqsq    "Age-Squared") ///
	  addnotes("IV estimates use quarter of birth and race interactions as instruments. Standard errors are reported in parentheses.")
			   
