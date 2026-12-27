**free
ctl-opt nomain;

/copy /home/JOSEGARCI/rpgle_repo/ISLR/Islr.rpgleinc

dcl-proc calcularISLR export;
  dcl-pi *n likeds(t_islr_resultado);
    datos likeds(t_islr_entrada) const;
  end-pi;

  dcl-ds res likeds(t_islr_resultado) inz;

  // 716: Total Mercancia Disponible (712 + 715)
  res.islr716TotMe = %dech(datos.islr712InvIn + datos.islr715TotCo : 11 : 2);

  // 718: Costo de Ventas Mercancias Vendidas (716 - 717)
  res.islr718CosVe = %dech(res.islr716TotMe - datos.islr717InvFi : 11 : 2);

  // 743: Total Gastos antes Liberalidades y Donaciones (735 + 737 + 741)
  res.islr743TotGa = %dech(datos.islr735Salar + datos.islr737TriPa + datos.islr741DeAmo : 11 : 2);

  // 734: Total Costo de Ventas (Igual a 718)
  res.islr734ToCoV = res.islr718CosVe;

  // 942: Utilidad o Perdida Ejercicio antes de Liberalidades (711 - 734 - 743)
  res.islr942UtiEj = %dech(datos.islr711TotIn - res.islr734ToCoV - res.islr743TotGa : 11 : 2);

  // 442: Total a Pagar (26% de la Utilidad 942 si es mayor a 0)
  if res.islr942UtiEj > 0;
    res.islr442TotPa = %dech(res.islr942UtiEj * 0.26 : 11 : 2);
  else;
    res.islr442TotPa = 0;
  endif;

  return res;
end-proc;

dcl-proc pedirDecimal export;
  dcl-pi *n packed(11:2);
    etiqueta char(30) const;
  end-pi;

  dcl-s msg     char(30);
  dcl-s entrada char(15) inz('');
  dcl-s valor   packed(11:2) inz(0);
  dcl-s valido  ind inz(*off);

  msg = etiqueta;

  dow not valido;
    clear entrada;
    dsply msg '' entrada;

    monitor;
      valor = %dec(%trim(entrada): 11: 2);
      if valor >= 0;
        valido = *on;
      else;
        dsply 'Error: el monto debe ser >= 0.';
      endif;
    on-error;
      dsply 'Error: decimal invalido (ej 12.50).';
    endmon;
  enddo;

  return valor;
end-proc;
