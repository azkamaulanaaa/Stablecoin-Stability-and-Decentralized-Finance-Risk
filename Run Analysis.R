# Run from the repository root: Rscript "Run Analysis.R"
stopifnot(getRversion() >= "4.2.0", file.exists("Data/Source Register.csv"))
for (folder in c("Data/Processed", "Results/Tables", "Results/Figures")) dir.create(folder, recursive = TRUE, showWarnings = FALSE)

# ---- 1. Shared Functions ----
# Shared analysis functions (base R only)
read_data <- function(path) read.csv(path, check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("", "NA"), fileEncoding = "UTF-8")
write_data <- function(x, path) { dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE); write.csv(x, path, row.names = FALSE, na = "NA", fileEncoding = "UTF-8") }
assert_columns <- function(d, cols) stopifnot(all(cols %in% names(d)))

# ---- 2. 01 Validate Sources ----
# Verify local raw data and source keys. No network requests.
sources <- read_data("Data/Source Register.csv")
assert_columns(sources, c("Source ID", "URL"))
stopifnot(!anyDuplicated(sources[["Source ID"]]), all(nzchar(sources[["Source ID"]])), all(grepl("^https?://", sources$URL)))
files <- list.files("Data/Raw", pattern = "[.]csv$", full.names = TRUE)
checks <- lapply(files, function(p) {
  d <- read_data(p); stopifnot(nrow(d) > 0, !anyDuplicated(d))
  if ("source id" %in% names(d)) stopifnot(all(!is.na(d[["source id"]]) & d[["source id"]] %in% sources[["Source ID"]]))
  data.frame(file = basename(p), rows = nrow(d), columns = ncol(d), missing_cells = sum(is.na(d)), md5 = unname(tools::md5sum(p)))
})
write_data(do.call(rbind, checks), "Results/Tables/Data Audit.csv")

# ---- 3. 02 Data Cleaning ----
# Preserve the original extracts. No imputation or fabricated observations.
files <- list.files("Data/Raw", pattern = "[.]csv$", full.names = TRUE)
for (p in files) {
  d <- read_data(p)
  if ("month" %in% names(d)) { stopifnot(!anyNA(as.Date(paste0(d$month,"-01")))); d <- d[order(d$month),,drop=FALSE] }
  write_data(d, file.path("Data/Processed",basename(p)))
}

# ---- 4. 03 Main Analysis ----
d <- read.csv("Data/Processed/StressScenarios.csv",check.names=FALSE); stopifnot(all(d[["assumed peg price"]]>=0),all(d[["assumed exposure usd"]]>=0)); d$loss_usd <- d[["assumed exposure usd"]]*(1-d[["assumed peg price"]]); write.csv(d,"Results/Tables/Hypothetical Stress Results.csv",row.names=FALSE)
png("Results/Figures/Hypothetical Stress.png",width=1200,height=800,res=140); barplot(d$loss_usd/1000,names.arg=d$scenario,col="#126782",ylab="Hypothetical loss (USD thousands)",main="Illustrative fixed-exposure scenarios"); dev.off()

h <- read_data("Data/Processed/HistoricalEventEvidence.csv")
a <- h[h$metric=="market capitalization March 1", c("asset","value")]; names(a)[2]<-"starting_usd_billion"
b <- h[h$metric=="market capitalization change March 1 to April 1",c("asset","value")]; names(b)[2]<-"change_usd_billion"
m <- merge(a,b,by="asset"); m$change_percent <- 100*m$change_usd_billion/m$starting_usd_billion
write_data(m,"Results/Tables/Historical Capitalization Changes.csv")

# ---- 5. 04 Robustness Checks ----
d <- read_data("Data/Processed/StressScenarios.csv")
for (size in c(100000,1000000,10000000)) {
  z <- data.frame(exposure_usd=size,scenario=d$scenario,peg_price=d[["assumed peg price"]],loss_usd=size*(1-d[["assumed peg price"]]),status="Hypothetical")
  if (size==100000) out <- z else out <- rbind(out,z)
}
write_data(out,"Results/Tables/Stress Exposure Sensitivity.csv")

writeLines(capture.output(sessionInfo()), "Results/R Session Information.txt")
message("Analysis completed successfully.")
