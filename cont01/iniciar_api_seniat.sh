#!/QOpenSys/pkgs/bin/bash
cd /home/JOSEGARCI/rpgle_repo

cat << 'EOF' > api_seniat.js
const http = require('http');
const { exec } = require('child_process');
const { dbconn, dbstmt } = require('idb-connector');

const PORT = 8086;
const LIB = 'JOSEGARCI1';
const TABLAS_PERMITIDAS = ['DBSQL01', 'DBSQL02'];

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

function ejecutarComando(cmd) {
  return new Promise((resolve, reject) => {
    exec(cmd, (err, stdout, stderr) => {
      if (err) reject(stderr || stdout || err.message);
      else resolve(stdout || stderr);
    });
  });
}

function escaparValor(val) {
  if (val === null || val === undefined || val === '') return 'NULL';
  if (!isNaN(val) && String(val).trim() !== '') return Number(val);
  return `'${String(val).replace(/'/g, "''")}'`;
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const urlParts = req.url.split('?')[0].split('/').filter(Boolean);

  // 1. Actualizar Service Program CALCULA1
  if (req.method === 'POST' && urlParts[0] === 'api' && urlParts[1] === 'updsrvpgm') {
    try {
      const salida = await ejecutarComando('system "UPDSRVPGM SRVPGM(JOSEGARCI1/CALCULA1) MODULE(JOSEGARCI1/CALCULA1)"');
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, mensaje: salida.trim() || 'Service program actualizado.' }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  // 2. Ejecutar programa CONT01
  if (req.method === 'POST' && urlParts[0] === 'api' && urlParts[1] === 'ejecutar-cont01') {
    try {
      const salida = await ejecutarComando('system "CALL PGM(JOSEGARCI1/CONT01)"');
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true, mensaje: salida.trim() || 'Programa CONT01 ejecutado correctamente.' }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  // 3. Vaciar tabla seleccionada
  if (req.method === 'DELETE' && urlParts[0] === 'api' && urlParts[1] === 'vaciar' && urlParts[2]) {
    const tabla = urlParts[2].toUpperCase();
    if (!TABLAS_PERMITIDAS.includes(tabla)) {
      res.writeHead(400, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Tabla no permitida' }));
      return;
    }
    try {
      await ejecutarSQL(`DELETE FROM ${LIB}.${tabla} WITH NONE`);
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ ok: true }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
    return;
  }

  // 4. Rutas CRUD: /api/tabla/:nombre o /api/tabla/:nombre/:rrn
  if (urlParts[0] !== 'api' || urlParts[1] !== 'tabla' || !urlParts[2]) {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Ruta no encontrada' }));
    return;
  }

  const tabla = urlParts[2].toUpperCase();
  const rrn = urlParts[3] ? parseInt(urlParts[3], 10) : null;

  if (!TABLAS_PERMITIDAS.includes(tabla)) {
    res.writeHead(400, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Tabla no permitida' }));
    return;
  }

  let body = '';
  req.on('data', chunk => { body += chunk; });
  req.on('end', async () => {
    try {
      const data = body ? JSON.parse(body) : {};

      if (req.method === 'GET') {
        const rows = await ejecutarSQL(`SELECT RRN(A) AS RRN, A.* FROM ${LIB}.${tabla} A ORDER BY RRN(A)`);
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(rows));
      } 
      else if (req.method === 'POST') {
        const cols = Object.keys(data);
        const vals = cols.map(c => escaparValor(data[c]));
        const sql = `INSERT INTO ${LIB}.${tabla} (${cols.join(', ')}) VALUES (${vals.join(', ')}) WITH NONE`;
        await ejecutarSQL(sql);
        res.writeHead(201, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true }));
      } 
      else if (req.method === 'PUT' && rrn) {
        const sets = Object.keys(data).map(c => `${c} = ${escaparValor(data[c])}`);
        const sql = `UPDATE ${LIB}.${tabla} A SET ${sets.join(', ')} WHERE RRN(A) = ${rrn} WITH NONE`;
        await ejecutarSQL(sql);
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true }));
      } 
      else if (req.method === 'DELETE' && rrn) {
        const sql = `DELETE FROM ${LIB}.${tabla} A WHERE RRN(A) = ${rrn} WITH NONE`;
        await ejecutarSQL(sql);
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ ok: true }));
      } 
      else {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Operación o RRN inválido' }));
      }
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: String(err) }));
    }
  });
});

server.listen(PORT, () => {
  console.log(`API Db2 escuchando en puerto ${PORT}`);
});
EOF

kill -9 `ps -ef | grep "[n]ode api_seniat.js" | awk '{print $2}'` 2>/dev/null
nohup /QOpenSys/pkgs/bin/node api_seniat.js > api_seniat.log 2>&1 &
echo "API reiniciada en puerto 8086."
