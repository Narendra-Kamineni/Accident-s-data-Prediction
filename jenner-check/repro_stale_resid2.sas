/* Simulated county rows with the project's variable names (n=80). */
data uspoll_cent;
  call streaminit(2020);
  do i = 1 to 80;
    votes_12 = 0.30 + 0.40*rand('uniform');
    whiteness = 0.50 + 0.45*rand('uniform');
    population = round(2000 + 400000*rand('uniform')**3);
    votes_16 = 0.05 + 0.85*votes_12 - 0.10*whiteness
               + rand('normal')*0.03*(1 + 6*(population < 20000));
    output;
  end;
run;

%let full_model = votes_12 whiteness;

proc glm data=uspoll_cent;
  model votes_16 = &full_model. / solution;
  output out=resid residual=resid rstudent=rstud p=pred;
run;

data resid2;
  set resid;
  resid2 = resid**2;
run;

proc glm data=uspoll_cent;
  model votes_16 = &full_model. / solution;
  output out=resid residual=resid rstudent=rstud p=pred;
  weight population;
run;

/* With the data step repeated after the weighted fit. */
data resid2_new;
  set resid;
  resid2 = resid**2;
run;

/* resid2 (as written) is what the second SGPLOT draws; resid2_new is the weighted fit. */
proc sql;
  title 'Second SGPLOT, as written versus rebuilt from the weighted fit';
  select count(*) as n,
         sum(abs(a.pred - b.pred) > 1e-9) as rows_with_other_pred,
         sum(abs(a.resid2 - b.resid2) > 1e-9) as rows_with_other_resid2,
         max(abs(a.resid2 - b.resid2)) as max_abs_diff_resid2 format=8.5,
         mean(a.resid2) as mean_resid2_as_written format=8.5,
         mean(b.resid2) as mean_resid2_weighted format=8.5
  from resid2 as a inner join resid2_new as b on a.i = b.i;
quit;
