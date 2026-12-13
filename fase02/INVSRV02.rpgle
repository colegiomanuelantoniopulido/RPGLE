**FREE
ctl-opt nomain; // Indica que este fuente solo contiene procedimientos, sin inicio principal

// Incluimos las definiciones compartidas
/copy '/home/JOSEGARCI/rpgle_repo/fase02/INVDEF.rpgleinc'

// Agregamos EXPORT para que otros programas puedan ver y llamar este procedimiento
dcl-proc calcularValorStock export;
  dcl-pi *n packed(11:2);
    prod likeds(t_producto) const;
  end-pi;

  return prod.precio * prod.stock;
end-proc;
