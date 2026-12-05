/*proc contents data=sashelp.class varnum;*/
/*run;*/

/* 分別連結老師提供的兩個資料夾 */
libname health02 "C:\Users\SASUser\Downloads\Health-02" access=readonly;
libname health07 "C:\Users\SASUser\Downloads\Health-07" access=readonly;

/* 查看 Health-02 這張表的欄位結構 */
proc contents data=health02.h_nhi_ipdte103 varnum;
run;

/* 彙總日期前四碼與字元長度，並計算各組的紀錄筆數 */
proc sql;
    select substrn(strip(IN_DATE), 1, 4) as date_prefix label='日期前四碼',
           lengthn(strip(IN_DATE)) as date_length label='日期字元數',
           count(*) as n_records label='紀錄筆數'
    from health02.h_nhi_ipdte103
    group by calculated date_prefix, calculated date_length
    order by calculated date_prefix, calculated date_length;
quit;

data work.in_date_parts;
    set health02.h_nhi_ipdte103(keep=IN_DATE);
    if lengthn(strip(IN_DATE)) = 8;
    part_56 = substr(strip(IN_DATE), 5, 2);
    part_78 = substr(strip(IN_DATE), 7, 2);
    keep part_56 part_78;
run;

proc freq data=work.in_date_parts;
    tables part_56 part_78;
run;

proc freq data=health02.h_nhi_ipdte103 order=internal;
    tables FEE_YM / missing;
run;

/*確認同一次住院有沒有跨月申報*/
/* 依手冊的同次住院鍵值分組，計算各組涵蓋的費用月份數 */
proc sql;
    create table work.stay_month_check as
    select count(distinct FEE_YM) as n_fee_months
    from health02.h_nhi_ipdte103
    where not missing(ID)
      and not missing(HOSP_ID)
      and not missing(IN_DATE)
      and not missing(FEE_YM)
    group by ID, HOSP_ID, IN_DATE;
quit;

/* 只輸出各類住院組數，不顯示病人識別碼 */
proc freq data=work.stay_month_check;
    tables n_fee_months;
run;

/* 掃描五個診斷欄位，每筆申報紀錄各產生一組標記 */
data work.dx_screen;
    set health02.h_nhi_ipdte103(keep=ICD9CM_1-ICD9CM_5);
    array dx[5] ICD9CM_1-ICD9CM_5;

    cancer157 = 0;
    dm250 = 0;
    dm249 = 0;

    do i = 1 to dim(dx);
        select (substrn(strip(dx[i]), 1, 3));
            when ('157') cancer157 = 1;
            when ('250') dm250 = 1;
            when ('249') dm249 = 1;
            otherwise;
        end;
    end;

    keep cancer157 dm250 dm249;
run;

/*初步盤點兩種診斷紀錄*/
/* 加總各診斷類別的申報紀錄筆數 */
proc sql;
    select count(*) as n_records label='總紀錄筆數',
           sum(cancer157) as n_cancer157 label='胰臟癌 157',
           sum(dm250) as n_dm250 label='糖尿病 250',
           sum(dm249) as n_dm249 label='次發性糖尿病 249'
    from work.dx_screen;
quit;

/*合併同次住院，產生 2×2 表*/
/* 為每筆申報標記診斷，並保留同次住院的分組欄位 */
data work.dx_claim_flags;
    set health02.h_nhi_ipdte103(
        keep=ID HOSP_ID IN_DATE ICD9CM_1-ICD9CM_5
    );
    if missing(ID) or missing(HOSP_ID) or missing(IN_DATE) then delete;

    array dx[5] ICD9CM_1-ICD9CM_5;
    cancer157 = 0;
    dm250 = 0;

    do i = 1 to dim(dx);
        select (substrn(strip(dx[i]), 1, 3));
            when ('157') cancer157 = 1;
            when ('250') dm250 = 1;
            otherwise;
        end;
    end;

    keep ID HOSP_ID IN_DATE cancer157 dm250;
run;

/* 每個住院組只保留一列，max 取各組內的診斷標記 */
proc sql;
    create table work.stay_dx as
    select max(cancer157) as cancer157,
           max(dm250) as dm250
    from work.dx_claim_flags
    group by ID, HOSP_ID, IN_DATE;
quit;

/* 列出住院組數及各胰臟癌組別的糖尿病紀錄比例 */
proc freq data=work.stay_dx;
    tables cancer157 * dm250 / nocol nopercent;
run;


/*確認 34 個胰臟癌住院組對應幾位病人*/
proc sql;
    /* 每個住院組留一列，保留病人 ID */
    create table work.stay_by_id as
    select ID, HOSP_ID, IN_DATE,
           max(cancer157) as cancer157
    from work.dx_claim_flags
    group by ID, HOSP_ID, IN_DATE;

    /* 每位病人留一列，計算住院組數及胰臟癌住院組數 */
    create table work.stay_counts_by_id as
    select ID,
           count(*) as n_stays,
           sum(cancer157) as n_cancer_stays
    from work.stay_by_id
    group by ID;
/*test*/
    /* 只輸出彙總數字 */
    select sum(n_stays) as total_stays label='總住院組數',
           count(*) as total_people label='總病人數',
           sum(n_stays > 1) as repeat_people label='住院超過一次的人數',
           sum(n_cancer_stays) as cancer_stays label='胰臟癌住院組數',
           sum(n_cancer_stays > 0) as cancer_people label='有胰臟癌紀錄的人數',
           sum(n_cancer_stays > 1) as repeat_cancer_people
               label='有兩次以上胰臟癌住院紀錄的人數'
    from work.stay_counts_by_id;
quit;

/*2014 年有住院紀錄的人中，有胰臟癌診斷紀錄者，糖尿病診斷紀錄的比例是多少？和未記錄胰臟癌者相比如何？*/
/* 每位病人只保留一列，彙總當年住院申報的診斷標記 */
proc sql;
    create table work.patient_dx as
    select max(cancer157) as cancer157,
           max(dm250) as dm250
    from work.dx_claim_flags
    group by ID;
quit;

/* 顯示各組人數及糖尿病診斷紀錄的列百分比 */
proc freq data=work.patient_dx;
    tables cancer157 * dm250 / nocol nopercent;
run;
