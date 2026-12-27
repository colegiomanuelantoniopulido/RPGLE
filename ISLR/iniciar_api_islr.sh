#!/QOpenSys/pkgs/bin/bash
cd /home/JOSEGARCI/rpgle_repo/ISLR

cat << 'EOF' > api_islr.js
const http = require('http');
const db = require('idb-connector');

const PORT = 8088;

function ejecutarSQL(sql) {
  return new Promise((resolve, reject) => {
    const conn = new db.dbconn();
    conn.conn('*LOCAL');
    const stmt = new db.dbstmt(conn);
    stmt.exec(sql, (res, err) => {
      stmt.close();
      conn.disconn();
      conn.close();
      if (err) reject(err);
      else resolve(res);
    });
  });
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    return res.end();
  }

  // GET: Consultar registros calculados en DBSQL04
  if (req.method === 'GET' && req.url === '/api/islr') {
    try {
      const rows = await ejecutarSQL('SELECT RRN(A) AS RRN, A.* FROM JOSEGARCI1.DBSQL04 A ORDER BY RRN(A) DESC');
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify(rows));
    } catch (e) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ error: e.message }));
    }
  }

  // POST: Leer DBSQL03 (DICIEMBRE), calcular ISLR y guardar en DBSQL04
  if (req.method === 'POST' && req.url === '/api/islr/calcular') {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', async () => {
      try {
        const { empresa, ano, invIn, invFi, deAmo } = JSON.parse(body);
        const emp = String(empresa || '').trim().toUpperCase();
        const anio = parseInt(ano) || 2025;

        const base = await ejecutarSQL(
          `SELECT TOTINGRE, TOTEGRE, TOTSALAR, TOTIMPUE FROM JOSEGARCI1.DBSQL03 WHERE EMPRESA = '${emp}' AND MES = 'DICIEMBRE' FETCH FIRST 1 ROW ONLY`
        );

        if (!base || base.length === 0) {
          res.writeHead(404, { 'Content-Type': 'application/json' });
          return res.end(JSON.stringify({ error: `No existe DICIEMBRE en DBSQL03 para ${emp}` }));
        }

        const c703 = Number(base[0].TOTINGRE) || 0;
        const c711 = c703;
        const c712 = Number(invIn) || 0;
        const c713 = Number(base[0].TOTEGRE) || 0;
        const c715 = c713;
        const c716 = +(c712 + c715).toFixed(2);
        const c717 = Number(invFi) || 0;
        const c718 = +(c716 - c717).toFixed(2);
        const c735 = Number(base[0].TOTSALAR) || 0;
        const c737 = Number(base[0].TOTIMPUE) || 0;
        const c741 = Number(deAmo) || 0;
        const c743 = +(c735 + c737 + c741).toFixed(2);
        const c734 = c718;
        const c942 = +(c711 - c734 - c743).toFixed(2);
        const c442 = c942 > 0 ? +(c942 * 0.26).toFixed(2) : 0;

        await ejecutarSQL(`
          INSERT INTO JOSEGARCI1.DBSQL04 (
            EMPRESA, ANO, ISLR703VENTA, ISLR711TOTIN, ISLR712INVIN,
            ISLR713COMNE, ISLR715TOTCO, ISLR716TOTME, ISLR717INVFI,
            ISLR718COSVE, ISLR735SALAR, ISLR737TRIPA, ISLR741DEAMO,
            ISLR743TOTGA, ISLR734TOCOV, ISLR942UTIEJ, ISLR442TOTPA
          ) VALUES (
            '${emp}', ${anio}, ${c703}, ${c711}, ${c712},
            ${c713}, ${c715}, ${c716}, ${c717},
            ${c718}, ${c735}, ${c737}, ${c741},
            ${c743}, ${c734}, ${c942}, ${c442}
          ) WITH NONE
        `);

        res.writeHead(200, { 'Content-Type': 'application/json' });
        return res.end(JSON.stringify({ ok: true, c942 }));
      } catch (e) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        return res.end(JSON.stringify({ error: e.message }));
      }
    });
    return;
  }

  // DELETE: Vaciar DBSQL04
  if (req.method === 'DELETE' && req.url === '/api/islr') {
    try {
      await ejecutarSQL('DELETE FROM JOSEGARCI1.DBSQL04 WITH NONE');
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ ok: true }));
    } catch (e) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify({ error: e.message }));
    }
  }

  res.writeHead(404);
  res.end('Ruta no encontrada');
});

server.listen(PORT, () => console.log(`API ISLR activa en puerto ${PORT}`));
EOF

kill $(ps -ef | grep '[a]pi_islr.js' | awk '{print $2}') 2>/dev/null || true
nohup node api_islr.js > api_islr.log 2>&1 &
echo "API ISLR iniciada en puerto 8088. Revisa api_islr.log"
