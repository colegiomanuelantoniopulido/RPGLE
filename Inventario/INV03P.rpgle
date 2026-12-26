**free
ctl-opt dftactgrp(*no) actgrp(*new)
        bnddir('JOSEGARCI1/INVBNDDIR')
        option(*srcstmt: *nodebugio);

/copy /home/JOSEGARCI1/Inventario/INVSRVH.rpgleinc

dcl-ds productos likeds(t_producto) dim(MAX_PRODUCTOS) inz(*likeds);
dcl-s totalBruto packed(11:2) inz(0);
dcl-s totalNeto  packed(11:2) inz(0);
dcl-s i          int(5) inz(0);
dcl-s pausa      char(1) inz('');

productos(1).codigo = 101;
productos(1).nombre = 'Teclado Mecanico';
productos(1).precio = 45.50;
productos(1).existencia = 10;

productos(2).codigo = 102;
productos(2).nombre = 'Mouse Inalambrico';
productos(2).precio = 18.00;
productos(2).existencia = 5;

productos(3).codigo = 103;
productos(3).nombre = 'Monitor 24';
productos(3).precio = 199.99;
productos(3).existencia = 2;

for i = 1 to %elem(productos);
    dsply (productos(i).nombre + ' Subt: '
           + %char(invCalcularSubtotal(productos(i))));
endfor;

totalBruto = invCalcularTotal(productos);
totalNeto  = invAplicarDescuento(totalBruto: 10);

dsply ('TOTAL BRUTO: ' + %char(totalBruto));
dsply ('TOTAL -10%:  ' + %char(totalNeto));
dsply 'Fin Fase 2 Ej 1. Enter para salir.' '' pausa;

*inlr = *on;
return;