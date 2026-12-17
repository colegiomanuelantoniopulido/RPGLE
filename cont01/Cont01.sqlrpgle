**free
//ctl-opt dftactgrp(*no) actgrp(*new);
ctl-opt dftactgrp(*no) actgrp(*new) option(*srcstmt:*nodebugio);

/copy '/home/JOSEGARCI/rpgle_repo/cont01/Cont01.rpgleinc'

dcl-ds mimonto likeds(t_monto);
dcl-ds miresultado likeds(t_resultado);

// Arreglo con los meses subsiguientes a proyectar (puedes agregar más)
dcl-s listaMeses char(15) dim(12) ctdata perrcd(1);
dcl-s i int(5);

// 1. Valores iniciales (Noviembre)  // --- LÓGICA PRINCIPAL ---
mimonto.mes = 'NOVIEMBRE';
mimonto.TotIngre = 29315.00;
mimonto.TotEgre = 22180.00;

// Guardamos Noviembre como base inicial en Db2
exec sql
  insert into JOSEGARCI1.DBSQL02 (MES, SENIAT42, SENIAT33)
  values (:mimonto.mes, :mimonto.TotIngre, :mimonto.TotEgre)
  with none;

// 2. Ciclo para los meses subsiguientes (+10% acumulado cada mes)
for i = 1 to %elem(listaMeses);
  // Llamamos al Service Program pasando los valores del mes anterior

  miresultado = calcularMesSeniat(mimonto);

  // Actualizamos mimonto para que el siguiente mes calcule el 10% sobre este nuevo valor
  mimonto.mes      = listaMeses(i);
  mimonto.TotIngre = miresultado.seniat42;
  mimonto.TotEgre  = miresultado.seniat33;

// Insertamos el mes proyectado en la tabla Db2
  exec sql
    insert into JOSEGARCI1.DBSQL02 (MES, SENIAT42, SENIAT33)
    values (:mimonto.mes, :miresultado.seniat42, :miresultado.seniat33)
    with none;
endfor;

*inlr = *on;
return;

**CTDATA listaMeses
DICIEMBRE
ENERO
FEBRERO
MARZO
ABRIL
MAYO
JUNIO
JULIO
AGOSTO
SEPTIEMBRE
OCTUBRE
NOVIEMBRE
