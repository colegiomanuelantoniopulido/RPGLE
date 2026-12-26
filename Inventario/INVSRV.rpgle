**free
ctl-opt nomain option(*srcstmt: *nodebugio);

/copy /home/JOSEGARCI1/Inventario/INVSRVH.rpgleinc

dcl-proc invCalcularSubtotal export;
    dcl-pi *n packed(11:2);
        prod likeds(t_producto) const;
    end-pi;

    return prod.precio * prod.existencia;
end-proc;

dcl-proc invCalcularTotal export;
    dcl-pi *n packed(11:2);
        lista likeds(t_producto) dim(MAX_PRODUCTOS) const;
    end-pi;

    dcl-s i     int(5) inz(0);
    dcl-s total packed(11:2) inz(0);

    for i = 1 to %elem(lista);
        total += invCalcularSubtotal(lista(i));
    endfor;

    return total;
end-proc;

dcl-proc invAplicarDescuento export;
    dcl-pi *n packed(11:2);
        monto      packed(11:2) const;
        porcentaje packed(5:2) const;
    end-pi;

    dcl-s factor packed(7:4) inz(0);

    if porcentaje <= 0 or porcentaje >= 100;
        return monto;
    endif;

    factor = 1 - (porcentaje / 100);
    return %dech(monto * factor: 11: 2);
end-proc;