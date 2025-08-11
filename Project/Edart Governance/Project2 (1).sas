/*Name- SUMANTA KUMAR PAUL    GRADED-PROJECT 6-SAS*/

/*QUESTION 1.Import dataset in the SAS environment and check top 10 record of import dataset (2 Mark) */

/*Importing Life+Insurance+Dataset.csv */
FILENAME REFFILE '/home/u64239381/Life+Insurance+Dataset.csv';

PROC IMPORT DATAFILE=REFFILE
	DBMS=CSV
	OUT=li_data REPLACE;
	GUESSINGROWS = max;
RUN;
/*top 10 record of import dataset*/
PROC PRINT DATA= li_Data (OBS=10);
RUN;

/*QUESTION 2. Check data type and dimension of the import dataset (2 Mark)*/

PROC CONTENTS DATA=li_data VARNUM;
RUN;

/*QUESTION 3. Checks if any variables have missing values, if yes then do treatment? (3 Mark)*/

PROC MEANS DATA=li_data N NMISS;
RUN;
/*There are no missing data so need to do any kind of treatment*/


/*QUESTION 4.Check summary and percentile distribution of all numerical variables for churners and non-churners? (5 Marks)*/

PROC MEANS DATA=li_data N NMISS MIN P1 P5 P10 P25 P50 P75 P90 P95 P99 MAX;
	CLASS churn;
	VAR age overall_cust_satisfation_score cust_income agent_tenure complaint
	    miss_due_date_cnt ytd_contact_cnt due_date_day_cnt existing_policy_count;
RUN;

/*QUESTION 5.Check for outlier, if yes then do treatment? (3 Mark)*/

PROC UNIVARIATE DATA=li_data ;

	VAR age overall_cust_satisfation_score cust_income agent_tenure complaint
	    miss_due_date_cnt ytd_contact_cnt due_date_day_cnt existing_policy_count;
RUN;

    /*we have some outlier and below is the flooring and cappping for those variables*/

DATA li_data;
	SET li_data;
	
	IF cust_income > 36000 THEN cust_income = 36000;
	IF due_date_day_cnt > 35 THEN due_date_day_cnt = 35;
RUN;

     /*checking distribution after flooring and capping*/
PROC UNIVARIATE DATA=li_data ;

	VAR age overall_cust_satisfation_score cust_income agent_tenure complaint
	    miss_due_date_cnt ytd_contact_cnt due_date_day_cnt existing_policy_count;
RUN;


/*QUESTION 6. Check the proportion of all categorical variables and extract percentage contribution of each class in respective
variables? (5 Marks)*/

PROC FREQ DATA=li_data;
	TABLES payment_period product educationfield overall_cust_satisfation_score cc_satisfation_score
	       churn gender cust_designation cust_maritalstatus complaint / NOCUM ;
RUN;

/*QUESTION 7. Customer service management want you to create a macro where they will just put mobile number and they will
get all the important information like Age, Education, Gender, Income and CustID (6 Marks)*/

/*Created Marcro*/
%MACRO get_cust_info(mobile_number);

    DATA cust_info;
        SET li_data;
        WHERE mobile_num = &mobile_number;
        KEEP custid age educationfield gender cust_income;
    RUN;

    PROC PRINT DATA=cust_info;
    RUN;

%MEND get_cust_info;

/*run macro for output*/
%get_cust_info(9879153854);

/*QUESTION 8.Check correlation of all numerical variables before building model, because we cannot add correlated variables in
model? (4 Marks)*/
PROC CORR DATA=li_data NOPROB ;

	VAR age overall_cust_satisfation_score cust_income agent_tenure complaint
	    miss_due_date_cnt ytd_contact_cnt due_date_day_cnt existing_policy_count;
RUN;

/*QUESTION 9.Create train and test (70:30) dataset from the existing data set. Put seed 1234? (4 Marks)*/

/* Checking target variable distributoin */
PROC FREQ DATA=li_data;
    TABLE churn / NOCUM;
RUN;

/* Sampling/Creating 30% records for TEST dataset */
PROC SURVEYSELECT DATA=li_data METHOD=SRS 
    SAMPRATE=0.3 SEED=1234 OUT=test;
RUN;

PROC CONTENTS DATA=test VARNUM;
RUN;

/* Checking churn distribution in test */
PROC FREQ DATA=test;
    TABLE churn / NOCUM;
RUN;

/* Creating TRAIN dataset */
PROC SQL;
    CREATE TABLE train AS
    SELECT *
    FROM li_data
    WHERE custid NOT IN (SELECT custid FROM test);
QUIT;

/* Checking churn distribution in train */
PROC FREQ DATA=train;
    TABLE churn / NOCUM;
RUN;


/*QUESTION 10. Develop linear regression model first on the target variable to extract VIF information to check multicollinearity?
(6 Marks)*/

/* Lnear regression model to check multicollinearity using VIF */
PROC REG DATA=train;
    MODEL churn = age cust_tenure overall_cust_satisfation_score
                  cc_satisfation_score cust_income agent_tenure ytd_contact_cnt
                  due_date_day_cnt existing_policy_count miss_due_date_cnt
                  / VIF;
RUN;

/*All VIFs are < 5, so no serious multicollinearity is detected.
We can include all variables, but it is better to remove statistically 
insignificant predictors like YTD_contact_cnt and  Due_date_day_cnt to make a cleaner model.*/

/*QUESTION 11. Create clean logistic model on the target variables? (4 Marks)*/

%LET var = Age Cust_Tenure Overall_cust_satisfation_score CC_Satisfation_score
           Cust_Income Agent_Tenure Existing_policy_count ;

PROC LOGISTIC DATA=train DESCENDING OUTMODEL=log_model;
         MODEL Churn = &var / LACKFIT;
         OUTPUT OUT=train_output 
         XBETA=coeff 
         STDXBETA=stdcoeff 
         PREDICTED=prob;
RUN;


/*QUESTION 12. Create a macro and take a KS approach to take a cut off on the calculated scores? (4 Marks)*/
%MACRO get_ks_stat(DATA=, TARGET=, SCORE=);

PROC NPAR1WAY DATA=&DATA EDF;
    CLASS &TARGET;
    VAR &SCORE;
    OUTPUT OUT=ks_output KS;
RUN;

PROC PRINT DATA=ks_output;
    TITLE "KS Statistic for &SCORE by &TARGET";
RUN;

%MEND get_ks_stat;
/*running the macro to get output */
%get_ks_stat(DATA=train_output, TARGET=churn, SCORE=prob);

/*0.100431 is cutoff determined using the Kolmogorov-Smirnov (KS) test.
It is the score where the model best separates churners and non-churners. */

/*QUESTION 13. Predict test dataset using created model? (2 Marks)*/

DATA test_pred;
    SET test;

    /* Calculate linear combination of coefficients */
    prob = 17.1476 - 0.3075 * Age - 0.3949 * Cust_Tenure - 0.8243 * Overall_cust_satisfation_score 
           + 0.2999 * CC_Satisfation_score - 0.00014 * Cust_Income  + 0.0965 * Agent_Tenure 
            - 0.0201 * Existing_policy_count;

    /* Convert logit to probability */
    score = EXP(prob) / (1 + EXP(prob));
    
RUN;



