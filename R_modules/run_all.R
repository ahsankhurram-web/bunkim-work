# =============================================================================
# RUN_ALL.R — MASTER PIPELINE EXECUTION
# =============================================================================
# Runs the complete pipeline: Config → Computation → Export → Visualizations
# Estimated runtime: 3-8 minutes (bootstrap + Monte Carlo)
# =============================================================================

cat("\n")
cat(strrep("=", 72), "\n")
cat("  FDA CONTRACT MANUFACTURER SELECTION TOOL\n")
cat("  Complete Analysis Pipeline\n")
cat(strrep("=", 72), "\n\n")

t_start <- Sys.time()

# The chain: 11 → 10 → 09 → (08,07,06,05,04) → 03 → 02 → 01 → 00
source("11_visualizations.R")

elapsed <- as.numeric(difftime(Sys.time(), t_start, units = "mins"))

cat("\n")
cat(strrep("=", 72), "\n")
cat("  PIPELINE COMPLETE\n")
cat(strrep("=", 72), "\n\n")
cat(sprintf("  Total time: %.1f minutes\n", elapsed))
cat("  Outputs:\n")
cat("    ../outputs/FDA_MCDM_Results.xlsx  (15 sheets)\n")
cat("    ../outputs/charts/                (10 charts)\n\n")

# Key results summary
winner <- BASE_TOPSIS$manufacturer[BASE_TOPSIS$topsis_rank == 1]
cat(sprintf("  Recommended: %s (CC = %.4f)\n", winner, BASE_TOPSIS$cc[BASE_TOPSIS$topsis_rank == 1]))
cat(sprintf("  EA1: %s holds Rank 1 in %.1f%% of bootstrap resamples\n",
            BOOTSTRAP_RESULTS$how_id[which.min(BOOTSTRAP_RESULTS$mean_rank)],
            max(BOOTSTRAP_RESULTS$pct_rank1)))
cat(sprintf("  EA2: CC spread improvement = %+.1f%%\n", BENCHMARK$spread_improvement_pct))
mc_rf <- MC_SUMMARY$rank_freq
cat(sprintf("  EA3: %s holds Rank 1 in %.1f%% of %s MC scenarios\n\n",
            mc_rf$manufacturer[which.max(mc_rf$pct_rank1)],
            max(mc_rf$pct_rank1),
            format(SIM_PARAMS$monte_carlo_n, big.mark = ",")))
