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

// 1. Declara aquí tu estructura de datos (dcl-ds) calificada:
dcl-ds producto qualified;
    codigo  Integer(10) inz (501);
    precio    Packed(7:2) inz (120.50);
    existencia Integer (5) inz (10);
end-ds;

// 2. Declara aquí tu variable independiente (dcl-s) para el total:

dcl-s valorTotal packed (9:2);

// 3. Escribe la operación matemática usando la nomenclatura de punto (.):

valorTotal = producto.precio * producto.existencia;

// 4. Muestra el resultado con dsply y termina con return;

dsply (' Valor Total Inventario: ' + %char(valorTotal));
return; 


