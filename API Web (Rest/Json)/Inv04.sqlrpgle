**free
ctl-opt dftactgrp(*no) actgrp(*new) option(*srcstmt: *nodebugio);

// Interfaz de entrada/salida (Reemplaza a los DSPLY)
dcl-pi *n;
    pCodigo     int(10)     const;
    pNombre     char(30)    const;
    pPrecio     packed(7:2) const;
    pExistencia int(5)      const;
    pOk         char(1);           // 'S' = Guardado, 'N' = Error
    pMensaje    char(60);          // Mensaje de respuesta para la web
end-pi;

exec sql set option commit = *none, closqlcsr = *endmod;

// Inserta en tu tabla física Db2
exec sql
    INSERT INTO JOSEGARCI1.PRODUCTOS (CODIGO, NOMBRE, PRECIO, EXISTENCIA)
    VALUES (:pCodigo, :pNombre, :pPrecio, :pExistencia)
    WITH NONE;

if sqlstate = '00000';
    pOk      = 'S';
    pMensaje = 'Producto guardado correctamente en Db2.';
elseif sqlcode = -803;
    pOk      = 'N';
    pMensaje = 'Error: El codigo de producto ya existe.';
else;
    pOk      = 'N';
    pMensaje = 'Error Db2 SQLCODE: ' + %char(sqlcode);
endif;

*inlr = *on;
return;
