
const express = require("express");
const pool = require("../config/db");

const router = express.Router();

// Backend health check
router.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "EventSathy API is running successfully!",
    status: "Healthy",
  });
});

// PostgreSQL connection test
router.get("/db-check", async (req, res) => {
  try {
    const result = await pool.query(
      "SELECT current_database() AS database, NOW() AS server_time"
    );

    res.status(200).json({
      success: true,
      message: "PostgreSQL connected successfully!",
      database: result.rows[0].database,
      serverTime: result.rows[0].server_time,
    });
  } catch (error) {
    console.error("Database connection failed:", error.message);

    res.status(500).json({
      success: false,
      message: "Database connection failed",
    });
  }
});

module.exports = router;
