# ZIPPTO | NIGHT OWL ANALYSIS
## Late-Night Orders: Profitability & Performance

# M4 – Experiment Readout

## 1. Experiment Group Comparison

| Metric | Control | Free Delivery |
|---|---:|---:|
| Assigned Users | 20,902 | 21,098 |
| Conversion Rate | 89.46% | 89.50% |
| Orders per Assigned User | 4.071 | 4.201 |
| Average Order Value | ₹560.75 | ₹563.12 |
| Variable CM per Assigned User | ₹371.84 | ₹364.37 |

## 2. Statistical Significance

| Metric | P-value | Conclusion |
|---|---:|---|
| Conversion | 0.9035 | Not significant |
| Order Frequency | 0.000115 | Significant |
| AOV | 0.1691 | Not significant |
| Variable CM per Assigned User | 0.0204 | Significant |

## 3. Business Interpretation

Free delivery was associated with approximately 3.19% higher order frequency per assigned user.

However, conversion and AOV did not show statistically significant differences.

The free-delivery group generated ₹7.47 lower variable contribution margin per assigned user than the control group. This difference was statistically significant.

Variable contribution margin excludes fixed night-store costs.

## 4. Novelty Effect Analysis

Weekly orders per assigned user were higher in the free-delivery group in seven out of eight observed weeks.

The lift was highest in the first week at 6.12%, generally declined during the following weeks, fluctuated between 2.04% and 4.73%, and became slightly negative (-0.45%) in the final observed week.

This pattern suggests that the initial response to free delivery may weaken over time. However, it should be treated as indicative rather than conclusive because weekly statistical significance was not tested and the final week may be incomplete.

## 5. Experiment Conclusion

Free delivery increased order frequency but did not produce a statistically significant improvement in conversion or AOV. It was also associated with lower variable contribution margin per assigned user.

The results suggest that increasing order frequency alone may not justify offering free delivery. Profitability should be considered before making a broader rollout decision.





# M1 – Data Quality & Cleaning

## 1. Dataset Overview

- Raw dataset: 340,249 rows
- Final cleaned dataset: 335,647 rows
- Total rows removed: 4,602

## 2. Data Quality Issues and Fixes

| Issue | Rows Affected | Cleaning Action |
|---|---:|---|
| Exact duplicate rows | 1,133 | Removed exact duplicates |
| Repeated order IDs after exact duplicate removal | 2,569 excess rows | Kept the first record after checking critical business columns |
| Test orders | 900 | Removed test orders |
| Inconsistent city spellings | Count to be verified | Standardized city names |
| UTC timestamps | 102,224 | Converted UTC timestamps to IST |
| Missing timestamps after conversion | 0 | No additional action required |

## 3. Final Cleaning Results

- Raw rows: 340,249
- Exact duplicate rows removed: 1,133
- Excess duplicate order-ID rows removed: 2,569
- Test orders removed: 900
- Final cleaned rows: 335,647

## 4. Additional Cleaning Decisions

- Standardized city names to Bengaluru, Mumbai, Gurugram and Hyderabad.
- Retained missing promo codes because they do not prevent order analysis.
- Retained missing delivery-time values for cancelled and refunded orders where delivery time was not applicable.
- Kept refund records separately as negative transactions for relevant refund analysis.

## 5. Data Quality Conclusion

The cleaning process removed duplicate records and test orders, standardized city names, and converted UTC timestamps to IST. The final dataset contains 335,647 rows and was used for the subsequent business analysis.



# M2 – Unit Economics & Night Profitability

## 1. Contribution Margin Formula

Net Revenue = 22% × (GMV − Discount) + Delivery Fee

Contribution Margin = Net Revenue − Rider Cost − Packaging Cost − Night Store Cost

- Gross margin on goods: 22%
- Packaging cost: ₹7 per delivered order
- Night store cost: ₹2,300 per night-enabled store per night
- Night-enabled stores: 16
- Night store costs are included even on nights with zero orders.

## 2. Day vs Night Profitability

| Metric | Day | Night |
|---|---:|---:|
| Delivered Orders | 144,383 | 29,343 |
| Net Revenue | ₹2,00,67,264.76 | ₹33,36,581.57 |
| Rider Cost | ₹50,26,270 | ₹17,01,894 |
| Packaging Cost | ₹10,10,681 | ₹2,05,401 |
| Night Store Cost | ₹0 | ₹20,97,600 |
| Total Contribution Margin | ₹1,40,30,313.76 | -₹6,68,313.43 |
| Contribution Margin per Order | ₹97.17 | -₹22.78 |

## 3. City-wise Night Contribution Margin

| City | Night Orders | CM per Order |
|---|---:|---:|
| Bengaluru | 10,070 | -₹2.68 |
| Gurugram | 5,239 | -₹52.41 |
| Hyderabad | 5,061 | -₹53.96 |
| Mumbai | 8,973 | -₹10.43 |

Hyderabad has the most negative night contribution margin per order at -₹53.96.

## 4. Night Store Fixed Cost

There were 16 night-enabled stores operating across 56 nights.

Total fixed night store cost:

16 × 56 × ₹2,300 = ₹20,97,600

This cost includes store-nights with zero orders.

## 5. Key Business Insight

Night deliveries achieved better delivery performance, but night operations were not profitable after including rider, packaging and fixed night-store costs.

Day operations generated a positive contribution margin of ₹97.17 per order, while night operations generated a negative contribution margin of ₹22.78 per order.

## 6. Business Recommendation

Management should investigate ways to improve night order economics, particularly in Hyderabad and Gurugram. Any decision to expand or continue night operations should consider order density, rider costs and fixed store expenses.


# M3 – Answers to the 12 Business Questions

| Q.No. | Business Question | Answer |
|---|---|---|
| Q1 | How many delivered orders were recorded after cleaning? | 316,981 delivered orders |
| Q2 | What was net GMV by city since launch? | Bengaluru: ₹3,21,19,888.75; Mumbai: ₹2,91,61,024.59; Gurugram: ₹1,70,13,914.02; Hyderabad: ₹1,68,12,980.80 |
| Q3 | What share of delivered orders occurred at night since launch? | 29,343 night orders out of 173,726 delivered orders (16.89%) |
| Q4 | What was the average order value during day and night? | Day: ₹575.30; Night: ₹475.08 |
| Q5 | How did on-time delivery performance compare? | Day: 66.58%; Night: 80.31% |
| Q6 | What was contribution margin per order during day and night? | Day: ₹97.17; Night: -₹22.78 |
| Q7 | Which city had the most negative night contribution margin per order? | Hyderabad: -₹53.96 per order |
| Q8 | What was the night customer repeat rate? | 85.72% |
| Q9 | What percentage of delivered GMV was refunded? | Day: 1.66%; Night: 3.71% |
| Q10 | How many exact duplicate rows were removed? | 1,133 exact duplicate rows; additionally, 2,569 excess duplicate order-ID rows were removed |
| Q11 | How many raw orders had UTC-stamped timestamps? | 102,224 rows |
| Q12 | How did night orders per assigned user compare between experiment groups? | Control: 0.6501; Free delivery: 0.7467; Lift: 14.85% |

## Query Reference

The SQL analysis for these business questions is maintained in:

`sql/02_business_questions.sql`

The unit economics calculations are maintained in:

`sql/03_unit_economics.sql`

The corresponding exported results are available in the `reports` folder.



# M7 – AI Judgment

## 1. Where AI Helped

AI assisted with:
- Structuring the data-cleaning workflow.
- Writing and explaining Python and SQL queries.
- Calculating business metrics such as AOV, contribution margin, repeat rate and delivery performance.
- Interpreting experiment results, confidence intervals and p-values.
- Organizing findings into business insights and recommendations.

## 2. How AI-Generated Results Were Checked

AI-generated code and calculations were checked by:
- Comparing Python outputs with SQL query results.
- Checking raw and cleaned dataset row counts.
- Verifying business formulas against the provided cost assumptions.
- Rechecking experiment group sizes and order counts.
- Reviewing dashboard values against exported CSV results.

## 3. One Instance Where AI Was Wrong

During the analysis, an initial experiment margin comparison used an assumed allocation of fixed night-store costs between experiment groups based on assigned-user share.

This allocation was not a reliable causal comparison because fixed store costs were not directly attributable to individual experiment groups.

The analysis was corrected to compare variable contribution margin per assigned user separately and clearly disclose that fixed night-store costs were excluded.

## 4. Human Judgment

AI was used as an analytical assistant, not as the final decision-maker. Business assumptions, calculations, data quality decisions and recommendations were reviewed before being included in the final analysis.
