**free
ctl-opt dftactgrp(*no) actgrp(*new)
        bnddir('JOSEGARCI1/INVBNDDIR')
        option(*srcstmt: *nodebugio);

// Subimos un nivel (../) porque este archivo esta dentro de fase03/
/copy '../INVSRVH.rpgleinc'

dcl-ds prod likeds(t_producto) inz(*likeds);
dcl-s subtotal     packed(11:2) inz(0);
dcl-s totalGeneral packed(11:2) inz(0);
dcl-s contador     int(5) inz(0);
dcl-s errMsg       varchar(100) inz('');
dcl-s errLinea     char(52) inz('');
dcl-s pausa        char(1) inz('');

// Configuracion SQL del modulo
exec sql
    set option commit = *none, closqlcsr = *endmod;

// 1. Declarar cursor sobre la tabla DB2
exec sql
    declare C_PROD cursor for
        select CODIGO, NOMBRE, PRECIO, EXISTENCIA
        from JOSEGARCI1.PRODUCTO3
        order by CODIGO;

// 2. Abrir cursor
exec sql open C_PROD;

if sqlstate <> '00000';
    exec sql get diagnostics condition 1 :errMsg = MESSAGE_TEXT;
    errLinea = 'ERR OPEN ' + sqlstate + ': ' + errMsg;
    dsply errLinea;
else;
    // 3. Recorrer fila por fila hasta fin de datos ('02000')
    dow sqlstate = '00000';
        clear prod;
        exec sql fetch next from C_PROD into :prod;

        if sqlstate = '00000';
            contador += 1;
            subtotal = invCalcularSubtotal(prod);
            totalGeneral += subtotal;
            dsply (prod.nombre + ' Subt: ' + %char(subtotal));
        elseif sqlstate <> '02000';
            exec sql get diagnostics condition 1 :errMsg = MESSAGE_TEXT;
            errLinea = 'ERR FETCH ' + sqlstate + ': ' + errMsg;
            dsply errLinea;
        endif;
    enddo;

    // 4. Cerrar cursor siempre
    exec sql close C_PROD;
endif;

dsply ('Leidos: ' + %char(contador) + ' productos');
dsply ('TOTAL GENERAL: ' + %char(totalGeneral));
dsply ('TOTAL -10%:    ' + %char(invAplicarDescuento(totalGeneral: 10)));
dsply 'Fin Fase 3 Ej 1. Enter para salir.' '' pausa;

*inlr = *on;
return;