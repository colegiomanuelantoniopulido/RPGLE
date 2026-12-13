**FREE
//ctl-opt dftactgrp(*no) actgrp(*new);
ctl-opt option(*srcstmt:*nodebugio);
/copy '/home/JOSEGARCI/rpgle_repo/fase02/INVDEF.rpgleinc'

dcl-ds miProducto likeds(t_producto);
dcl-s valorTotal packed(11:2);

// --- LÓGICA PRINCIPAL ---
miProducto.codigo = 'LAP-001';
miProducto.precio = 500.00;
miProducto.stock  = 4;

// Llama directamente al procedimiento alojado en el *SRVPGM
valorTotal = calcularValorStock(miProducto);

// Guarda el resultado en la nueva tabla DBSQL01
exec sql
  insert into JOSEGARCI1.DBSQL01 (CODIGO, VALOR_TOTAL)
  values (:miProducto.codigo, :valorTotal)
  with none;

if sqlcode = 0;
  dsply ('Guardado en DBSQL01: ' + %char(valorTotal));
else;
  dsply ('Error SQL: ' + %char(sqlcode));
endif;

*inlr = *on;
return;
