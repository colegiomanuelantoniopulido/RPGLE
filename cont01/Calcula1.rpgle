**FREE
ctl-opt nomain; // Indica que este fuente solo contiene procedimientos, sin inicio principal

// Incluimos las definiciones compartidas
/copy '/home/JOSEGARCI/rpgle_repo/cont01/Cont01.rpgleinc'

// Agregamos EXPORT para que otros programas puedan ver y llamar este procedimiento
dcl-proc calcularMesSeniat export;
  dcl-pi *n likeds(t_resultado);
    monto likeds(t_monto) const;
  end-pi;

  // Inicializamos la estructura de resultado
  dcl-ds res likeds(t_resultado);

  // Incremento del 10% sobre los montos recibidos
  res.seniat42 = monto.TotIngre * 0.10;
  res.seniat33 = monto.TotEgre * 0.10;
  
  return res;
end-proc;

