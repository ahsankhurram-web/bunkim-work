# =============================================================================
# 00_SETUP.R — ENVIRONMENT SETUP & DEPENDENCY INSTALLER
# =============================================================================
# Run this ONCE before running the pipeline for the first time.
# It installs all required R packages and verifies the project structure.
#
# Usage:  source("00_setup.R")
# =============================================================================

cat("\n")
cat("╔══════════════════════════════════════════════════════════════╗\n")
cat("║  FDA MCDM TOOL — ENVIRONMENT SETUP                         ║\n")
cat("╚══════════════════════════════════════════════════════════════╝\n\n")


# ── 1. INSTALL REQUIRED PACKAGES ─────────────────────────────────────────────

required_packages <- c(
  "readxl",     # Excel import (for run_from_excel.R route)
  "openxlsx",   # Excel export (formatted output workbook)
  "dplyr",      # Data manipulation (sensitivity, report tables)
  "tidyr",      # Pivoting data for charts
  "ggplot2",    # Visualization
  "scales",     # Percentage formatting in charts
  "DT",         # Interactive tables (dashboard)
  "shiny",      # Dashboard framework
  "bslib"       # Bootstrap 5 theme for dashboard
)

cat("Checking required packages...\n\n")

installed   <- installed.packages()[, "Package"]
to_install  <- required_packages[!required_packages %in% installed]

if (length(to_install) > 0) {
  cat(sprintf("  Installing %d missing packages: %s\n\n",
              length(to_install), paste(to_install, collapse = ", ")))
  install.packages(to_install, repos = "https://cloud.r-project.org", quiet = TRUE)
  cat("  Installation complete.\n\n")
} else {
  cat("  All packages already installed.\n\n")
}

# Verify all loaded successfully
cat("Verifying packages load correctly:\n")
all_ok <- TRUE
for (pkg in required_packages) {
  ok <- requireNamespace(pkg, quietly = TRUE)
  status <- if (ok) "OK" else "FAILED"
  if (!ok) all_ok <- FALSE
  cat(sprintf("  %-12s  %s\n", pkg, status))
}

if (!all_ok) {
  cat("\n  WARNING: Some packages failed to install. Check error messages above.\n")
} else {
  cat("\n  All packages verified.\n")
}


# ── 2. VERIFY PROJECT STRUCTURE ──────────────────────────────────────────────

cat("\nVerifying project structure...\n\n")

expected_files <- c(
  "00_config.R",
  "00_config_from_excel.R",
  "01_what_engine.R",
  "02_hoq_engine.R",
  "03_topsis_engine.R",
  "04_ctq_scenarios.R",
  "05_sensitivity.R",
  "06_bootstrap.R",
  "07_benchmark.R",
  "08_monte_carlo.R",
  "09_report_tables.R",
  "10_excel_export.R",
  "run_all.R",
  "run_from_excel.R"
)

for (f in expected_files) {
  exists_f <- file.exists(f)
  cat(sprintf("  %-30s  %s\n", f, if (exists_f) "Found" else "MISSING ***"))
}

# Check data directory
template_path <- "../data/FDA_MCDM_Input_Template.xlsx"
cat(sprintf("\n  %-30s  %s\n", "Input Template (../data/)",
            if (file.exists(template_path)) "Found" else "Not found (needed for run_from_excel.R)"))

# Check outputs directory
if (!dir.exists("../outputs")) {
  dir.create("../outputs", showWarnings = FALSE)
  cat(sprintf("  %-30s  Created\n", "outputs/ directory"))
} else {
  cat(sprintf("  %-30s  Found\n", "outputs/ directory"))
}


# ── 3. QUICK SMOKE TEST ─────────────────────────────────────────────────────

cat("\nRunning quick smoke test (base case only, no simulation)...\n\n")

tryCatch({
  source("00_config.R")
  
  # Test WHAT weights (raw importance, no CTQ multiplication)
  what_wts <- WHAT_DEFS$importance
  cat(sprintf("  WHAT weights: SUM = %.1f (3 families × 1.0) ✓\n", sum(what_wts)))
  
  # Test HoQ
  pj_raw  <- as.vector(what_wts %*% REL_MATRIX)
  pj_norm <- pj_raw / sum(pj_raw)
  pj_diff <- pj_norm * HOW_DEFS$difficulty
  pj_roof <- as.vector(pj_diff %*% ROOF_MATRIX)
  pj_hoq  <- pj_diff + pj_roof
  wj      <- pj_hoq / sum(pj_hoq)
  stopifnot(abs(sum(wj) - 1.0) < 1e-10)
  cat("  HoQ wj: SUM = 1.0 ✓\n")

  # Apply post-HoQ CTQ scaling
  wj_ctq <- apply_ctq_scaling(wj, CTQ_BASE$Q, CTQ_BASE$T, CTQ_BASE$C)
  stopifnot(abs(sum(wj_ctq) - 1.0) < 1e-10)
  cat("  Post-HoQ CTQ scaling: SUM = 1.0 ✓\n")
  
  # Test TOPSIS with CTQ-scaled weights
  col_norms <- sqrt(colSums(DECISION_MATRIX^2))
  norm_mat  <- sweep(DECISION_MATRIX, 2, col_norms, "/")
  weighted  <- sweep(norm_mat, 2, wj_ctq, "*")
  pis       <- apply(weighted, 2, max)
  nis       <- apply(weighted, 2, min)
  sp        <- sqrt(rowSums(sweep(weighted, 2, pis, "-")^2))
  sm        <- sqrt(rowSums(sweep(weighted, 2, nis, "-")^2))
  cc        <- sm / (sp + sm)
  winner    <- MANUFACTURERS[which.max(cc)]
  cat(sprintf("  TOPSIS: %s is Rank 1 (CC = %.4f) ✓\n", winner, max(cc)))
  
  cat("\n  Smoke test PASSED — pipeline is functional.\n")
  
}, error = function(e) {
  cat(sprintf("\n  Smoke test FAILED: %s\n", e$message))
  cat("  Check that all files are in the correct directory.\n")
})


# ── DONE ─────────────────────────────────────────────────────────────────────

cat("\n")
cat("══════════════════════════════════════════════════════════════\n")
cat("SETUP COMPLETE\n")
cat("══════════════════════════════════════════════════════════════\n\n")
cat("Next steps:\n")
cat("  Route 1 (hardcoded):  source('run_all.R')\n")
cat("  Route 2 (Excel):      source('run_from_excel.R')\n")
cat("  Dashboard:            shiny::runApp('../dashboard')\n\n")
