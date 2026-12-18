#!/QOpenSys/usr/bin/sh

DIR="/home/JOSEGARCI/rpgle_repo/cont01"
cd $DIR

echo "1. Verificando tabla JOSEGARCI1.DBSQL02..."
system "RUNSQL SQL('SELECT * FROM JOSEGARCI1.DBSQL02 FETCH FIRST 1 ROW ONLY') COMMIT(*NONE)" 2>/dev/null

echo "2. Generando api_seniat.js en $DIR (puerto 8086)..."
cat << 'EOF' > $DIR/api_seniat.js
const http = require('http');
const { dbconn, dbstmt } = require('idb-connector');

const PORT = 8086;

const server = http.createServer((req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    return res.end();
  }

  if (req.method === 'GET' && req.url === '/api/dbsql02') {
    const connection = new dbconn();
    connection.conn('*LOCAL');
    const statement = new dbstmt(connection);

    const sql = 'SELECT * FROM JOSEGARCI1.DBSQL02';
    statement.exec(sql, (rows, err) => {
      statement.close();
      connection.disconn();
      connection.close();

      if (err) {
        res.writeHead(500, { 'Content-Type': 'application/json' });
        return res.end(JSON.stringify({ error: err.message || err }));
      }
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(rows));
    });
  } else {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Ruta no encontrada' }));
  }
});

server.listen(PORT, () => {
  console.log('API DBSQL02 escuchando en puerto ' + PORT);
});
EOF

echo "3. Reiniciando servicio en segundo plano (API_SENIAT)..."
pkill -f "api_seniat.js" 2>/dev/null
sleep 1
nohup /QOpenSys/pkgs/bin/node $DIR/api_seniat.js > $DIR/api_seniat.log 2>&1 &

echo "Listo. API activa desde $DIR en el puerto 8086."

