/*proc contents data=sashelp.class varnum;*/
/*run;*/

/*測試*/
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
