const express = require('express');
const axios = require('axios');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Uses Docker/ECS service URL or EC2 backend IP when deployed, or localhost on single-host/local setup
const BACKEND_URL = process.env.BACKEND_URL || 'http://localhost:5000';

// Middleware to parse form data
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

// Serve the HTML form
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Health check endpoint for AWS EC2 / ECS verification
app.get('/health', (req, res) => {
    res.status(200).json({ status: 'healthy', backendUrl: BACKEND_URL });
});

// Handle form submission and forward it to Flask
app.post('/submit', async (req, res) => {
    try {
        const { name, email } = req.body;

        // Forward data to Flask backend (bypass system HTTP_PROXY for local/VPC/Docker calls)
        const response = await axios.post(
            `${BACKEND_URL}/submit`,
            { name, email },
            { proxy: false }
        );

        // Display Flask's response in the browser
        res.send(`
            <h2>Response from Flask Backend:</h2>
            <pre>${JSON.stringify(response.data, null, 2)}</pre>
            <a href="/">Go Back</a>
        `);
    } catch (error) {
        const details = error.response
            ? JSON.stringify(error.response.data)
            : error.message;
        console.error('Error connecting to Flask:', details);
        res.status(500).send(`
            <h2>Error connecting to Flask Backend</h2>
            <p>${details}</p>
            <a href="/">Go Back</a>
        `);
    }
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Express Frontend running on http://0.0.0.0:${PORT}`);
    console.log(`Configured BACKEND_URL: ${BACKEND_URL}`);
});
