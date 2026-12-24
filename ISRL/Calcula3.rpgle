**free
ctl-opt nomain;

/copy /home/JOSEGARCI/rpgle_repo/ISLR/EstaRes1.rpgleinc

dcl-proc calcularTotales export;
  dcl-pi *n likeds(t_resultado);
    monto likeds(t_monto) const;
  end-pi;

  dcl-ds res likeds(t_resultado);

  res.TotIngre = %dech(monto.TotIngre + monto.Ingre : 11 : 2);
  res.TotImpue = %dech(monto.TotImpue + monto.Impue : 11 : 2);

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
