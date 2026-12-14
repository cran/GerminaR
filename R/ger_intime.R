#' Cumulative sum of germination by period of time for line graphic
#' 
#' @description This function makes a data table with the cumulative sum of values of germination by days.
#' @details Need a summary by factor before use it with function SummaryBy.
#' @param Factor Factor which will be graph in time
#' @param SeedN Name of the column with the seed numbers
#' @param evalName Prefix of the evaluation variable
#' @param method Type of cumulative germination. "percentage" or "relative" 
#' @param cumulative Type of data collection: `FALSE` if the evaluations are
#'   counts per period, `TRUE` if they are already cumulative counts.
#' @param data Data with the germination evaluation process
#' @return Data frame with the germination by period
#' @importFrom stats sd
#' @import dplyr
#' @import tidyr
#' @export
#' 
#' @examples
#' 
#' \dontrun{
#' 
#' library(GerminaR)
#' data <- prosopis
#' grt <- ger_intime(Factor = "temp"
#'                   , SeedN = "seeds"
#'                   , evalName = "D"
#'                   , method = "rel"
#'                   , data = data)
#'                    
#' head(grt, 10)
#'  
#' fplot(data = grt
#'       , type = "line"
#'       , x = "evaluation"
#'       , y = "mean"
#'       , groups = "temp"
#'       , sig = NULL) 
#'       
#' }
#'       

ger_intime <- function(Factor
                       , SeedN
                       , evalName
                       , method = "percentage"
                       , cumulative = FALSE
                       , data
                       ){
    
   n <- std <- r <- germination <- evaluation <- where <- NULL  
   
# arguments ---------------------------------------------------------------
   
   method <- match.arg(method, c("percentage", "relative"))

   evf <- data %>% select(!starts_with({{evalName}})) 
   evd <- data %>% 
     select(starts_with({{evalName}})) %>% 
     mutate(across(everything(), ~ as.numeric(.)))
   sdn <- as.numeric(data[[SeedN]])
   
   if (isTRUE(cumulative)) {
     
     # cumulative counts -> counts per period
     evm <- as.matrix(evd)
     evd[] <- cbind(evm[, 1], evm[, -1, drop = FALSE] - evm[, -ncol(evm), drop = FALSE])
     
   }
   
   if (any(evd < 0, na.rm = TRUE)) {
     warning("Negative values in the germination count. Please check your data")
   }
   
# Cumulative --------------------------------------------------------------
# -------------------------------------------------------------------------
   
   grs <- rowSums(evd, na.rm = TRUE)
   cal <- apply(cbind(evd), 1, cumsum )
   
   if (method == "percentage") {
     
     temp <- t(cal) * 100 / sdn
     acum <- cbind(evf, temp)
     
   } else if (method == "relative") {
     
     temp <- t(cal) * 100 / grs
     acum <- cbind(evf, temp)
     
   }  
   
# in-time -----------------------------------------------------------------
# -------------------------------------------------------------------------
   
   git <- acum %>% 
      pivot_longer(names(evd)
                  , names_to = "evaluation"
                  , values_to = "germination"
                  , values_drop_na = TRUE
                  ) %>% 
      group_by(.data[[Factor]], evaluation) %>% 
      summarise(mean = mean(germination, na.rm = TRUE)
               , r = dplyr::n()
               , std = sd(germination)
               , min = min(germination)
               , max = max(germination)
               ) %>% 
      ungroup() %>% 
      mutate(ste = std/sqrt(r)) %>%
      mutate(evaluation = gsub("\\D", "", evaluation)) %>% 
      mutate(across(evaluation, ~ as.numeric(.))) %>% 
      arrange(evaluation) %>% 
      mutate(across( {{Factor}},  ~ as.factor(.))) 

# result ------------------------------------------------------------------
   
   git

}
