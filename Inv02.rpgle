**free

//=============================================================================
//   SISTEMA     : INVENTARIO
//   PROGRAMA    : INV01 (Valor Total de Productos)
//   DESCRIPCION : calcular el valor total de un producto en almacén (Precio × Existencias)
//   AUTOR       : José García
//   FECHA       : 2026-12-06
//=============================================================================
//   HISTORIAL DE MODIFICACIONES:
//   Fecha      Autor         ID_Ticket   Descripción
//   ---------- ------------ ----------- --------------------------------------
//   2026-12-06 J.García     TK-00001    Creación inicial del módulo en Visual Studio Code.
//=============================================================================

ctl-opt dftactgrp(*no) actgrp(*new);

// 1. Declaracion estructura de datos (dcl-ds):

dcl-ds productos dim(3) qualified inz;
    codigo     int(10) inz (0);
    nombre     varchar(30);
    precio     packed(7:2) inz (0);
    existencia int(5) inz (0);
end-ds;

// 2. Declaración de variables independiente (dcl-s):

dcl-s Subtotal      packed(11:2) inz (0);
dcl-s totalGeneral  packed(11:2) inz (0);
dcl-s x             Int(5) inz (0);
dcl-s entrada       char(25);
dcl-s msg varchar(25);

// 3. Operación matemática:

for x = 1 to %elem(productos);
    msg = 'codigo ' + %char(x) + ':';
    clear entrada;
    dsply msg '' entrada;
    productos(x).codigo = %dec(entrada: 10: 0);
  
    msg = 'nombre ' + %char(x) + ':';
    clear entrada;
    dsply msg '' entrada;
    productos(x).nombre = %trim(entrada);

  
    msg = 'precio ' + %char(x) + ':';
    clear entrada;
    dsply msg '' entrada;
    productos(x).precio = %dec(entrada: 7: 2);
  
    msg = 'existencia ' + %char(x) + ':';
    clear entrada;
    dsply msg '' entrada;
    productos(x).existencia = %dec(entrada: 5: 0);

    subtotal = productos(x).precio * productos(x).existencia;
    totalGeneral = totalGeneral + subtotal;

    dsply (productos(x).nombre + 'Subtotal:' + %char(subtotal));
    dsply ('--------------------------------------------------');

endfor;

// --- 4. VISUALIZACIÓN DEL REPORTE FINAL ---
dsply ('==================================================');
dsply ('           RESUMEN FINAL DE INVENTARIO            ');
dsply ('==================================================');

for x = 1 to %elem(productos);
    subtotal = productos(x).precio * productos(x).existencia;
    dsply ('Item ' + %char(x) + ': Cod=' + %char(productos(x).codigo));
    dsply ('Item ' + %char(x) + ': Nom=' + %char(productos(x).nombre));
    dsply ('Item ' + %char(x) + ': Can=' + %char(productos(x).existencia));
    dsply ('Item ' + %char(x) + ': Pre=' + %char(productos(x).precio));
    dsply ('Item ' + %char(x) + ': Subt=' + %char(subtotal));

endfor;

dsply ('==================================================');
dsply ('TOTAL GENERAL' + %char(totalGeneral));
dsply ('=================================');
dsply 'Presione Enter para salir.' '' entrada;
*INLR = *ON;
return;


