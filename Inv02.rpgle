**free
// Prueba Git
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

dcl-ds productos dim(3) qualified;
    codigo     int(10);
    nombre     varchar(30);
    precio     packed(7:2);
    existencia int(5);
end-ds;

// 2. Declaración de variables independiente (dcl-s):

dcl-s Subtotal      packed(11:2);
dcl-s totalGeneral  packed(11:2) inz (0);
dcl-s x             Int(5);
dcl-s entrada       char(50);

// 3. Operación matemática:

for x = 1 to %elem(productos);
    clear entrada;
    dsply ('Ingrese codigo para producto ' + %char(x) + ':') '' entrada;
    productos(x).codigo = %dec(entrada: 10: 0);

    clear entrada;
    dsply ('Ingrese nombre del producto ' + %char(x) + ':') '' entrada;
    productos(x).nombre = entrada;

    clear entrada;
    dsply ('Ingrese precio del producto ' + %char(x) + ':') '' entrada;
    productos(x).precio = %dec(entrada: 7:2);

    clear entrada;
    dsply ('Ingrese existencia del producto ' + %char(x) + ':') '' entrada;
    productos(x).existencia = %dec(entrada: 5: 0);

    subtotal = productos(x).precio * productos(x).existencia;
    totalGeneral = totalGeneral + subtotal;

    dsply ('>> REGISTRADO: ' + productos(x).nombre + ' | Subtotal: $' + %char(subtotal));
    dsply ('--------------------------------------------------');

endfor;

// --- 4. VISUALIZACIÓN DEL REPORTE FINAL ---
dsply ('==================================================');
dsply ('           RESUMEN FINAL DE INVENTARIO            ');
dsply ('==================================================');

for x = 1 to %elem(productos);
    subtotal = productos(x).precio * productos(x).existencia;
    
    dsply ('Item ' + %char(x) + ': Cod=' + %char(productos(x).codigo) + ' | ' + productos(x).nombre);
    dsply ('Item ' + %char(x) + ': Cant=' + %char(productos(x).existencia) + ' | Precio=$' + %char(productos(x).precio)
    + ' | Subt=$' + %char(subtotal));
endfor;

dsply ('==================================================');
dsply ('>>> TOTAL GENERAL DEL INVENTARIO: $' + %char(totalGeneral)) '' entrada;
dsply ('==================================================');

return;


