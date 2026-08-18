/* -----------------------------------------------------------------------
   Adapted from STAT6250-01_w18-team-2_project1_data_analysis_by_AK.sas
   (stat6250-w18/team-2_project1)

   Upstream `%include`s the team's data-preparation file (which derives a
   `year` dataset from File_Date and merges it back onto the analytic
   file into `new_eviction_file`), then runs three PROC FREQ studies:
   evictions by year, an N-way table of year by all 18 cause indicators,
   and neighborhood by all 18 cause indicators.

   Here the %include'd PROC HTTP/PROC IMPORT step is replaced with the
   same inline sample used in this PR's t001 bundle (same real column
   layout, confirmed against the shipped Eviction_Notices.xls); the
   derivation of `year`/`new_eviction_file` and the three PROC FREQ
   blocks below are unchanged from the author's script.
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
M172474,1500 Block Of Gough Street,San Francisco,CA,94109,03/01/2017,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,2,Western Addition
M172571,900 Block Of Larkin Street,San Francisco,CA,94109,03/02/2017,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Tenderloin
M172642,2300 Block Of Mission Street,San Francisco,CA,94110,03/02/2017,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,Mission
M162001,1500 Block Of Church Street,San Francisco,CA,94131,02/17/2016,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,8,Noe Valley
M162002,600 Block Of Irving Street,San Francisco,CA,94122,11/23/2016,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,4,Inner Sunset
M152001,300 Block Of Judah Street,San Francisco,CA,94122,01/19/2015,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,4,Inner Sunset
M152002,800 Block Of Geary Street,San Francisco,CA,94109,09/09/2015,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,6,Tenderloin
M142001,700 Block Of Fillmore Street,San Francisco,CA,94117,04/11/2014,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,5,Haight Ashbury
M142002,1900 Block Of Divisadero Street,San Francisco,CA,94115,08/22/2014,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,2,Western Addition
M132001,400 Block Of Ellis Street,San Francisco,CA,94102,05/14/2013,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Tenderloin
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

*Merge years dataset to raw evictions file for Q1 by AK, which
analyzes all the factors grouped by year
;
data new_eviction_file;
    merge Eviction_analytic_file year;
run;


title1
'Research Question: The number of evictions have gradually decreased over the years.What factors contributed to the decrease?'
;

title
'Rationale: Initial look at the data seems to indicate a decrease in evictions over the years.If significant factors contributing to this decline could be identified, it may help in focusing on those factors in other impacted neighbourhoods.'
;

footnote1
'Based on output of grouping by year, it is evident that the evictions did decrease over the years.'
;

footnote2
'Expanding the PROC output to group by year and all the factors does give a summary of how the factors combinations changed over years'
;

footnote3
'Further analysis to break down by the years with significant changes is required'
;

proc freq
	data=new_eviction_file
	order=freq;
	tables year/list;
run;

proc freq
	data=new_eviction_file
	order=freq;
	tables year*Non_Payment*Breach*Nuisance*Illegal_Use*
	Failure_to_Sign_Renewal*Access_Denial*Unapproved_Subtenant*
	Owner_Move_In*Demolition*Capital_Improvement*Substantial_Rehab*
	Ellis_Act_WithDrawal*Condo_Conversion*Roommate_Same_Unit*
	Other_Cause*Late_Payments*Lead_Remediation*Development*
	Good_Samaritan_Ends/norow nocol list;
	output out=data1;
run;
title;
footnote;



title
'Research Question: Why do certain neighbourhoods have significantly higher evictions?'
;

title
'Rationale: This could help in focusing more on those neighbouhoods.'
;

footnote1
'Based on output, we get a summary of factors contributing to eviction by each neighbourhood.'
;

footnote2
'Further analysis to break down by the neighbourhoods with significant changes is required'
;
proc freq
	data=Eviction_analytic_file
	order=freq;
	tables Neighborhoods___Analysis_Boundar*Non_Payment*Breach*
	Nuisance*Illegal_Use*Failure_to_Sign_Renewal*Access_Denial*
	Unapproved_Subtenant*Owner_Move_In*Demolition*Capital_Improvement*
	Substantial_Rehab*Ellis_Act_WithDrawal*Condo_Conversion*
	Roommate_Same_Unit*Other_Cause*Late_Payments*Lead_Remediation*
	Development*Good_Samaritan_Ends/ norow nocol list;
	output out=data;
run;
title;
footnote;
