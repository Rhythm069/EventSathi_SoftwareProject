
const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");
const helmet = require("helmet");
const rateLimit = require("express-rate-limit");

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// Security and middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

app.use(
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 100,
    message: "Too many requests. Please try again later.",
  })
);

// Test route
app.get("/", (req, res) => {
  res.json({
    message: "Welcome to EventSathy API!",
    status: "Server is running successfully",
  });
});

// Health check
app.get("/api/health", (req, res) => {
  res.json({
    success: true,
    message: "EventSathy backend is healthy",
  });
});

app.listen(PORT, () => {
  console.log(`EventSathy server running at http://localhost:${PORT}`);
});
