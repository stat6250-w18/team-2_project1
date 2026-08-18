/* -----------------------------------------------------------------------
   Adapted from STAT6250-01_w18-team-2_project1_data_preparation.sas
   (stat6250-w18/team-2_project1)

   Upstream pulls the raw "Eviction Notices" dataset (SF Dept. of
   Building Inspection open data, data.sfgov.org / catalog.data.gov)
   over the wire with PROC HTTP + PROC IMPORT (dbms=xls) and then
   builds the analytic file used by all three analysis scripts:
     - dedup check on the Eviction_ID/Address composite key
     - RETAIN/KEEP down to the 22 cause-of-eviction indicator columns
     - a derived `year` dataset from File_Date
     - a merge back onto the analytic file
     - a rename of the long "Neighborhoods___Analysis_Boundar" column

   Here that inbound PROC HTTP/PROC IMPORT step is replaced with a small
   inline sample carrying the exact real column layout (confirmed against
   the shipped Eviction_Notices.xls) so the DATA-step logic below runs
   unmodified against representative rows instead of a live 15MB download.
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
M132001,400 Block Of Ellis Street,San Francisco,CA,94102,05/14/2013,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,6,Tenderloin
M132002,600 Block Of Ellis Street,San Francisco,CA,94109,06/02/2013,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,2,Nob Hill
M142001,700 Block Of Fillmore Street,San Francisco,CA,94117,04/11/2014,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,5,Haight Ashbury
M142002,1900 Block Of Divisadero Street,San Francisco,CA,94115,08/22/2014,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,2,Western Addition
M152001,300 Block Of Judah Street,San Francisco,CA,94122,01/19/2015,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,4,Inner Sunset
M152002,800 Block Of Geary Street,San Francisco,CA,94109,09/09/2015,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,6,Tenderloin
M162001,1500 Block Of Church Street,San Francisco,CA,94131,02/17/2016,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,8,Noe Valley
M162002,600 Block Of Irving Street,San Francisco,CA,94122,11/23/2016,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,4,Inner Sunset
;
run;

* check raw Eviction Notices dataset for duplicates with respect to its
composite key;
proc sort
    nodupkey
    data=eviction_raw
    dupout=eviction_raw_dups
    out = _null_;
    by Eviction_ID Address;
   ;


* build analytic dataset from Eviction Notices dataset with the least
number of columns and minimal cleaning/transformation needed to address
research questions in corresponding data-analysis files;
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


*Renamed labels and variables in dataset for a PROC FREQ study for Q1 by LC.
;
data countnonpymt;
    set Eviction_analytic_file (rename=(Neighborhoods___Analysis_Boundar=Neighborhood));
    label Neighborhood="Location";
run;

proc print data=eviction_analytic_file;
run;

proc contents data=eviction_analytic_file;
run;
