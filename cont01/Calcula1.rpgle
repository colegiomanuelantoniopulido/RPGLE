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

  // Incremento del 3% sobre los montos recibidos
  res.seniat42 = %dech(monto.TotIngre * 1.03 : 11 : 2);
  res.seniat33 = %dech(monto.TotEgre  * 1.03 : 11 : 2);

    // Cálculo del 16% de IVA y diferencia a pagar
  res.TotIn16 = %dech(res.seniat42 * 0.16 : 15 : 2);
  res.TotEg16 = %dech(res.seniat33 * 0.16 : 15 : 2);
  res.PagoIva = %dech(res.TotIn16 - res.TotEg16 : 15 : 2);

  return res;
end-proc;

