
const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const rateLimit = require("express-rate-limit");

const app = express();

// Security and middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

app.use(
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 100,
    message: {
      success: false,
      message: "Too many requests. Please try again later.",
    },
  })
);

// Welcome route
app.get("/", (req, res) => {
  res.json({
    message: "Welcome to EventSathy API!",
    version: "1.0.0",
  });
});

// API routes
const healthRoutes = require("./routes/health.routes");
app.use("/api", healthRoutes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Route not found",
  });
});

module.exports = app;
