
# Olist E-commerce FP&A Analysis

An end-to-end e-commerce financial and business analysis project using MySQL and Microsoft Excel.

## Project Overview

This project analyses the Olist Brazilian e-commerce dataset to understand business performance, identify revenue trends, evaluate customer and seller behaviour, and build a financial forecast.

The objective was to use SQL to extract meaningful business insights and Excel to convert historical performance into a forward-looking financial model.

All monetary values are presented in BRL (Brazilian Real).

## Tools & Technologies

- **MySQL Workbench:** Data cleaning, validation, joins, aggregations, business analysis and views.
- **Microsoft Excel:** Revenue forecasting, financial modelling, scenario analysis and dashboard creation.

## Project Structure

```text
olist-ecommerce-fpa-analysis/
│
├── SQL/
│   └── business_analysis_queries.sql
│
├── Excel/
│   └── Olist_FPA_Financial_Model.xlsx
│
├── Documentation/
│   ├── SQL_Business_Insights.pdf
│   └── dashboard_screenshot.png
│
├── README.md
└── .gitignore
```

## SQL Analysis

SQL was used to explore the dataset and answer business questions across different areas:

- Revenue and monthly growth analysis
- Average Order Value (AOV)
- Product category performance
- Customer acquisition and repeat purchasing
- Geographic sales distribution
- Payment method analysis
- Order status and cancellations
- Delivery performance
- Seller performance and concentration
- Customer reviews and satisfaction
- Estimated profitability scenarios

## Key Business Findings

| Metric | Result |
|---|---:|
| Delivered item revenue | BRL 13,221,498.11 |
| Delivered orders | 96,478 |
| Revenue growth (Jan–Aug 2018 vs Jan–Aug 2017) | 141.13% |
| Order volume growth | 139.94% |
| AOV growth | 0.49% |
| Repeat customer share | 3.03% |
| Late delivery rate | 8.11% |
| Top 3 category revenue share | 25.89% |
| São Paulo seller revenue share | 64.36% |

## Financial Modelling in Excel

An Excel-based financial model was developed using historical monthly revenue and order data.

The model includes:

- Historical revenue and AOV analysis
- 12-month revenue forecast
- Monthly order growth assumptions
- Monthly AOV growth assumptions
- Optimistic, base and conservative profitability scenarios
- Financial dashboard with key performance indicators and charts

### Forecast Assumptions

| Assumption | Value |
|---|---:|
| Monthly order growth | 1.00% |
| Monthly AOV growth | 0.20% |
| Optimistic COGS | 65% |
| Base COGS | 70% |
| Conservative COGS | 75% |

The profitability scenarios use assumed COGS ratios because actual product costs are not available in the dataset. These are estimates, not reported accounting profits.

## Key Business Takeaways

- Revenue growth was primarily driven by an increase in order volume, while AOV remained relatively stable.
- The low repeat-customer share indicates a potential customer retention opportunity.
- A small group of product categories contributes a meaningful share of revenue.
- Late deliveries are associated with lower customer review scores.
- Seller revenue is concentrated in São Paulo, making geographic concentration worth monitoring.

## Dataset

The project uses the public Olist Brazilian e-commerce dataset, containing information about orders, customers, products, payments, sellers, reviews and delivery.

Raw dataset files are not included in this repository.

## Project Limitations

- The dataset represents historical marketplace transactions, not audited financial statements.
- Actual product COGS and operating expenses are unavailable.
- Gross profit is estimated using scenario assumptions.
- The dataset ends in August 2018, so the forecast is based on historical data rather than current market conditions.
- Some product category names remain untranslated.

## Author

**Sangram Singh**

GitHub: [Sangram2028](https://github.com/Sangram2028)
