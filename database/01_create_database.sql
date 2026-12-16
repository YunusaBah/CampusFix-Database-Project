-- CampusFix database initialization.
-- This script intentionally does not use IF NOT EXISTS: inspect campusfix_db
-- before running it so an existing database is never silently reused.
CREATE DATABASE campusfix_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE campusfix_db;
