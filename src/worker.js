const DEFAULT_ADMIN_PIN = 'CSEAIGCET';

const DEFAULT_COMPLAINTS = [
  {
    id: 'GCET-2026-1041',
    studentName: 'Priyanshu Pandey',
    rollNo: '2500971520149',
    department: 'CSE-AIML',
    category: 'Lab & Wi-Fi Infrastructure',
    priority: 'High/Urgent',
    location: 'Block B - Computer Lab 3',
    subject: 'Ubuntu Dual-Boot & LAN Connectivity Down on Systems 12-18',
    description:
      'During the Data Structures practical session, systems 12 through 18 in Block B Lab 3 failed to connect to the college intranet and GCC compiler packages were missing.',
    image: '',
    status: 'In Progress',
    remarks: 'IT Support Engineer assigned. Switch port replacement scheduled today at 4:00 PM.',
    createdAt: '2026-12-12 10:30 AM',
    history: [
      { status: 'Pending', timestamp: '2026-12-12 10:30 AM', note: 'Complaint registered by student', by: 'Student' },
      { status: 'In Progress', timestamp: '2026-12-12 01:15 PM', note: 'IT Support Engineer assigned for switch port replacement', by: 'Admin / IT Cell' }
    ]
  },
  {
    id: 'GCET-2026-1042',
    studentName: 'Ananya Sharma',
    rollNo: '2400970100042',
    department: 'Civil',
    category: 'Hostel & Mess',
    priority: 'Medium',
    location: 'Girls Hostel - Wing A',
    subject: 'Solar Water Heater Malfunction on 2nd Floor',
    description:
      'Hot water supply in Wing A 2nd floor washrooms has been unavailable for the past two mornings due to winter morning peak load.',
    image: '',
    status: 'Resolved',
    remarks: 'Electrician repaired the thermostat relay and auxiliary geyser backup is now active.',
    createdAt: '2026-12-10 08:15 AM',
    history: [
      { status: 'Pending', timestamp: '2026-12-10 08:15 AM', note: 'Complaint registered by student', by: 'Student' },
      { status: 'Resolved', timestamp: '2026-12-10 04:40 PM', note: 'Thermostat relay repaired; auxiliary geyser active', by: 'Hostel Warden' }
    ]
  },
  {
    id: 'GCET-2026-1043',
    studentName: 'Rohan Verma',
    rollNo: '2500970130088',
    department: 'IT',
    category: 'Library',
    priority: 'Low',
    location: 'Central Library - Reference Section',
    subject: 'Request for Additional Copies of AKTU Quantum & Cormen Algorithms',
    description:
      'With semester exams approaching, reference copies of Introduction to Algorithms (CLRS) are insufficient for 2nd-year students.',
    image: '',
    status: 'Pending',
    remarks: '',
    createdAt: '2026-12-14 02:45 PM',
    history: [
      { status: 'Pending', timestamp: '2026-12-14 02:45 PM', note: 'Complaint registered by student', by: 'Student' }
    ]
  },
  {
    id: 'GCET-2026-1044',
    studentName: 'Siddharth Singh',
    rollNo: '2300970310112',
    department: 'ECE',
    category: 'Transport',
    priority: 'Medium',
    location: 'Route No. 07 (Noida Sec-62 Bus)',
    subject: 'Morning Bus Arrival Delay at Sector 62 Electronic City',
    description:
      'College Bus Route 07 has been arriving 20 minutes late at the pick-up point, causing students to miss the 9:00 AM first lecture attendance.',
    image: '',
    status: 'Pending',
    remarks: '',
    createdAt: '2026-12-15 09:20 AM',
    history: [
      { status: 'Pending', timestamp: '2026-12-15 09:20 AM', note: 'Complaint registered by student', by: 'Student' }
    ]
  },
  {
    id: 'GCET-2026-1045',
    studentName: 'Neha Gupta',
    rollNo: '2400970400067',
    department: 'ME',
    category: 'Cleanliness & Sanitation',
    priority: 'High/Urgent',
    location: 'Block A - Ground Floor Drinking Water Cooler',
    subject: 'RO Water Purifier Filter Indicator Blinking Red',
    description:
      'The RO drinking water dispenser near the Mechanical Workshop is showing a service warning and water flow is very slow.',
    image: '',
    status: 'Resolved',
    remarks: 'RO cartridges replaced and TDS levels verified at 65 ppm by maintenance staff.',
    createdAt: '2026-12-11 01:10 PM',
    history: [
      { status: 'Pending', timestamp: '2026-12-11 01:10 PM', note: 'Complaint registered by student', by: 'Student' },
      { status: 'Resolved', timestamp: '2026-12-11 05:00 PM', note: 'RO cartridges replaced; TDS verified at 65 ppm', by: 'Maintenance Dept' }
    ]
  }
];

function jsonResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store'
    }
  });
}

async function sha256Bytes(value) {
  const bytes = new TextEncoder().encode(String(value || ''));
  return new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
}

async function sha256Hex(value) {
  const digest = await sha256Bytes(value);
  return Array.from(digest, (b) => b.toString(16).padStart(2, '0')).join('');
}

async function timingSafeStringEqual(a, b) {
  if (!a || !b) return false;
  const [hashA, hashB] = await Promise.all([sha256Bytes(a), sha256Bytes(b)]);
  return crypto.subtle.timingSafeEqual(hashA, hashB);
}

async function isAdminAuthorized(request, env) {
  const providedPin = (request.headers.get('X-Admin-Pin') || '').trim();
  const expectedPin = (env.ADMIN_PIN || DEFAULT_ADMIN_PIN).trim();
  return timingSafeStringEqual(providedPin, expectedPin);
}

function rowToComplaint(row) {
  let history = [];
  try {
    history = JSON.parse(row.history || '[]');
  } catch {
    history = [];
  }
  return {
    id: row.id,
    studentName: row.student_name,
    rollNo: row.roll_no,
    department: row.department,
    category: row.category,
    priority: row.priority,
    location: row.location,
    subject: row.subject,
    description: row.description,
    image: row.image || '',
    status: row.status,
    remarks: row.remarks || '',
    createdAt: row.created_at,
    history
  };
}

async function seedComplaints(db, items) {
  const baseOrder = Date.now();
  const stmts = [db.prepare('DELETE FROM complaints')];

  items.forEach((item, index) => {
    const sortOrder = baseOrder - index * 1000;
    stmts.push(
      db
        .prepare(
          `INSERT INTO complaints (
            id, student_name, roll_no, department, category, priority,
            location, subject, description, image, status, remarks,
            created_at, history, owner_token_hash, sort_order
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
        )
        .bind(
          String(item.id),
          String(item.studentName || ''),
          String(item.rollNo || ''),
          String(item.department || ''),
          String(item.category || ''),
          String(item.priority || 'Medium'),
          String(item.location || ''),
          String(item.subject || ''),
          String(item.description || ''),
          String(item.image || ''),
          String(item.status || 'Pending'),
          String(item.remarks || ''),
          String(item.createdAt || ''),
          JSON.stringify(Array.isArray(item.history) ? item.history : []),
          '',
          sortOrder
        )
    );
  });

  stmts.push(
    db.prepare("INSERT OR REPLACE INTO meta (key, value) VALUES ('seeded', '1')")
  );

  await db.batch(stmts);
}

async function ensureInitialized(db) {
  await db.batch([
    db.prepare(`CREATE TABLE IF NOT EXISTS complaints (
      id TEXT PRIMARY KEY,
      student_name TEXT NOT NULL,
      roll_no TEXT NOT NULL,
      department TEXT NOT NULL,
      category TEXT NOT NULL,
      priority TEXT NOT NULL,
      location TEXT NOT NULL,
      subject TEXT NOT NULL,
      description TEXT NOT NULL,
      image TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL DEFAULT 'Pending',
      remarks TEXT NOT NULL DEFAULT '',
      created_at TEXT NOT NULL,
      history TEXT NOT NULL DEFAULT '[]',
      owner_token_hash TEXT NOT NULL DEFAULT '',
      sort_order INTEGER NOT NULL DEFAULT 0
    )`),
    db.prepare(`CREATE TABLE IF NOT EXISTS meta (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )`)
  ]);

  // Upgrade existing live D1 tables created prior to owner_token_hash
  const cols = await db.prepare('PRAGMA table_info(complaints)').all();
  const hasOwnerCol = (cols.results || []).some((col) => col.name === 'owner_token_hash');
  if (!hasOwnerCol) {
    await db
      .prepare("ALTER TABLE complaints ADD COLUMN owner_token_hash TEXT NOT NULL DEFAULT ''")
      .run();
  }

  const seededRow = await db
    .prepare("SELECT value FROM meta WHERE key = 'seeded' LIMIT 1")
    .first();

  if (!seededRow) {
    await seedComplaints(db, DEFAULT_COMPLAINTS);
  }
}

async function readJsonBody(request) {
  try {
    return await request.json();
  } catch {
    return null;
  }
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const { pathname } = url;
    const method = request.method.toUpperCase();

    console.log(JSON.stringify({ message: 'incoming request', method, path: pathname }));

    if (!pathname.startsWith('/api/')) {
      return env.ASSETS.fetch(request);
    }

    try {
      if (method === 'GET' && pathname === '/api/health') {
        return jsonResponse({ ok: true, storage: 'd1' });
      }

      if (method === 'POST' && pathname === '/api/admin/verify') {
        const payload = await readJsonBody(request);
        const pin = payload && typeof payload.pin === 'string' ? payload.pin.trim() : '';
        const expectedPin = (env.ADMIN_PIN || DEFAULT_ADMIN_PIN).trim();
        const valid = await timingSafeStringEqual(pin, expectedPin);
        if (!valid) {
          return jsonResponse({ ok: false, error: 'Invalid passcode' }, 401);
        }
        return jsonResponse({ ok: true });
      }

      if (!env.DB) {
        return jsonResponse({ error: 'D1 database binding (DB) is not configured' }, 500);
      }

      await ensureInitialized(env.DB);

      if (method === 'GET' && pathname === '/api/complaints') {
        const { results } = await env.DB.prepare(
          'SELECT * FROM complaints ORDER BY sort_order DESC'
        ).all();
        return jsonResponse({ complaints: (results || []).map(rowToComplaint) });
      }

      if (method === 'POST' && pathname === '/api/complaints') {
        const payload = await readJsonBody(request);
        if (!payload || !payload.id || !payload.subject || !payload.studentName) {
          return jsonResponse({ error: 'Invalid complaint payload' }, 400);
        }

        const rawOwnerToken =
          typeof payload.ownerToken === 'string' ? payload.ownerToken.trim() : '';
        const ownerTokenHash = rawOwnerToken ? await sha256Hex(rawOwnerToken) : '';

        const complaint = {
          id: String(payload.id).trim(),
          studentName: String(payload.studentName).trim(),
          rollNo: String(payload.rollNo || '').trim(),
          department: String(payload.department || '').trim(),
          category: String(payload.category || '').trim(),
          priority: String(payload.priority || 'Medium').trim(),
          location: String(payload.location || '').trim(),
          subject: String(payload.subject).trim(),
          description: String(payload.description || '').trim(),
          image: String(payload.image || ''),
          status: 'Pending',
          remarks: '',
          createdAt: String(payload.createdAt || ''),
          history: Array.isArray(payload.history) ? payload.history : []
        };

        await env.DB.prepare(
          `INSERT INTO complaints (
            id, student_name, roll_no, department, category, priority,
            location, subject, description, image, status, remarks,
            created_at, history, owner_token_hash, sort_order
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
        )
          .bind(
            complaint.id,
            complaint.studentName,
            complaint.rollNo,
            complaint.department,
            complaint.category,
            complaint.priority,
            complaint.location,
            complaint.subject,
            complaint.description,
            complaint.image,
            complaint.status,
            complaint.remarks,
            complaint.createdAt,
            JSON.stringify(complaint.history),
            ownerTokenHash,
            Date.now()
          )
          .run();

        return jsonResponse({ complaint }, 201);
      }

      if (method === 'POST' && pathname === '/api/complaints/reset') {
        if (!(await isAdminAuthorized(request, env))) {
          return jsonResponse({ error: 'Admin authorization required' }, 401);
        }

        const payload = await readJsonBody(request);
        const items =
          payload && Array.isArray(payload.complaints) && payload.complaints.length > 0
            ? payload.complaints
            : DEFAULT_COMPLAINTS;

        await seedComplaints(env.DB, items);
        const { results } = await env.DB.prepare(
          'SELECT * FROM complaints ORDER BY sort_order DESC'
        ).all();
        return jsonResponse({ complaints: (results || []).map(rowToComplaint) });
      }

      const itemMatch = pathname.match(/^\/api\/complaints\/([^/]+)$/);
      if (itemMatch) {
        const targetId = decodeURIComponent(itemMatch[1]);

        if (method === 'PATCH') {
          if (!(await isAdminAuthorized(request, env))) {
            return jsonResponse({ error: 'Admin authorization required' }, 401);
          }

          const existing = await env.DB.prepare(
            'SELECT * FROM complaints WHERE id = ? LIMIT 1'
          )
            .bind(targetId)
            .first();

          if (!existing) {
            return jsonResponse({ error: 'Complaint not found' }, 404);
          }

          const payload = (await readJsonBody(request)) || {};
          const nextStatus =
            payload.status !== undefined ? String(payload.status) : existing.status;
          const nextRemarks =
            payload.remarks !== undefined ? String(payload.remarks) : existing.remarks;
          const nextHistory = Array.isArray(payload.history)
            ? JSON.stringify(payload.history)
            : existing.history;

          await env.DB.prepare(
            'UPDATE complaints SET status = ?, remarks = ?, history = ? WHERE id = ?'
          )
            .bind(nextStatus, nextRemarks, nextHistory, targetId)
            .run();

          const updated = await env.DB.prepare(
            'SELECT * FROM complaints WHERE id = ? LIMIT 1'
          )
            .bind(targetId)
            .first();

          return jsonResponse({ complaint: rowToComplaint(updated) });
        }

        if (method === 'DELETE') {
          const existing = await env.DB.prepare(
            'SELECT id, status, owner_token_hash FROM complaints WHERE id = ? LIMIT 1'
          )
            .bind(targetId)
            .first();

          if (!existing) {
            return jsonResponse({ error: 'Complaint not found' }, 404);
          }

          const isAdmin = await isAdminAuthorized(request, env);
          if (!isAdmin) {
            const ownerToken = (request.headers.get('X-Owner-Token') || '').trim();
            const providedHash = ownerToken ? await sha256Hex(ownerToken) : '';
            const ownerMatch =
              Boolean(existing.owner_token_hash) &&
              Boolean(providedHash) &&
              (await timingSafeStringEqual(providedHash, existing.owner_token_hash));

            if (!ownerMatch) {
              return jsonResponse(
                { error: 'Only the complaint submitter or an admin can remove this complaint' },
                403
              );
            }
            if (existing.status !== 'Pending') {
              return jsonResponse(
                { error: 'Only pending complaints can be withdrawn by the submitter' },
                403
              );
            }
          }

          await env.DB.prepare('DELETE FROM complaints WHERE id = ?')
            .bind(targetId)
            .run();

          return jsonResponse({ deleted: targetId });
        }

        return jsonResponse({ error: 'Method not allowed' }, 405);
      }

      return jsonResponse({ error: 'Route not found' }, 404);
    } catch (err) {
      console.error(
        JSON.stringify({
          message: 'api request failed',
          path: pathname,
          error: err instanceof Error ? err.message : String(err)
        })
      );
      return jsonResponse({ error: 'Internal server error' }, 500);
    }
  }
};
