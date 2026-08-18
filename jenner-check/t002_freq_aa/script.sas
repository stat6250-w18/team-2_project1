/* -----------------------------------------------------------------------
   Adapted from STAT6250-01_w18-team-2_project1_data_analysis_by_AA.sas
   (stat6250-w18/team-2_project1)

   Upstream `%include`s the team's data-preparation file to build
   Eviction_analytic_file from a live PROC HTTP download, then runs
   three PROC FREQ studies against it (development by Supervisor_District,
   illegal_use by neighborhood, Failure_to_Sign_Renewal by neighborhood).

   Here the %include'd PROC HTTP/PROC IMPORT step is replaced with the
   same inline sample used in this PR's t001 bundle (same real column
   layout, confirmed against the shipped Eviction_Notices.xls); the three
   PROC FREQ blocks below and their WHERE/TABLES options are unchanged
   from the author's script.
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
M172623,100 Block Of Charles Street,San Francisco,CA,94131,03/02/2017,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,8,Glen Park
M172560,1200 Block Of 40th Avenue,San Francisco,CA,94122,02/28/2017,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,4,Sunset/Parkside
M132001,400 Block Of Ellis Street,San Francisco,CA,94102,05/14/2013,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Mission
M132002,600 Block Of Ellis Street,San Francisco,CA,94109,06/02/2013,0,0,0,0,1,0,0,1,0,0,0,0,0,0,0,0,0,0,0,2,North Beach
M142001,700 Block Of Fillmore Street,San Francisco,CA,94117,04/11/2014,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,5,Haight Ashbury
M142002,1900 Block Of Divisadero Street,San Francisco,CA,94115,08/22/2014,0,0,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,2,Mission
M152001,300 Block Of Judah Street,San Francisco,CA,94122,01/19/2015,0,0,0,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,0,4,Bayview Hunters Point
M152002,800 Block Of Geary Street,San Francisco,CA,94109,09/09/2015,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,6,Tenderloin
M162001,1500 Block Of Church Street,San Francisco,CA,94131,02/17/2016,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,8,Noe Valley
M162002,600 Block Of Irving Street,San Francisco,CA,94122,11/23/2016,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,4,Inner Sunset
M162003,900 Block Of Hyde Street,San Francisco,CA,94109,12/01/2016,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,6,Tenderloin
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


title1
 'Research Question: Which supervisor district was evicted the most due to development?'
;

title2
 'Rationale: This will help each district identify if people are being evicted due to development and if so, a project plan to improve it.'
;

footnote1
 'Based on the above output, we can find the district number with the most evictions listed from greatest to least due to development.'
;

footnote2
  'It seems like Supervising District 6 had the most evictions due to development.'
;

footnote3
 'However, this does not specifiy which neighborhoods in the district so a follow-up analysis would be useful.'
 ;
proc freq
        data=Eviction_analytic_file (where=(development=(1)))
        order=freq
    ;
    tables
        Supervisor_District*development
        / norow nocol
    ;
run;
title;
footnote;



title1
 'Research Question: Which neighborhoods were evicted due to illegal use the most?'
;

title2
 'Rationale: This could help us better understand use of illegal substances so the city can apply resources to help the problem.'
;

footnote1
 'Based on the above output, we can find which neighborhood was evicted listed from greatest to least due to illegal use.'
;

footnote2
 'The neighborhood with the most evictions due to illegal use is Mission.'
;

footnote3
  'The second neighborhood with the most evictions due to illegal use is Tenderloin.'
 ;
proc freq
        data=Eviction_analytic_file (where=(illegal_use=(1)))
        order=freq
    ;
    tables
        Neighborhoods___Analysis_Boundar*illegal_use
        / norow nocol
    ;
run;
title;
footnote;



title1
 'Research Question: Which neighborhoods were evicted the most due to failure of signing the renewal?'
;

title2
 'Rationale: This could help us better understand the relationship between the variable ''Neighborhoods___Analysis_Boundar'' and ''Failure_to_Sign_Renewal'''
;

footnote1
 'Based on the above output, we can find which neighborhoods was evicted listed from greatest to least due to failure of signing the renewal.'
;

footnote2
 'North Beach had the most evictions due to failure to sign the renewal.'
;

footnote3
  'The second neighborhood with the most evictions due to failure to sign the renewal is Bayview Hunters Point.'
 ;
proc freq
        data=Eviction_analytic_file (where=(Failure_to_Sign_Renewal=(1)))
        order=freq
    ;
    tables
        Neighborhoods___Analysis_Boundar*Failure_to_Sign_Renewal
        / norow nocol
    ;
run;
title;
footnote;
