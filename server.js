const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');

const app = express();

app.use(cors({
    origin: '*', // Izinkan akses dari semua asal (untuk development)
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'], // Izinkan metode HTTP ini
    allowedHeaders: ['Content-Type', 'Authorization'] // Izinkan header ini
}));

// ================= MIDDLEWARE =================
app.use(express.json());
app.use(express.static('public'));

// ================= DATABASE =================
const pool = new Pool({
    user: 'postgres',
    host: 'localhost',
    database: 'smartlaundry_db',
    password: '460808',
    port: 5432,
});

// ================= REGISTER =================
app.post('/register', async (req, res) => {
    const { name, email, password } = req.body;

    try {
        const checkUser = await pool.query(
            'SELECT * FROM users WHERE email = $1',
            [email]
        );

        if (checkUser.rows.length > 0) {
            return res.status(400).json({ message: 'Email sudah terdaftar' });
        }

        const result = await pool.query(
            'INSERT INTO users (name, email, password) VALUES ($1, $2, $3) RETURNING id, name, email',
            [name, email, password]
        );

        res.status(201).json(result.rows[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Server Error');
    }
});

// ================= LOGIN =================
app.post('/login', async (req, res) => {
    const { email, password } = req.body;

    try {
        const result = await pool.query(
            'SELECT * FROM users WHERE email = $1 AND password = $2',
            [email, password]
        );

        if (result.rows.length > 0) {
            res.json(result.rows[0]);
        } else {
            res.status(401).json({ message: 'Email atau Password salah' });
        }
    } catch (err) {
        console.error(err);
        res.status(500).send('Server Error');
    }
});

// ================= SERVICES =================
app.get('/services', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM services');
        res.json(result.rows);
    } catch (err) {
        res.status(500).send('Server Error');
    }
});

// ================= CREATE ORDER =================
app.post('/orders', async (req, res) => {
    // 1. Tangkap SEMUA data dari Flutter, termasuk weight dan total_price
    const { user_id, service_id, weight, address, notes, days, total_price } = req.body;

    try {
        // 2. Insert ke tabel orders dengan memastikan weight dan total_price masuk ke kolom database
        const orderRes = await pool.query(
            `INSERT INTO orders (user_id, service_id, weight, address, notes, days, total_price, status) 
             VALUES ($1, $2, $3, $4, $5, $6, $7, 'Pending') RETURNING *`,
            [user_id, service_id, weight, address, notes, days, total_price]
        );

        res.status(201).json(orderRes.rows[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Error creating order');
    }
});

// ================= USER ORDERS =================
app.get('/orders/:userId', async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT o.*, s.name as service_name 
             FROM orders o 
             JOIN services s ON o.service_id = s.id 
             WHERE o.user_id = $1 
             ORDER BY o.created_at DESC`,
            [req.params.userId]
        );

        res.json(result.rows);
    } catch (err) {
        res.status(500).send('Error fetching orders');
    }
});

// ================= ADMIN =================
app.get('/admin/orders', async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT o.*, u.name as user_name, s.name as service_name 
             FROM orders o 
             JOIN users u ON o.user_id = u.id 
             JOIN services s ON o.service_id = s.id 
             ORDER BY o.created_at DESC`
        );

        res.json(result.rows);
    } catch (err) {
        res.status(500).send('Error fetching admin orders');
    }
});

app.put('/admin/orders/:id', async (req, res) => {
    try {
        await pool.query(
            'UPDATE orders SET status = $1 WHERE id = $2',
            [req.body.status, req.params.id]
        );
        res.send('Status updated');
    } catch (err) {
        res.status(500).send('Error updating status');
    }
});

app.get('/admin/income', async (req, res) => {
    try {
        const result = await pool.query(
            'SELECT SUM(total_price) as total FROM orders WHERE status = $1',
            ['Selesai'] // Menyesuaikan dengan status selesai (biasanya 'Selesai' atau 'Done')
        );
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).send('Error fetching income');
    }
});

// ================= DELETE =================
app.delete('/orders/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM orders WHERE id = $1', [req.params.id]);
        res.send('Deleted');
    } catch (err) {
        res.status(500).send('Error deleting order');
    }
});

app.delete('/admin/orders/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM orders WHERE id = $1', [req.params.id]);
        res.send('Deleted');
    } catch (err) {
        res.status(500).send('Error deleting order');
    }
});

// ================= JALANKAN SERVER =================
app.listen(3000, '0.0.0.0', () => {
    console.log('Server SmartLaundry siap di http://0.0.0.0:3000');
});