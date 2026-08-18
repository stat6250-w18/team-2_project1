/* -----------------------------------------------------------------------
   Adapted from STAT6250-01_w18-team-2_project1_data_analysis_by_LC.sas
   (stat6250-w18/team-2_project1)

   Upstream `%include`s the team's data-preparation file (which renames
   Neighborhoods___Analysis_Boundar to Neighborhood in `countnonpymt`,
   and derives a `year` dataset from File_Date), then runs a mix of
   PROC FREQ + PROC PRINT, PROC MEANS, and PROC FREQ + PROC SGPLOT.

   Here the %include'd PROC HTTP/PROC IMPORT step is replaced with the
   same inline sample used in this PR's t001 bundle (same real column
   layout, confirmed against the shipped Eviction_Notices.xls); the
   derivation of `countnonpymt`/`year` and the three procedure blocks
   below are unchanged from the author's script.
   ------------------------------------------------------------------- */

data eviction_raw;
    infile datalines dsd truncover;
    length Eviction_ID $8 Address $40 City $20 State $2
           Neighborhoods___Analysis_Boundar $30;
    input
        Eviction_ID $
        Address $
        City $
        State $
        Eviction_Notice_Source_Zipcode
        File_Date :mmddyy10.
        Non_Payment
        Breach
        Nuisance
        Illegal_Use
        Failure_to_Sign_Renewal
        Access_Denial
        Unapproved_Subtenant
        Owner_Move_In
        Demolition
        Capital_Improvement
        Substantial_Rehab
        Ellis_Act_WithDrawal
        Condo_Conversion
        Roommate_Same_Unit
        Other_Cause
        Late_Payments
        Lead_Remediation
        Development
        Good_Samaritan_Ends
        Supervisor_District
        Neighborhoods___Analysis_Boundar $
    ;
    format File_Date mmddyy10.;
    datalines;
M172475,3400 Block Of Cabrillo Street,San Francisco,CA,94121,03/01/2017,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,Outer Richmond
M172687,200 Block Of Lincoln Way,San Francisco,CA,94122,03/03/2017,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,5,Inner Sunset
M172665,100 Block Of San Jose Avenue,San Francisco,CA,94110,03/03/2017,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,Mission
M172474,1500 Block Of Gough Street,San Francisco,CA,94109,03/01/2017,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,2,Mission
M172571,900 Block Of Larkin Street,San Francisco,CA,94109,03/02/2017,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Mission
M172642,2300 Block Of Mission Street,San Francisco,CA,94110,03/02/2017,1,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,Mission
M162001,1500 Block Of Church Street,San Francisco,CA,94131,02/17/2016,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,8,Noe Valley
M162002,600 Block Of Irving Street,San Francisco,CA,94122,11/23/2016,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,4,Inner Sunset
M152001,300 Block Of Judah Street,San Francisco,CA,94122,01/19/2015,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,4,Inner Sunset
M152002,800 Block Of Geary Street,San Francisco,CA,94109,09/09/2015,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,6,Tenderloin
M142001,700 Block Of Fillmore Street,San Francisco,CA,94117,04/11/2014,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,5,Haight Ashbury
M142002,1900 Block Of Divisadero Street,San Francisco,CA,94115,08/22/2014,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,2,Western Addition
M132001,400 Block Of Ellis Street,San Francisco,CA,94102,05/14/2013,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Tenderloin
M132002,600 Block Of Ellis Street,San Francisco,CA,94109,06/02/2013,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,2,Nob Hill
;
run;

data eviction_analytic_file;
    retain
        Eviction_ID
        Eviction_Notice_Source_Zipcode
        File_Date
        Non_Payment
        Breach
        Nuisance
        Illegal_Use
        Failure_to_Sign_Renewal
        Access_Denial
        Unapproved_Subtenant
        Owner_Move_In
        Demolition
        Capital_Improvement
        Substantial_Rehab
        Ellis_Act_WithDrawal
        Condo_Conversion
        Roommate_Same_Unit
        Other_Cause
        Late_Payments
        Lead_Remediation
        Development
        Good_Samaritan_Ends
        Supervisor_District
        Neighborhoods___Analysis_Boundar
    ;
    keep
        Eviction_ID
        Eviction_Notice_Source_Zipcode
        File_Date
        Non_Payment
        Breach
        Nuisance
        Illegal_Use
        Failure_to_Sign_Renewal
        Access_Denial
        Unapproved_Subtenant
        Owner_Move_In
        Demolition
        Capital_Improvement
        Substantial_Rehab
        Ellis_Act_WithDrawal
        Condo_Conversion
        Roommate_Same_Unit
        Other_Cause
        Late_Payments
        Lead_Remediation
        Development
        Good_Samaritan_Ends
        Supervisor_District
        Neighborhoods___Analysis_Boundar
    ;
    set eviction_raw;
run;

*Added years dataset for a PROC FREQ study for Q3 by LC.
;
data year;
    retain year;
    keep year;
    set Eviction_analytic_file;
    year=year(File_Date);
run;

*Renamed labels and variables in dataset for a PROC FREQ study for Q1 by LC.
;
data countnonpymt;
    set Eviction_analytic_file (rename=(Neighborhoods___Analysis_Boundar=Neighborhood));
    label Neighborhood="Location";
run;


title1
 'Research Question: Which neighborhood has the most late payments?'
;

title2
 'Rationale: This would help determine which neighborhoods are more likely to benefit from financial assistance.'
;

footnote1
"Based on the findings above, we can find the neighborhoods with non-payment evictions sorted by most to least evictions by non-payment."
;

footnote2
"The Mission district has the most evictions due to non-payments; 10.1641% of all evictions for non-payments were in the Mission district"
;

footnote3
"Rising rent prices may be driving the high evictions."
;

proc freq
	data=countnonpymt (where=(Non_Payment=(1)))  noprint
	order=freq;
	tables Neighborhood*Non_Payment/ norow nocol
	out=nonpym
;
run;
proc print data=nonpym(firstobs = 1 obs = 4);
run;

title;
footnote;

title1
 'Research Question: What the most likely reason for evictions?'
;

title2
 'Rationale: This could help policy makers and orginzations target policies that could alliviate evictions.'
;

footnote1
"Based on the findings above, we see the number of evictions for each type of evictions."
;

footnote2
"Owner Move In is the most likely cause for an eviction."
;

proc means
	data=Eviction_analytic_file(drop = File_Date)
	mean
;
run;


title;
footnote;

title1
 'Research Question: What is the trend for the number of evictions between 1997-2017?'
;

title2
 'Rationale: This identifies wether evictions have increased, decreased or have had no change'
;
title3
 'since 1997 and helps policy makers, orginizations and developers understand what current evictions'
;
title4
 'are relative to what they used to be. This helps policy makers identify key policies that affect housing and evictions.'
;

footnote1
"Based on the findings above, we can see how many evictions there were per year."
;

footnote2
"Evictions decreased a lot in 2017, however, it should be noted that evictions were increasing prior to that."
;

proc freq
	data=year noprint;
	tables year / nocum nopercent
	out = year_temp
	;
run;
proc sgplot data=year_temp;
   series x=year y=count;
   scatter x=year y=count;
run;


title;
footnote;
