# =============================================================================
# 00_CONFIG.R — PROJECT CONFIGURATION & DATA INPUTS
# =============================================================================
# FDA Contract Manufacturer Selection Tool
#
# This file contains ALL raw data inputs hardcoded from the client workbook.
# In the next phase, these will be replaced with Excel imports.
# Every other module sources this file — no module contains hardcoded data.
#
# Data provenance: HOQ_and_TOPSIS_3.xlsx (corrected version)
# =============================================================================


# ── PROJECT PARAMETERS ───────────────────────────────────────────────────────

PROJECT <- list(
  name          = "FDA Contract Manufacturer Selection Tool",
  version       = "2.0",
  n_whats       = 25L,
  n_hows        = 35L,
  n_manufacturers = 3L,
  fda_total     = 38400L,
  n_quality_whats = 17L,
  n_time_whats    = 4L,
  n_cost_whats    = 4L
)


# ── SIMULATION PARAMETERS ────────────────────────────────────────────────────

SIM_PARAMS <- list(
  bootstrap_n        = 10000L,     # EA1: bootstrap resamples for rank stability
  monte_carlo_n      = 10000L,     # EA3: Dirichlet MC iterations
  sensitivity_levels = c(-0.50, -0.25, -0.10, 0.10, 0.25, 0.50),
  dirichlet_alpha    = c(2, 2, 2), # Balanced Dirichlet concentration
  random_seed        = 42L,
  ci_level           = 0.95        # Confidence interval level
)


# ── CTQ BASE CASE (from Excel Overview Tool) ─────────────────────────────────

CTQ_BASE <- list(Q = 0.20, T = 0.40, C = 0.40)

# CTQ scenario definitions for parametric sweep
CTQ_SCENARIOS <- data.frame(
  scenario_id   = 1:5,
  scenario_name = c("Risk Averse (Quality Dominant)",
                     "Quality Focus",
                     "Balanced",
                     "Cost Conscious (Base Case)",
                     "Risk Oblivious (Cost Dominant)"),
  Q = c(0.80, 0.60, 0.33, CTQ_BASE$Q, 0.05),
  T = c(0.10, 0.20, 0.33, CTQ_BASE$T, 0.05),
  C = c(0.10, 0.20, 0.34, CTQ_BASE$C, 0.90),
  stringsAsFactors = FALSE
)


# ── MANUFACTURER NAMES ───────────────────────────────────────────────────────

MANUFACTURERS <- c("GNE", "BI", "DSDM")


# ── FDA 483 CATEGORY COUNTS (Pivot sheet) ────────────────────────────────────
# 17 compliance categories from 38,400 inspection records.
# These map 1:1 to Quality WHATs (W01–W17).
# Order: descending by violation count (matches Pivot sheet).

FDA_CATEGORIES <- data.frame(
  what_id   = paste0("W", sprintf("%02d", 1:17)),
  category  = c("Laboratory controls and records",
                 "Quality system and QCU",
                 "Production and process controls",
                 "Equipment and maintenance",
                 "Records, reports, and documentation",
                 "Facilities, utilities, and environment",
                 "Materials, components, and container-closure control",
                 "Stability, expiration, and reserve samples",
                 "Personnel, training, and consultants",
                 "Computerized systems and data integrity",
                 "Packaging and labeling",
                 "Complaints and postmarket feedback",
                 "Warehousing, distribution, returns, and salvage",
                 "Adulterated drugs and devices",
                 "REMS / ETASU",
                 "Contamination and cross-contamination",
                 "503b; facility registration"),
  count     = c(5932L, 5763L, 5430L, 3366L, 3141L, 2536L, 2511L, 2418L,
                1830L, 1756L, 1235L, 1172L,  906L,  347L,   30L,   16L, 11L),
  stringsAsFactors = FALSE
)


# ── WHAT DEFINITIONS (all 25) ────────────────────────────────────────────────
# W01-W17: Quality (FDA data-driven importance)
# W18-W21: Delivery Reliability (equal weights within family)
# W22-W25: Cost-Effectiveness (equal weights within family)

WHAT_DEFS <- data.frame(
  what_id    = paste0("W", sprintf("%02d", 1:25)),
  ctq_group  = c(rep("Quality", 17), rep("Time", 4), rep("Cost", 4)),
  importance = c(
    # Quality: FDA count / 38400
    5932/38400, 5763/38400, 5430/38400, 3366/38400, 3141/38400,
    2536/38400, 2511/38400, 2418/38400, 1830/38400, 1756/38400,
    1235/38400, 1172/38400,  906/38400,  347/38400,   30/38400,
      16/38400,   11/38400,
    # Time: equal within family
    rep(0.25, 4),
    # Cost: equal within family
    rep(0.25, 4)
  ),
  stringsAsFactors = FALSE
)


# ── HOW DEFINITIONS (35 technical criteria) ──────────────────────────────────

HOW_DEFS <- data.frame(
  how_id      = paste0("H", sprintf("%02d", 1:35)),
  description = c(
    "ISO5 critical zone/unidirectional airflow",
    "HEPA tests/velocity mapping",
    "Zoning/dP/ACH/interlocks",
    "Environmental monitoring/trending",
    "Personnel training/gowning/monitoring",
    "Media fills (design/frequency/acceptance)",
    "Sterilizing filtration validation/integrity",
    "Sterilization validation (SIP/autoclave/dry heat)",
    "Endotoxin control/depyrogenation",
    "Container/closure prep/sterility/silicone control",
    "CCI testing/defect detection",
    "Time limits/holds (filtration/exposure)",
    "Disinfection efficacy/rotation/sporicide",
    "Particle monitoring (0.5um)/investigation",
    "Batch record/deviation/CAPA review",
    "Isolators (decontamination, glove ports, RTPs, +pressure)",
    "Business Continuity / 503B capacity activation",
    "Dual-sourcing/API risk diversification",
    "QMM adoption level",
    "Safety stock for select products",
    "Expedited release testing",
    "Incentives for manufacturing redundancy",
    "CSV/CSA and data integrity controls",
    "Stability program & reserve sample management",
    "Packaging/labeling line controls",
    "Storage & distribution controls",
    "REMS/ETASU implementation controls",
    "API/Raw Material Quality & Supplier Qualification",
    "Equipment Qualification & Maintenance",
    "Water System Qualification & Monitoring",
    "Cleaning Validation & Verification",
    "Analytical Method Validation & Testing",
    "Complaint Management & Adverse Event Reporting",
    "Quality Risk Management",
    "Regulatory Compliance & Inspection Readiness"
  ),
  difficulty  = c(5L, 4L, 3L, 3L, 3L, 4L, 4L, 5L, 3L, 3L,
                  3L, 2L, 2L, 2L, 2L, 5L, 3L, 4L, 3L, 2L,
                  3L, 3L, 5L, 4L, 4L, 4L, 2L, 4L, 3L, 4L,
                  3L, 4L, 2L, 3L, 3L),
  stringsAsFactors = FALSE
)


# ── RELATIONSHIP MATRIX (25 WHATs × 35 HOWs) ────────────────────────────────
# Scale: 9 = Strong, 3 = Moderate, 1 = Weak, 0 = None
# Rows = W01–W25, Columns = H01–H35

REL_MATRIX <- matrix(c(
  3, 9, 1, 9, 1, 9, 3, 3, 9, 3, 3, 3, 3, 9, 9, 1, 0, 0, 9, 0, 9, 0, 9, 9, 3, 3, 0, 9, 3, 9, 3, 9, 3, 3, 3,
  9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 3, 3, 9, 3, 9, 3, 9, 9, 9, 9, 9, 9, 9, 3, 9, 9, 9, 9, 9,
  9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 3, 3, 9, 3, 9, 3, 9, 9, 9, 9, 3, 3, 9, 9, 9, 3, 1, 9, 3,
  3, 9, 9, 3, 3, 3, 3, 9, 3, 3, 3, 3, 9, 3, 3, 9, 1, 1, 3, 1, 3, 3, 9, 3, 9, 3, 1, 0, 9, 3, 3, 1, 0, 3, 3,
  1, 1, 3, 3, 1, 3, 1, 1, 1, 1, 1, 3, 1, 1, 9, 1, 1, 1, 9, 1, 3, 1, 9, 9, 9, 9, 9, 1, 1, 1, 1, 3, 9, 3, 9,
  9, 9, 9, 9, 3, 3, 3, 9, 9, 3, 3, 3, 9, 9, 3, 9, 1, 1, 3, 1, 1, 1, 3, 3, 3, 9, 1, 0, 3, 9, 3, 1, 0, 3, 3,
  1, 1, 1, 3, 1, 9, 9, 9, 9, 9, 9, 9, 3, 3, 3, 3, 1, 9, 3, 9, 3, 3, 3, 9, 9, 3, 3, 9, 1, 1, 3, 9, 1, 3, 1,
  0, 0, 0, 1, 0, 1, 1, 1, 1, 3, 3, 1, 1, 1, 3, 1, 1, 1, 3, 3, 3, 1, 3, 9, 3, 9, 3, 3, 1, 1, 0, 9, 1, 3, 3,
  1, 1, 1, 3, 9, 9, 1, 1, 1, 1, 1, 1, 9, 3, 9, 9, 1, 1, 9, 1, 1, 1, 3, 1, 3, 1, 1, 0, 1, 0, 1, 3, 3, 3, 3,
  1, 1, 3, 3, 1, 1, 1, 1, 1, 1, 1, 3, 1, 3, 9, 1, 1, 1, 9, 1, 3, 1, 9, 3, 9, 3, 3, 1, 1, 1, 1, 3, 3, 3, 9,
  0, 0, 0, 0, 0, 0, 0, 0, 0, 9, 9, 0, 0, 0, 3, 0, 0, 0, 1, 1, 1, 0, 3, 3, 9, 9, 9, 0, 1, 0, 3, 3, 1, 1, 3,
  1, 1, 1, 3, 1, 3, 1, 1, 1, 3, 3, 1, 1, 1, 9, 1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 1, 0, 1, 3, 9, 3, 3,
  0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 3, 0, 3, 3, 3, 9, 1, 3, 1, 3, 3, 9, 3, 1, 0, 0, 1, 1, 3, 3, 3,
  9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 3, 3, 3, 3, 3, 3, 9, 9, 9, 9, 9, 9, 3, 9, 9, 9, 3, 9, 3,
  0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 3, 0, 1, 1, 3, 1, 1, 1, 1, 1, 1, 3, 9, 0, 0, 0, 0, 1, 9, 3, 3,
  9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 1, 1, 3, 1, 3, 1, 9, 9, 9, 9, 3, 3, 3, 9, 9, 9, 1, 9, 3,
  1, 1, 3, 3, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 9, 1, 9, 9, 9, 9, 1, 9, 9, 3, 3, 3, 9, 1, 1, 1, 1, 1, 1, 3, 9,
  1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 9, 9, 3, 9, 9, 9, 1, 1, 1, 9, 1, 3, 1, 1, 1, 3, 1, 3, 1,
  9, 9, 9, 9, 3, 9, 9, 9, 3, 3, 3, 3, 9, 9, 3, 9, 9, 9, 3, 3, 9, 9, 9, 9, 9, 9, 3, 3, 9, 9, 3, 3, 0, 3, 3,
  1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 1, 3, 1, 1, 1, 1, 9, 9, 3, 9, 9, 9, 1, 1, 1, 3, 1, 1, 3, 1, 1, 3, 3, 3, 1,
  3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 9, 3, 3, 3, 9, 3, 1, 1, 3, 3, 3, 3, 1, 3, 1,
  1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 3, 1, 3, 1, 1, 1, 3, 3, 3, 3, 3, 3, 1, 1, 3, 3, 1, 3, 3, 1, 3, 1, 1, 3, 1,
  9, 9, 9, 9, 3, 9, 9, 9, 3, 3, 3, 3, 9, 9, 1, 9, 3, 3, 1, 1, 3, 1, 9, 3, 9, 3, 1, 3, 9, 9, 3, 9, 1, 1, 3,
  3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 9, 3, 3, 3, 3, 3, 3, 3, 9, 3, 3, 3, 9, 9, 1, 3, 3, 3, 3, 1, 1, 3, 1,
  9, 9, 9, 9, 3, 9, 9, 9, 3, 3, 3, 3, 9, 9, 3, 9, 3, 3, 3, 3, 9, 3, 9, 9, 9, 9, 3, 3, 9, 3, 3, 3, 1, 3, 1
), nrow = 25, ncol = 35, byrow = TRUE)

rownames(REL_MATRIX) <- WHAT_DEFS$what_id
colnames(REL_MATRIX) <- HOW_DEFS$how_id


# ── ROOF CORRELATION MATRIX (35 × 35) ────────────────────────────────────────
# Scale: +2 Strong positive, +1 Positive, 0 None, -1 Negative, -2 Strong negative
# Diagonal = 0 (self-correlation excluded)

ROOF_MATRIX <- matrix(c(
  0, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 0, 2, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 1, 1, 2, 1, 1, 0, 1, 1,
  2, 0, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1,
  2, 2, 0, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 0, 2, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1,
  2, 2, 2, 0, 2, 2, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 0, 0, 2, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 2, 2, 1, 2, 1,
  1, 1, 1, 2, 0, 2, 1, 1, 1, 1, 1, 1, 2, 1, 2, 2, 0, 0, 2, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 0, 2, 1, 1, 2, 1,
  1, 1, 1, 2, 2, 0,-1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1,
  1, 1, 1, 1, 1,-1, 0,-2, 1, 1, 1, 2, 1, 1, 0, 1,-1,-1, 0,-1, 0,-1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0,
  1, 1, 1, 1, 1, 0,-2, 0, 2, 1, 1, 1, 1, 1, 0, 1,-1,-1, 0,-1, 0,-1, 0, 1, 1, 0, 0, 1, 1, 2, 1, 1, 0, 1, 0,
  1, 1, 1, 1, 1, 0, 1, 2, 0, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 1, 2, 1, 1, 0, 1, 0,
  1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 2, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 2, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0,
  1, 1, 1, 1, 1, 0, 1, 1, 1, 2, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 2, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0,
  1, 1, 1, 1, 1, 0, 2, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0,
  2, 1, 2, 2, 2, 0, 1, 1, 1, 1, 1, 1, 0, 2, 1, 2, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 2, 1, 0, 1, 1,
  2, 2, 2, 2, 1, 0, 1, 1, 1, 1, 1, 1, 2, 0, 1, 2, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1,
  0, 0, 0, 1, 2, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 2, 1, 2, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2,
  2, 1, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 2, 2, 0, 0,-1,-1, 1,-1, 0,-1, 1, 1, 1, 1, 0, 1, 1, 2, 2, 1, 0, 1, 1,
  0, 0, 0, 0, 0, 0,-1,-1, 0, 0, 0, 0, 0, 0, 1,-1, 0, 2, 1, 2, 1, 2, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 1, 1,
  0, 0, 0, 0, 0, 0,-1,-1, 0, 0, 0, 0, 0, 0, 1,-1, 2, 0, 1, 2, 1, 2, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 1, 1, 1,
  1, 1, 1, 2, 2, 1, 0, 0, 0, 0, 0, 1, 1, 1, 2, 1, 1, 1, 0, 1, 2, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2,
  0, 0, 0, 0, 0, 0,-1,-1, 0, 0, 0, 0, 0, 0, 1,-1, 2, 2, 1, 0, 1, 2, 0, 1, 0, 2, 0, 1, 0, 0, 0, 0, 1, 1, 1,
  0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 2, 0, 1, 1, 2, 1, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 2, 1, 1, 1,
  0, 0, 0, 0, 0, 0,-1,-1, 0, 0, 0, 0, 0, 0, 1,-1, 2, 2, 1, 2, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 0, 0, 1, 1, 1,
  1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 2, 1, 0, 0, 2, 0, 1, 0, 0, 1, 2, 1, 1, 1, 2, 1, 1, 2, 1, 2, 2,
  1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0, 2, 1, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 2, 1, 1, 1,
  1, 1, 1, 1, 1, 0, 1, 1, 0, 2, 2, 1, 1, 1, 1, 1, 0, 0, 1, 0, 1, 0, 2, 1, 0, 2, 1, 1, 1, 0, 1, 1, 1, 1, 1,
  1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 2, 0, 1, 1, 1, 2, 0, 1, 1, 0, 0, 1, 0, 1, 1, 2,
  0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1,
  1, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 2, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 2, 1, 1, 1,
  1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1, 2, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1, 2,
  2, 1, 1, 1, 0, 0, 1, 2, 2, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 0, 1, 1, 0, 1, 2, 0, 1, 1,
  1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 0, 0, 1, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1,
  1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0, 1, 0, 2, 0, 2, 2, 1, 0, 0, 2, 1, 2, 1, 0, 1, 1, 1,
  0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1,
  1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2,
  1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 2, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 2, 0
), nrow = 35, ncol = 35, byrow = TRUE)

rownames(ROOF_MATRIX) <- HOW_DEFS$how_id
colnames(ROOF_MATRIX) <- HOW_DEFS$how_id


# ── RAW DECISION MATRIX (3 manufacturers × 35 criteria) ──────────────────────
# Archetype-aligned rubric scores (5 = excellent, 1 = poor)
# GNE  = Premium Quality (high Q scores, low T/C scores)
# BI   = Balanced (moderate across all dimensions)
# DSDM = Fast & Affordable (high T/C scores, low Q scores)
#
# Scores assigned by criterion CTQ composition:
#   Strong Quality HOWs (Q≥55%):  GNE=5  BI=3  DSDM=1
#   Moderate Quality HOWs:        GNE=4  BI=3  DSDM=2
#   Time-dominant HOWs (T≥44%):   GNE=1  BI=3  DSDM=5
#   Cost-dominant HOWs (C≥39%):   GNE=2  BI=3  DSDM=4
#   Mixed HOWs:                   GNE=3  BI=4  DSDM=3

DECISION_MATRIX <- matrix(c(
  # GNE (Premium Quality)
  2, 3, 2, 3, 4, 3, 2, 3, 5, 4, 4, 4, 2, 3, 5, 2, 1, 1, 4, 1, 1, 1, 4, 4, 2, 3, 5, 4, 2, 3, 4, 4, 5, 4, 5,
  # BI (Balanced)
  3, 4, 3, 4, 3, 4, 3, 4, 3, 3, 3, 3, 3, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 3, 3, 3, 4, 3, 3, 3, 3, 3,
  # DSDM (Fast & Affordable)
  4, 3, 4, 3, 2, 3, 4, 3, 1, 2, 2, 2, 4, 3, 1, 4, 5, 5, 2, 5, 5, 5, 2, 2, 4, 3, 1, 2, 4, 3, 2, 2, 1, 2, 1
), nrow = 3, ncol = 35, byrow = TRUE)

rownames(DECISION_MATRIX) <- MANUFACTURERS
colnames(DECISION_MATRIX) <- HOW_DEFS$how_id



# ── CTQ COMPOSITION PER HOW CRITERION ────────────────────────────────────────
# Each HOW criterion has a fractional Q/T/C composition based on which WHATs
# feed into it through the relationship matrix. Used for post-HoQ CTQ scaling.

.fda_imp <- FDA_CATEGORIES$count / sum(FDA_CATEGORIES$count)
CTQ_COMPOSITION <- data.frame(how_id = HOW_DEFS$how_id, stringsAsFactors = FALSE)
CTQ_COMPOSITION$q_frac <- 0
CTQ_COMPOSITION$t_frac <- 0
CTQ_COMPOSITION$c_frac <- 0

for (j in 1:PROJECT$n_hows) {
  q_raw <- sum(.fda_imp * REL_MATRIX[1:17, j])
  t_raw <- sum(0.25 * REL_MATRIX[18:21, j])
  c_raw <- sum(0.25 * REL_MATRIX[22:25, j])
  total <- q_raw + t_raw + c_raw
  if (total > 0) {
    CTQ_COMPOSITION$q_frac[j] <- q_raw / total
    CTQ_COMPOSITION$t_frac[j] <- t_raw / total
    CTQ_COMPOSITION$c_frac[j] <- c_raw / total
  }
}


# ── POST-HOQ CTQ SCALING FUNCTION ────────────────────────────────────────────
# Applies CTQ risk appetite AFTER HoQ weights are computed, not before.
# This prevents the HoQ pipeline from dampening the CTQ signal.
#
# Pipeline: Base WHATs → HoQ → base_wj → CTQ scaling → final_wj → TOPSIS
#
# final_wj[j] = base_wj[j] × (Q × q_frac[j] + T × t_frac[j] + C × c_frac[j])
# then renormalize so sum(final_wj) = 1

apply_ctq_scaling <- function(base_wj, Q, T_val, C_val) {
  ctq_mult <- Q * CTQ_COMPOSITION$q_frac +
              T_val * CTQ_COMPOSITION$t_frac +
              C_val * CTQ_COMPOSITION$c_frac
  wj_scaled <- base_wj * ctq_mult
  wj_scaled / sum(wj_scaled)
}


# ── MODEL ASSUMPTIONS (for documentation output) ─────────────────────────────

ASSUMPTIONS <- list(
  data_representativeness = "38,400 FDA 483 records represent the compliance risk landscape for sterile injectable manufacturing.",
  quality_weights_method  = "Quality WHATs (W01-W17) derive importance from FDA violation frequency. Time and Cost WHATs use equal weights within family.",
  ctq_scaling_method      = "CTQ ratio applied as post-HoQ scaling on criterion weights, preserving HoQ technical priority structure while enabling CTQ-driven rank differentiation.",
  ctq_independence        = "Quality, Time, and Cost are treated as independent dimensions with no interaction effects modeled.",
  criteria_type           = "All 35 HOW criteria are benefit-type (higher score = better). No cost-type criteria requiring inverse normalization.",
  scoring_basis           = "Manufacturer scores follow archetype design: GNE=premium quality, BI=balanced, DSDM=fast/affordable.",
  missing_data            = "Relationship matrix (25x35) and decision matrix (3x35) are fully populated. No imputation required.",
  roof_scope              = "Roof correlation matrix models HOW-HOW interactions only. WHAT-WHAT correlations are not modeled.",
  dirichlet_justification = "Dirichlet distribution for CTQ Monte Carlo: Q+T+C must sum to 1 (compositional constraint)."
)


cat("00_config.R loaded successfully.\n")
cat(sprintf("  %d WHATs | %d HOWs | %d manufacturers | %d FDA records\n",
            PROJECT$n_whats, PROJECT$n_hows, PROJECT$n_manufacturers, PROJECT$fda_total))
