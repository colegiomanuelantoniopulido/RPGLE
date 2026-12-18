**FREE
ctl-opt nomain; // Indica que este fuente solo contiene procedimientos, sin inicio principal

// Incluimos las definiciones compartidas
/copy 'Cont01.rpgleinc'

// Agregamos EXPORT para que otros programas puedan ver y llamar este procedimiento
dcl-proc calcularMesSeniat export;
  dcl-pi *n likeds(t_resultado);
    monto likeds(t_monto) const;
  end-pi;

  // Inicializamos la estructura de resultado
  dcl-ds res likeds(t_resultado);

  // Incremento del 10% sobre los montos recibidos
  res.seniat42 = %dech(monto.TotIngre * 1.10 : 15 : 2);
  res.seniat33 = %dech(monto.TotEgre  * 1.10 : 15 : 2);
  
  return res;
end-proc;

