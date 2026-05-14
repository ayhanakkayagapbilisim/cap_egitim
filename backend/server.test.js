const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const { createServer, DB_PATH } = require('./server');

function listen(server) {
  return new Promise((resolve) => {
    server.listen(0, '127.0.0.1', () => {
      resolve(server.address().port);
    });
  });
}

async function request(port, path, options = {}) {
  const response = await fetch(`http://127.0.0.1:${port}${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  return { status: response.status, body: await response.json() };
}

test('CAP backend exposes auth, 550 students and parent notification flow', async () => {
  if (fs.existsSync(DB_PATH)) fs.unlinkSync(DB_PATH);
  const server = createServer();
  const port = await listen(server);

  try {
    const health = await request(port, '/health');
    assert.equal(health.status, 200);
    assert.equal(health.body.students, 550);

    const login = await request(port, '/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        role: 'teacher',
        email: 'ogretmen@capdemo.com',
        password: 'Ogretmen2026',
      }),
    });
    assert.equal(login.status, 200);
    assert.equal(login.body.user.role, 'teacher');

    const wrongLogin = await request(port, '/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        role: 'teacher',
        email: 'ogretmen@capdemo.com',
        password: 'yanlis',
      }),
    });
    assert.equal(wrongLogin.status, 401);

    const attendance = await request(port, '/attendance', {
      method: 'POST',
      body: JSON.stringify({ studentId: 'stu-001', status: 'yok' }),
    });
    assert.equal(attendance.status, 201);
    assert.equal(attendance.body.notification.role, 'parent');

    const notifications = await request(port, '/notifications?role=parent');
    assert.equal(notifications.status, 200);
    assert.equal(notifications.body.notifications.length, 1);
    assert.match(notifications.body.notifications[0].message, /yok/);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});
