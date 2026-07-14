/* 1. Crearea setului de date Inditex din date incorporate (datalines) */
/* Datele provin din "Inditex Romania SRL.csv" din acest repo. Citirea    */
/* originala se facea cu infile dintr-un fisier CSV extern; aici datele    */
/* sunt incluse direct pentru ca exemplul sa ruleze fara fisiere externe.  */
data inditex_romania;
	input An
	      Cifra_afaceri
	      Profit_Net
	      Datorii
	      Active_Imobilizate
	      Active_Circulante
	      Capitaluri_Proprii
	      Angajati;
	datalines;
2023 2553556432 377808274 204314503 463421542 386310305 415967761 1911
2022 2222353615 299704876 175324554 374579563 489227843 492510972 1805
2021 1077658801 145638299 156636010 359516307 335736084 338444395 1724
2020 643517431 43063811 124391361 149898332 276120740 211994201 622
2019 944591426 139530390 128615176 146494190 235517510 168930390 953
2018 880487058 140061538 78330090 108142290 198902202 169461538 957
2017 795973779 129727140 61436883 118858698 162585632 159127140 964
2016 686886490 118231497 54510187 119534452 146651235 147631497 908
2015 504765479 73290295 55896709 114656316 89084070 102690295 789
2014 411928818 62051105 37647356 111453928 107286274 145566715 717
2013 377332925 54271059 44069898 126284790 123308768 179078043 695
2012 332471209 51366882 40988304 133104855 93453248 161942067 630
2011 262871579 44040102 44170427 111015197 74301716 120575186 491
2010 243223419 48523254 31593854 91466705 53205913 112852189 463
2009 194105659 38609215 60592827 68523946 47713782 64328935 397
2008 120281202 24568882 21222859 27500319 41873200 48443765 266
2007 2906350 625117 7801918 3074601 4202200 525117 52
;
run;

proc print data=inditex_romania;
	title "Inditex Romania SRL";
run;


/* 2. Definirea unui format personalizat pentru cifra de afaceri */
proc format;
	value valoare
		low - <1000000000 = 'Mică'
		1000000000 - <2000000000 = 'Medie'
		2000000000 - high = 'Mare';
run;

/* Aplicarea formatului în raport */
proc print data=inditex_romania;
	format Cifra_afaceri valoare.;
	var An Cifra_afaceri;
	title "Clasificarea cifrei de afaceri";
run;

* 3;
/* Sortare dupa an crescator */
proc sort data=inditex_romania out=inditex_sortat;
	by An;
run;

/* Procesare iterativa și conditionala */
data analiza_profit;
	set inditex_sortat;
	retain Contor_profit_mare 0;

	if Profit_Net > 100000000 then do;
		Profit_mare = 1;
		Contor_profit_mare + 1;
	end;
	else Profit_mare = 0;
run;

/* Afisare rezultat */
proc print data=analiza_profit;
	var An Profit_Net profit_mare contor_profit_mare;
	title "Ani cu profit net mai mare de 100 mil RON";
run;

*4;
/* Calculul indicatorilor pentru subseturi pozitive */
data analiza_subseturi;
	set inditex_romania;
	if Cifra_afaceri > 0 then Marja_Profit = Profit_Net / Cifra_afaceri;
run;

/* Subset 1: Eficiență financiară (marjă ≥ 10%) */
data eficienta_financiara;
	set analiza_subseturi;
	if Marja_Profit >= 0.10;
run;

/* Subset 2: Extindere operațională (angajați > 1200) */
data extindere;
	set analiza_subseturi;
	if Angajati > 1200;
run;

/* Subset 3: Ani cu lichiditate bună (Active circulante > 1.5 × datorii) */
data lichiditate_buna;
	set inditex_romania;
	if Active_Circulante > 2 * Datorii;
run;

/* Afișare subseturi */
proc print data=eficienta_financiara;
	title "Ani cu marjă de profit ≥ 10% (eficiență financiară)";
	var An Cifra_afaceri Profit_Net Marja_Profit;
run;

proc print data=extindere;
	title "Ani cu peste 1.200 angajați (extindere operațională)";
	var An Angajati;
run;


proc print data=lichiditate_buna;
	title "Ani cu lichiditate bună (active circulante > 1.5 × datorii)";
	var An Active_Circulante Datorii;
run;


/* 5. Aplicarea funcțiilor SAS pe observații individuale */
data analiza_functii;
	set inditex_romania;

	/* 1. Media dintre cifra de afaceri și profit net */
	Media_CA_Profit = mean(Cifra_afaceri, Profit_Net);

	/* 2. Diferența absolută dintre active circulante și datorii */
	Dif_Abs_AC_Datorii = abs(Active_Circulante - Datorii);

	/* 3. Raport angajați la profit net (rotunjit la 4 zecimale) */
	if Profit_Net > 0 then Raport_Ang_Profit = round(Angajati / Profit_Net, 0.0001);
	else Raport_Ang_Profit = .;

	/* 4. Maximul dintre capitaluri proprii și datorii */
	Max_CP_Datorii = max(Capitaluri_Proprii, Datorii);

	/* 5. Suma dintre active circulante și active imobilizate (total active) */
	Total_Active = sum(Active_Circulante, Active_Imobilizate);
run;

/* Afișare rezultate */
proc print data=analiza_functii;
	var An Cifra_afaceri Profit_Net Angajati Media_CA_Profit Dif_Abs_AC_Datorii Raport_Ang_Profit Max_CP_Datorii Total_Active;
	title "Utilizarea funcțiilor SAS pentru analiza valorilor financiare";
run;

/* 6. Combinarea subseturilor prin procedura SQL (INNER JOIN) */
proc sql;
	create table combinat_final as
	select a.An,
	       a.Cifra_afaceri,
	       a.Profit_Net,
	       a.Marja_Profit,
	       b.Angajati,
	       c.Active_Circulante,
	       c.Datorii
	from eficienta_financiara a
	inner join extindere b on a.An = b.An
	inner join lichiditate_buna c on a.An = c.An
	order by a.An;
quit;

/* Afișarea rezultatului combinat */
proc print data=combinat_final;
	var An Cifra_afaceri Profit_Net Marja_Profit Angajati Active_Circulante Datorii;
	title "Ani cu eficiență financiară, extindere operațională și lichiditate bună";
run;


/* 7. Salvăm doar cifra de afaceri într-un vector (masiv) */
data masiv_CA;
	set inditex_romania end=final;
	retain i 0;
	array v[17]; /* (2007–2023) */
	i + 1;
	v[i] = Cifra_afaceri;

	if final then do;
		/* Calculăm media cifrei de afaceri */
		suma = 0;
		do j = 1 to i;
			suma + v[j];
		end;
		media_CA = suma / i;

		/* Numărăm câți ani au cifra de afaceri peste medie */
		ani_peste_medie = 0;
		do j = 1 to i;
			if v[j] > media_CA then ani_peste_medie + 1;
		end;

		output;
	end;

	keep media_CA ani_peste_medie;
run;

proc print data=masiv_CA;
	title "Analiza cifrei de afaceri folosind masive – Inditex România";
run;
