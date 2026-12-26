**free
ctl-opt option(*srcstmt:*nodebugio);

/copy /home/JOSEGARCI/rpgle_repo/ISLR/Islr.rpgleinc

dcl-ds entrada   likeds(t_islr_entrada) inz;
dcl-ds resultado likeds(t_islr_resultado) inz;

dcl-s wEmpresa   char(20) inz('');
dcl-s wAno       int(10)  inz(2025);
dcl-s wTotIngre  packed(11:2) inz(0);
dcl-s wTotEgre   packed(11:2) inz(0);
dcl-s wTotSalar  packed(11:2) inz(0);
dcl-s wTotImpue  packed(11:2) inz(0);

// 1. Pedir Empresa por teclado (ej: CREMA o PULIDO)
dsply 'Empresa (CREMA/PULIDO):' '' wEmpresa;
wEmpresa = %upper(%trim(wEmpresa));

// 2. Consultar acumulados de DICIEMBRE en DBSQL03
exec sql
  select TOTINGRE, TOTEGRE, TOTSALAR, TOTIMPUE
    into :wTotIngre, :wTotEgre, :wTotSalar, :wTotImpue
    from JOSEGARCI1.DBSQL03
   where EMPRESA = :wEmpresa
     and MES = 'DICIEMBRE'
   fetch first 1 row only;

if sqlcode <> 0;
  dsply ('No existe DICIEMBRE para: ' + %trim(wEmpresa));
  *inlr = *on;
  return;
endif;

// Asignar valores traidos de DBSQL03
entrada.islr703venta = wTotIngre;
entrada.islr711TotIn = wTotIngre;
entrada.islr713ComNe = wTotEgre;
entrada.islr715TotCo = wTotEgre;
entrada.islr735Salar = wTotSalar;
entrada.islr737TriPa = wTotImpue;

// 3. Pedir datos manuales por teclado
entrada.islr712InvIn = pedirDecimal('712 Inventario Inicial:');
entrada.islr717InvFi = pedirDecimal('717 Inventario Final:');
entrada.islr741DeAmo = pedirDecimal('741 Depreciacion:');

// 4. Ejecutar calculos en CALCULA3
resultado = calcularISLR(entrada);

// 5. Insertar resultado final en DBSQL04
exec sql
  insert into JOSEGARCI1.DBSQL04 (
    EMPRESA, ANO,
    ISLR703VENTA, ISLR711TOTIN, ISLR712INVIN,
    ISLR713COMNE, ISLR715TOTCO, ISLR716TOTME,
    ISLR717INVFI, ISLR718COSVE, ISLR735SALAR,
    ISLR737TRIPA, ISLR741DEAMO, ISLR743TOTGA,
    ISLR734TOCOV, ISLR942UTIEJ, ISLR442TOTPA
  )
  values (
    :wEmpresa, :wAno,
    :entrada.islr703venta, :entrada.islr711TotIn, :entrada.islr712InvIn,
    :entrada.islr713ComNe, :entrada.islr715TotCo, :resultado.islr716TotMe,
    :entrada.islr717InvFi, :resultado.islr718CosVe, :entrada.islr735Salar,
    :entrada.islr737TriPa, :entrada.islr741DeAmo, :resultado.islr743TotGa,
    :resultado.islr734ToCoV, :resultado.islr942UtiEj, :resultado.islr442TotPa
  )
  with none;

if sqlcode = 0;
  dsply ('ISLR guardado. Utilidad 942: ' + %char(resultado.islr942UtiEj));
else;
  dsply ('Error SQL al insertar: ' + %char(sqlcode));
endif;

*inlr = *on;
return;
