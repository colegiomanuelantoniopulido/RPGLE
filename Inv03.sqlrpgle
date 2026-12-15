**free

//=============================================================================
//   SISTEMA     : INVENTARIO
//   PROGRAMA    : INV02 (Valor Total de Productos - Modular Free-Form)
//   DESCRIPCION : Calcula valor total de inventario con procedimientos y
//                 manejo seguro de errores (Fase 1 - Ejercicio 1)
//   AUTOR       : José García
//   FECHA       : 2026-12-11
//=============================================================================

ctl-opt dftactgrp(*no) actgrp(*new) option(*srcstmt: *nodebugio);

// 1. Constantes y plantilla de estructura (reutilizable en procedimientos)
dcl-c MAX_PRODUCTOS 3;

dcl-ds t_producto qualified template;
    codigo     int(10) inz(0);
    nombre     varchar(30) inz('');
    precio     packed(7:2) inz(0);
    existencia int(5) inz(0);
end-ds;

// 2. Variables globales mínimas del flujo principal
dcl-ds productos likeds(t_producto) dim(MAX_PRODUCTOS) inz(*likeds);
dcl-s subtotal     packed(11:2) inz(0);
dcl-s totalGeneral packed(11:2) inz(0);
dcl-s x            int(5) inz(0);
dcl-s pausa        char(1) inz('');

// 3. Flujo principal limpio (solo orquesta llamadas a procedimientos)
for x = 1 to %elem(productos);
    cargarProducto(x: productos(x));

    // Guarda el producto en la tabla física Db2
    if guardarProductoDB(productos(x));
        dsply ('DB2 OK: Producto ' + %char(productos(x).codigo) + ' guardado.');
    else;
        dsply ('DB2 ERROR: No se guardo (Codigo duplicado o fallo).');
    endif;

    subtotal = calcularSubtotal(productos(x));
    totalGeneral += subtotal;

    dsply (productos(x).nombre + ' | Subt: ' + %char(subtotal));
    dsply ('--------------------------------------------------');
endfor;

mostrarResumen(productos: totalGeneral);

dsply 'Presione Enter para salir.' '' pausa;
*inlr = *on;
return;

//=============================================================================
// NUEVO SUBPROCEDIMIENTO: Inserción segura en Db2
//=============================================================================
dcl-proc guardarProductoDB;
    dcl-pi *n ind;
        prod likeds(t_producto) const;
    end-pi;

    // Variables anfitrión (Host Variables) locales para SQL
    dcl-s wCodigo     int(10);
    dcl-s wNombre     varchar(30);
    dcl-s wPrecio     packed(7:2);
    dcl-s wExistencia int(5);

    wCodigo     = prod.codigo;
    wNombre     = prod.nombre;
    wPrecio     = prod.precio;
    wExistencia = prod.existencia;

    exec sql
        INSERT INTO JOSEGARCI1.PRODUCTOS (CODIGO, NOMBRE, PRECIO, EXISTENCIA)
        VALUES (:wCodigo, :wNombre, :wPrecio, :wExistencia)
        WITH NONE;

        // Si el código ya existe (-803), actualiza el registro existente
        if sqlcode = -803;
            exec sql
                UPDATE JOSEGARCI1.PRODUCTOS
                SET NOMBRE     = :wNombre,
                   PRECIO     = :wPrecio,
                   EXISTENCIA = :wExistencia,
                   FECHA_REG  = CURRENT_TIMESTAMP
                WHERE CODIGO     = :wCodigo
                WITH NONE;
        endif;

    // SQLSTATE '00000' significa inserción exitosa sin advertencias ni errores
    if sqlstate = '00000';
        return *on;
    else;
        dsply ('SQLCODE: ' + %char(sqlcode) + ' STATE: ' + sqlstate);
        return *off;
    endif;
end-proc;

//=============================================================================
// SUBPROCEDIMIENTOS (Lógica encapsulada y reutilizable)
//=============================================================================

dcl-proc cargarProducto;
    dcl-pi *n;
        indice int(5) const;
        prod   likeds(t_producto);
    end-pi;

    prod.codigo     = pedirEntero('Codigo ' + %char(indice) + ':': 999999999);
    prod.nombre     = pedirTexto('Nombre ' + %char(indice) + ':');
    prod.precio     = pedirDecimal('Precio ' + %char(indice) + ':');
    prod.existencia = pedirEntero('Existencia ' + %char(indice) + ':': 32767);
end-proc;

//-----------------------------------------------------------------------------
dcl-proc calcularSubtotal;
    dcl-pi *n packed(11:2);
        prod likeds(t_producto) const;
    end-pi;

    return prod.precio * prod.existencia;
end-proc;

//-----------------------------------------------------------------------------
dcl-proc pedirTexto;
    dcl-pi *n varchar(30);
        etiqueta varchar(20) const;
    end-pi;

    dcl-s entrada char(30) inz('');
    dcl-s texto   varchar(30) inz('');
    dcl-s valido  ind inz(*off);

    dow not valido;
        clear entrada;
        dsply etiqueta '' entrada;
        texto = %trim(entrada);

        if texto = '';
            dsply 'Error: el nombre no puede estar vacio.';
        elseif %check('0123456789.,-+ ': texto) = 0;
            dsply 'Error: el nombre no puede ser solo numeros.';
        else;
            valido = *on;
        endif;
    enddo;

    return texto;
end-proc;
//-----------------------------------------------------------------------------
dcl-proc pedirEntero;
    dcl-pi *n int(10);
        etiqueta varchar(20) const;
        maxValor int(10) const;
    end-pi;

    dcl-s entrada char(25) inz('');
    dcl-s valor   int(10) inz(0);
    dcl-s valido  ind inz(*off);

    dow not valido;
        clear entrada;
        dsply etiqueta '' entrada;

        monitor;
            valor = %int(%trim(entrada));
            if valor >= 0 and valor <= maxValor;
                valido = *on;
            else;
                dsply ('Error: rango permitido 0..' + %char(maxValor));
            endif;
        on-error;
            dsply 'Error: ingrese un numero entero valido.';
        endmon;
    enddo;

    return valor;
end-proc;

//-----------------------------------------------------------------------------
dcl-proc pedirDecimal;
    dcl-pi *n packed(7:2);
        etiqueta varchar(9) const;
    end-pi;

    dcl-s entrada char(25) inz('');
    dcl-s valor   packed(7:2) inz(0);
    dcl-s valido  ind inz(*off);

    dow not valido;
        clear entrada;
        dsply etiqueta '' entrada;

        monitor;
            valor = %dec(%trim(entrada): 7: 2);
            if valor >= 0;
                valido = *on;
            else;
                dsply 'Error: el monto debe ser >= 0.';
            endif;
        on-error;
            dsply 'Error: ingrese un decimal valido (ej 12.50).';
        endmon;
    enddo;

    return valor;
end-proc;

//-----------------------------------------------------------------------------
dcl-proc mostrarResumen;
    dcl-pi *n;
        lista likeds(t_producto) dim(MAX_PRODUCTOS) const;
        total packed(11:2) const;
    end-pi;

    dcl-s i    int(5) inz(0);
    dcl-s subt packed(11:2) inz(0);

    dsply ('==================================================');
    dsply ('           RESUMEN FINAL DE INVENTARIO            ');
    dsply ('==================================================');

    for i = 1 to %elem(lista);
        subt = calcularSubtotal(lista(i));
        dsply ('Item ' + %char(i) + ': Cod=' + %char(lista(i).codigo));
        dsply ('Item ' + %char(i) + ': Nom=' + lista(i).nombre);
        dsply ('Item ' + %char(i) + ': Can=' + %char(lista(i).existencia));
        dsply ('Item ' + %char(i) + ': Pre=' + %char(lista(i).precio));
        dsply ('Item ' + %char(i) + ': Subt=' + %char(subt));
    endfor;

    dsply ('==================================================');
    dsply ('TOTAL GENERAL: ' + %char(total));
    dsply ('==================================================');
end-proc;