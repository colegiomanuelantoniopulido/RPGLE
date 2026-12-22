**free
ctl-opt option(*srcstmt:*nodebugio);

/copy /home/JOSEGARCI/rpgle_repo/ESTARESU/EstaRes1.rpgleinc

dcl-ds mimonto likeds(t_monto);
dcl-ds miresultado likeds(t_resultado);

dcl-s listaMeses char(15) dim(12) inz;
dcl-s i int(5);
dcl-s wMes      char(15);
dcl-s wIngre    packed(15:2);
dcl-s wImpue    packed(15:2);
dcl-s wTotIngre packed(15:2);
dcl-s wTotImpue packed(15:2);

listaMeses(1)  = 'ENERO';
listaMeses(2)  = 'FEBRERO';
listaMeses(3)  = 'MARZO';
listaMeses(4)  = 'ABRIL';
listaMeses(5)  = 'MAYO';
listaMeses(6)  = 'JUNIO';
listaMeses(7)  = 'JULIO';
listaMeses(8)  = 'AGOSTO';
listaMeses(9)  = 'SEPTIEMBRE';
listaMeses(10) = 'OCTUBRE';
listaMeses(11) = 'NOVIEMBRE';
listaMeses(12) = 'DICIEMBRE';

mimonto.mes      = ' ';
mimonto.TotIngre = 0;
mimonto.TotImpue = 0;

for i = 1 to %elem(listaMeses);
  mimonto.mes   = listaMeses(i);
  mimonto.ingre = pedirDecimal('Ingresos ' + %trim(listaMeses(i)) + ':');
  mimonto.impue = pedirDecimal('Impuestos ' + %trim(listaMeses(i)) + ':');

  miresultado = calcularTotales(mimonto);

  mimonto.TotIngre = miresultado.TotIngre;
  mimonto.TotImpue = miresultado.TotImpue;

  wMes      = mimonto.mes;
  wIngre    = mimonto.ingre;
  wImpue    = mimonto.impue;
  wTotIngre = mimonto.TotIngre;
  wTotImpue = mimonto.TotImpue;

  exec sql
    insert into JOSEGARCI1.DBSQL03 (MES, INGRE, IMPUE, TOTINGRE, TOTIMPUE)
    values (:wMes, :wIngre, :wImpue, :wTotIngre, :wTotImpue)
    with none;
endfor;

*inlr = *on;
return;
