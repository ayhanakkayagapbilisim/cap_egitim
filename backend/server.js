const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const { randomUUID } = require('node:crypto');

const PORT = Number(process.env.PORT || 4000);
const DATA_DIR = path.join(__dirname, 'data');
const DB_PATH = path.join(DATA_DIR, 'db.json');

const users = [
  { id: 'u-owner', role: 'owner', name: 'Elif Yonetici', email: 'sahip@capdemo.com', password: 'Sahip2026' },
  { id: 'u-teacher', role: 'teacher', name: 'Mehmet Hoca', email: 'ogretmen@capdemo.com', password: 'Ogretmen2026' },
  { id: 'u-student', role: 'student', name: 'Ayse Demir', email: 'ogrenci@capdemo.com', password: 'Ogrenci2026' },
  { id: 'u-parent', role: 'parent', name: 'Zeynep Demir', email: 'veli@capdemo.com', password: 'Veli2026' },
];

function createStudents() {
  const names = ['Ayse Demir', 'Kerem Aydin', 'Ece Yilmaz', 'Mert Kaya', 'Zeynep Arslan', 'Deniz Celik', 'Can Kaya', 'Elif Sahin'];
  const groups = ['YKS Sayisal', 'YKS Esit Agirlik', 'LGS Hazirlik', 'TYT Kamp'];
  return Array.from({ length: 550 }, (_, index) => {
    const number = index + 1;
    return {
      id: `stu-${String(number).padStart(3, '0')}`,
      name: number === 1 ? 'Ayse Demir' : `${names[index % names.length]} ${number}`,
      group: groups[index % groups.length],
      score: 55 + (index % 42),
      parentId: 'u-parent',
      teacherId: 'u-teacher',
      risk: index % 9 === 0 ? 'high' : index % 5 === 0 ? 'medium' : 'low',
    };
  });
}

function defaultDb() {
  return {
    users,
    students: createStudents(),
    attendance: [],
    notifications: [],
    payments: [],
    reports: [],
    messages: [],
  };
}

function ensureDb() {
  if (!fs.existsSync(DATA_DIR)) fs.mkdirSync(DATA_DIR, { recursive: true });
  if (!fs.existsSync(DB_PATH)) {
    fs.writeFileSync(DB_PATH, JSON.stringify(defaultDb(), null, 2), 'utf8');
  }
}

function readDb() {
  ensureDb();
  return JSON.parse(fs.readFileSync(DB_PATH, 'utf8'));
}

function writeDb(db) {
  fs.writeFileSync(DB_PATH, JSON.stringify(db, null, 2), 'utf8');
}

function sendJson(res, status, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type,Authorization',
  });
  res.end(body);
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', (chunk) => {
      body += chunk;
      if (body.length > 1_000_000) req.destroy();
    });
    req.on('end', () => {
      if (!body) return resolve({});
      try {
        resolve(JSON.parse(body));
      } catch (error) {
        reject(error);
      }
    });
  });
}

function publicUser(user) {
  return { id: user.id, role: user.role, name: user.name, email: user.email };
}

async function handleRequest(req, res) {
  const url = new URL(req.url, `http://${req.headers.host}`);
  if (req.method === 'OPTIONS') return sendJson(res, 200, { ok: true });

  try {
    if (req.method === 'GET' && url.pathname === '/health') {
      const db = readDb();
      return sendJson(res, 200, {
        ok: true,
        service: 'CAP Backend',
        students: db.students.length,
        notifications: db.notifications.length,
      });
    }

    if (req.method === 'POST' && url.pathname === '/auth/login') {
      const body = await parseBody(req);
      const db = readDb();
      const user = db.users.find((item) => item.email.toLowerCase() === String(body.email || '').toLowerCase());
      if (!user || user.password !== body.password || (body.role && user.role !== body.role)) {
        return sendJson(res, 401, { ok: false, message: 'Giris bilgileri hatali.' });
      }
      return sendJson(res, 200, {
        ok: true,
        token: `demo-${user.role}-${Date.now()}`,
        user: publicUser(user),
      });
    }

    if (req.method === 'GET' && url.pathname === '/students') {
      const db = readDb();
      const limit = Math.min(Number(url.searchParams.get('limit') || 50), 550);
      return sendJson(res, 200, { ok: true, total: db.students.length, students: db.students.slice(0, limit) });
    }

    if (req.method === 'GET' && url.pathname === '/dashboard/owner') {
      const db = readDb();
      return sendJson(res, 200, {
        ok: true,
        metrics: {
          activeStudents: db.students.length,
          parentSatisfaction: 94,
          monthlyRevenue: 842000,
          riskAlerts: db.students.filter((student) => student.risk === 'high').length,
        },
      });
    }

    if (req.method === 'POST' && url.pathname === '/attendance') {
      const body = await parseBody(req);
      const db = readDb();
      const student = db.students.find((item) => item.id === (body.studentId || 'stu-001'));
      if (!student) return sendJson(res, 404, { ok: false, message: 'Ogrenci bulunamadi.' });

      const attendance = {
        id: randomUUID(),
        studentId: student.id,
        studentName: student.name,
        status: String(body.status || '').toLowerCase(),
        lesson: body.lesson || 'TYT Matematik',
        createdAt: new Date().toISOString(),
      };
      db.attendance.unshift(attendance);

      let notification = null;
      if (attendance.status.includes('yok')) {
        notification = {
          id: randomUUID(),
          role: 'parent',
          parentId: student.parentId,
          title: 'Devamsizlik bildirimi',
          message: `${student.name} bugun ${attendance.lesson} dersinde yok olarak isaretlendi.`,
          createdAt: new Date().toISOString(),
          read: false,
        };
        db.notifications.unshift(notification);
      }

      writeDb(db);
      return sendJson(res, 201, { ok: true, attendance, notification });
    }

    if (req.method === 'GET' && url.pathname === '/notifications') {
      const db = readDb();
      const role = url.searchParams.get('role');
      const notifications = role ? db.notifications.filter((item) => item.role === role) : db.notifications;
      return sendJson(res, 200, { ok: true, notifications });
    }

    if (req.method === 'POST' && url.pathname === '/payments/create') {
      const body = await parseBody(req);
      const db = readDb();
      const payment = {
        id: randomUUID(),
        parentId: body.parentId || 'u-parent',
        amount: Number(body.amount || 8500),
        status: 'mock_payment_link_created',
        paymentUrl: `https://pay.capdemo.local/${randomUUID()}`,
        createdAt: new Date().toISOString(),
      };
      db.payments.unshift(payment);
      writeDb(db);
      return sendJson(res, 201, { ok: true, payment });
    }

    if (req.method === 'POST' && url.pathname === '/reports/pdf') {
      const body = await parseBody(req);
      const db = readDb();
      const report = {
        id: randomUUID(),
        studentId: body.studentId || 'stu-001',
        title: body.title || 'Haftalik gelisim raporu',
        pdfUrl: `/reports/${Date.now()}-haftalik-rapor.pdf`,
        status: 'mock_pdf_ready',
        createdAt: new Date().toISOString(),
      };
      db.reports.unshift(report);
      writeDb(db);
      return sendJson(res, 201, { ok: true, report });
    }

    if (req.method === 'POST' && url.pathname === '/messages') {
      const body = await parseBody(req);
      const db = readDb();
      const message = {
        id: randomUUID(),
        from: body.from || 'CAP Sistem',
        to: body.to || 'u-parent',
        text: body.text || 'Demo mesaji',
        createdAt: new Date().toISOString(),
      };
      db.messages.unshift(message);
      writeDb(db);
      return sendJson(res, 201, { ok: true, message });
    }

    return sendJson(res, 404, { ok: false, message: 'Endpoint bulunamadi.' });
  } catch (error) {
    return sendJson(res, 500, { ok: false, message: error.message });
  }
}

function createServer() {
  ensureDb();
  return http.createServer(handleRequest);
}

if (require.main === module) {
  createServer().listen(PORT, () => {
    console.log(`CAP backend running at http://127.0.0.1:${PORT}`);
  });
}

module.exports = { createServer, readDb, writeDb, defaultDb, DB_PATH };
