**free
ctl-opt option(*srcstmt:*nodebugio);

/copy /home/JOSEGARCI/rpgle_repo/ISLR/EstaRes1.rpgleinc

dcl-ds mimonto likeds(t_monto);
dcl-ds miresultado likeds(t_resultado);

dcl-s islr703venta packed(11:2);
dcl-s islr711TotIn packed(11:2);
dcl-s islr712InvIn packed(11:2);
dcl-s islr713ComNe packed(11:2);
dcl-s islr715TotCo packed(11:2);
dcl-s islr716TotMe packed(11:2);
dcl-s islr717InvFi packed(11:2);
dcl-s islr718CosVe packed(11:2);
dcl-s islr735Salar packed(11:2);
dcl-s islr737TriPa packed(11:2);
dcl-s islr741DeAmo packed(11:2);
dcl-s islr743TotGa packed(11:2);
dcl-s islr734ToCoV packed(11:2);
dcl-s islr942UtiEj packed(11:2);
dcl-s islr442TotPa packed(11:2);

mimonto.ingre = pedirDecimal('Ingresos ' + %trim(listaMeses(i)) + ':');
mimonto.impue = pedirDecimal('Impuestos ' + %trim(listaMeses(i)) + ':');

miresultado = calcularTotales(mimonto);

mimonto.islr711TotIn = miresultado.islr711TotIn;
mimonto.islr715TotCo = miresultado.islr715TotCo;
mimonto.islr716TotMe = miresultado.islr716TotMe;

wAno      = mimonto.ano;
wIngre    = mimonto.ingre;
wImpue    = mimonto.impue;
wTotIngre = mimonto.islr711TotIn;
wTotImpue = mimonto.islr715TotCo;

exec sql
  insert into JOSEGARCI1.DBSQL04 (ANO, ISLR703VENTA, ISLR711TOTIN, ISLR712INVIN, ISLR713COMNE, ISLR715TOTCO, ISLR716TOTME, ISLR717INVFI, ISLR718COSVE, ISLR735SALAR, ISLR737TRIPA, ISLR741DEAMO, ISLR743TOTGA, ISLR734TOCOV, ISLR942UTIEJ, ISLR442TOTPA)
  values (:wAno, :wislr703venta, :wislr711TotIn, :wislr712InvIn, :wislr713ComNe, :wislr715TotCo, :wislr716TotMe, :wislr717InvFi, :wislr718CosVe, :wislr735Salar, :wislr737TriPa, :wislr741DeAmo, :wislr743TotGa, :wislr734ToCoV, :wislr942UtiEj, :wislr442TotPa);
  with none;

*inlr = *on;
return;
