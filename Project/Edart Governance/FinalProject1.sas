/*Name- SUMANTA KUMAR PAUL    PROJECT 1-SAS

QUESTION 1. Import all the 4 files in SAS data environment (8 Mark) */

/*Importing Agent_Score.csv */
FILENAME REFFILE '/home/u64239381/Agent_Score.csv';
PROC IMPORT DATAFILE=REFFILE
	DBMS=CSV
	OUT= Agent_Score REPLACE;
	GUESSINGROWS = max;
RUN;
*PROC PRINT DATA=Agent_Score; RUN;

/*Importing Online.csv */
FILENAME REFFILE '/home/u64239381/Online.csv';
PROC IMPORT DATAFILE=REFFILE
	DBMS=CSV
	OUT=Online REPLACE;
	GUESSINGROWS = max;
RUN;
*PROC PRINT DATA=Online; RUN;

/*Importing Roll_Agent.csv */
FILENAME REFFILE '/home/u64239381/Roll_Agent.csv';
PROC IMPORT DATAFILE=REFFILE
	DBMS=CSV
	OUT=Roll_Agent REPLACE;
	GUESSINGROWS = max;
RUN;
*PROC PRINT DATA=Roll_Agent; RUN;

/*Importing Third_Party.csv */
FILENAME REFFILE '/home/u64239381/Third_Party.csv';
PROC IMPORT DATAFILE=REFFILE
	DBMS=CSV
	OUT=Third_Party REPLACE;
	GUESSINGROWS = max;
RUN;
*PROC PRINT DATA=Third_Party; RUN;


/*QUESTION 2. Create one dataset from all the 4 dataset? (8 Mark)*/

/* First appending 3 files online,Third_Party and Roll_Agent  except Agent_Score to get an appended dataset*/
DATA temp_append_dataset;

FORMAT acq_chnl $20.; /* ensures format */
SET Online Roll_Agent Third_Party;
RUN;
*PROC PRINT DATA=temp_append_dataset; RUN;


/*Doing a left join on the appended dataset with agent score to get persistency score and no fraud score
To get one combined dataset from the 4 dataset*/

/*Soring file for merge*/
PROC SORT DATA= temp_append_dataset;
BY agentid;
RUN;
/*Soring file for merge*/
PROC SORT DATA = Agent_Score;
BY agentid;
RUN;

DATA one_dataset;
    MERGE temp_append_dataset(in=a) Agent_Score(in=b);
    BY agentid;
    IF a; /* Ensures left join: keep all from combined, match if available in agent_score */
RUN;
*PROC PRINT DATA=one_dataset; RUN;

/* QUESTION 3. Remove all unwanted ID variables? (2 Mark) */
/*Removing unwanted or personal information variables*/
DATA one_dataset (DROP = Hhid Custid);
SET one_dataset;
RUN;
*PROC PRINT DATA=one_dataset; RUN;

/*QUESTION 4. Calculate annual premium for all customers? (4 Mark) */

/*Calculation of Total premium of the policy*/
DATA one_dataset;
    SET one_dataset;
    IF payment_mode = 'Monthly' THEN annual_premium = Premium * 12;
    ELSE IF payment_mode = 'Quaterly' THEN annual_premium = Premium * 4;
    ELSE IF payment_mode = 'Semi Annual' THEN annual_premium = Premium * 2;
    ELSE IF payment_mode = 'Annual' THEN annual_premium = Premium * 1;
RUN;
/*Checking data*/
*PROC PRINT DATA = one_dataset;
RUN;

/*QUESTION 5. Calculate age and tenure as of 31 July 2020 for all customers? (4 Marks) */

DATA one_dataset;
    SET one_dataset;
    FORMAT reference_date date9.;
    reference_date = '31JUL2020'd;
    age = INTCK('year', dob, reference_date);
    tenure = INTCK('month', policy_date, reference_date);
RUN;
*PROC PRINT DATA = one_dataset;
RUN;

/*QUESTION 6. Create a product name by using both level of product information. And product name should be representable
i.e. no code should be present in final product name? (4 Marks) */

DATA one_dataset;
    SET one_dataset;
    product_name = SCAN(product_lvl2, 2, ' ');
    final_product_name = CATX(' ', product_lvl1, product_name);
RUN;
*PROC PRINT DATA = one_dataset;
RUN;

/*Question 7. After doing clean up in your data, you have to calculate the distribution of customers across product and policy
status and interpret the result (4+1 Marks) */

PROC FREQ DATA=one_dataset;
    TABLES final_product_name * policy_status / NOROW NOCOL NOPERCENT;
RUN;
/*   */

/* QUESTION 8. Calculate Average annual premium for different payment mode and interpret the result? (4+1 Marks)*/

PROC MEANS DATA =one_dataset MEAN;
    CLASS payment_mode;
    VAR annual_premium;
RUN;

/* QUESTION 9. Calculate Average persistency score, no fraud score and tenure of customers across product and policy status,
and interpret the result? (4+1 Marks) */

PROC MEANS DATA=one_dataset MEAN MAXDEC=2;
    CLASS final_product_name policy_status;
    VAR Persistency_Score NoFraud_Score Tenure;
RUN;

/* QUESTION 10. Calculate Average age of customer across acquisition channel and policy status, and interpret the result? (4+1
Marks)*/

PROC MEANS DATA=one_dataset MEAN MAXDEC=2;
    CLASS acq_chnl policy_status;
    VAR age;
RUN;
































