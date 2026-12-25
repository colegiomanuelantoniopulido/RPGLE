
#!/QOpenSys/pkgs/bin/bash
cd /home/JOSEGARCI/rpgle_repo/ESTARESU

cat << 'EOF' > api_estares.js
const http = require('http');
const { dbconn, dbstmt } = require('idb-connector');

const PORT = 8087;
const LIB = 'JOSEGARCI1';
const TABLA = 'DBSQL03';

function ejecutarSQL(sql) {
  return new Promise((resolve, reject) => {
    const conn = new dbconn();
    conn.conn('*LOCAL');
    const stmt = new dbstmt(conn);
    stmt.exec(sql, (rs, err) => {
      stmt.close();
      conn.disconn();
      conn.close();
      if (err) reject(err);
      else resolve(rs || []);
    });
  });
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const parsedUrl = new URL(req.url, `http://localhost:${PORT}`);
  const urlParts = parsedUrl.pathname.split('/').filter(Boolean);
  const empresa = (parsedUrl.searchParams.get('empresa') || 'CREMA').trim().toUpperCase().replace(/'/g, "''");

  // Vaciar solo los registros de la empresa seleccionada
  if (req.method === 'DELETE' && urlParts[0] === 'api' && urlParts[1] === 'vaciar') {
    try {
      await ejecutarSQL(`DELETE FROM ${LIB}.${TABLA} WHERE EMPRESA = '${empresa}' WITH NONE`);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  // Listar registros de la empresa seleccionada
  if (req.method === 'GET' && urlParts[0] === 'api' && urlParts[1] === 'dbsql03') {
    try {
      const rows = await ejecutarSQL(`SELECT RRN(A) AS RRN, A.* FROM ${LIB}.${TABLA} A WHERE A.EMPRESA = '${empresa}' ORDER BY RRN(A)`);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(rows));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  // Insertar un mes acumulando solo dentro de la empresa seleccionada
  if (req.method === 'POST' && urlParts[0] === 'api' && urlParts[1] === 'dbsql03') {
    let body = '';
    req.on('data', chunk => { body += chunk; });
    req.on('end', async () => {
      try {
        const { EMPRESA, MES, INGRE, EGRE, IMPUE, SALAR } = JSON.parse(body);
        const empLimpia = String(EMPRESA || empresa).trim().toUpperCase().replace(/'/g, "''");
        const mesLimpio = String(MES || '').trim().toUpperCase().replace(/'/g, "''");
        const ingre = Number(INGRE) || 0;
        const egre = Number(EGRE) || 0;
        const impue = Number(IMPUE) || 0;
        const salar = Number(SALAR) || 0;

        const prev = await ejecutarSQL(`SELECT COALESCE(SUM(INGRE), 0) AS SUM_ING, COALESCE(SUM(EGRE), 0) AS SUM_EGR, COALESCE(SUM(IMPUE), 0) AS SUM_IMP, COALESCE(SUM(SALAR), 0) AS SUM_SAL FROM ${LIB}.${TABLA} WHERE EMPRESA = '${empLimpia}'`);
        const totIngre = Number((Number(prev[0].SUM_ING) + ingre).toFixed(2));
        const totEgre = Number((Number(prev[0].SUM_EGR) + egre).toFixed(2));
        const totImpue = Number((Number(prev[0].SUM_IMP) + impue).toFixed(2));
        const totSalar = Number((Number(prev[0].SUM_SAL) + salar).toFixed(2));

        await ejecutarSQL(`INSERT INTO ${LIB}.${TABLA} (EMPRESA, MES, INGRE, EGRE, IMPUE, SALAR, TOTINGRE, TOTEGRE, TOTIMPUE, TOTSALAR) VALUES ('${empLimpia}', '${mesLimpio}', ${ingre}, ${egre}, ${impue}, ${salar}, ${totIngre}, ${totEgre}, ${totImpue}, ${totSalar}) WITH NONE`);

        res.writeHead(201, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true, TOTINGRE: totIngre, TOTEGRE: totEgre, TOTIMPUE: totImpue, TOTSALAR: totSalar }));
      } catch (err) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: String(err) }));
      }
    });
    return;
  }

  // Eliminar una fila por RRN
  if (req.method === 'DELETE' && urlParts[0] === 'api' && urlParts[1] === 'dbsql03' && urlParts[2]) {
    const rrn = parseInt(urlParts[2], 10);
    try {
      await ejecutarSQL(`DELETE FROM ${LIB}.${TABLA} A WHERE RRN(A) = ${rrn} WITH NONE`);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'Ruta no encontrada' }));
});

server.listen(PORT, () => {
  console.log(`API Estado de Resultados (CREMA / PULIDO) escuchando en puerto ${PORT}`);
});
EOF

kill -9 `ps -ef | grep "[n]ode.*api_estares.js" | awk '{print $2}'` 2>/dev/null
nohup /QOpenSys/pkgs/bin/node /home/JOSEGARCI/rpgle_repo/ESTARESU/api_estares.js > /home/JOSEGARCI/rpgle_repo/ESTARESU/api_estares.log 2>&1 &
echo "API CREMA / PULIDO iniciada en puerto 8087."
