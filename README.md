# Superstore Sales Performance & Profitability Analysis

## Project Overview

This project analyses Superstore sales data using **MySQL** and **Power BI** to evaluate profitability and find areas that need improvement. It covers overall performance, category and state profitability, discount patterns and time-based trends.

## Business Objectives

- Measure overall sales, profit and profit margin.
- Compare profitability across product categories and sub-categories.
- Find loss-making states and products.
- Examine how discount levels relate to profitability.
- Analyse monthly and yearly sales trends.

## Tools

- **MySQL 8.0 (Workbench):** data exploration, quality checks, date conversion and analysis
- **Power BI:** data visualisation and interactive dashboard

## Dataset

- **Records:** 10,194 order lines
- **Type:** Superstore sample dataset
- **Fields:** orders, products, customers, geography, sales, quantity, discount and profit

## Key Findings

### Overall Performance

| Metric | Result |
|---|---:|
| Total Sales | 2,326,534.52 |
| Total Profit | 292,297.57 |
| Profit Margin | 12.56% |

### Category Profitability

| Category | Profit Margin |
|---|---:|
| Furniture | 2.61% |
| Office Supplies | 17.22% |
| Technology | 17.45% |

Furniture's profit margin is far lower than that of the other two categories.

### State-Level Finding: Texas

| Metric | Result |
|---|---:|
| Sales | 170,187.98 |
| Profit | -25,729.29 |
| Profit Margin | -15.12% |

Within Texas, the **Binders** sub-category lost 14,705.12 on sales of 9,042.64, which makes it a key area for further investigation.

### Furniture Sub-categories

Tables (-8.53% margin) and Bookcases (-3.15% margin) made losses.

### Discount and Profit

Discount levels from 0% to 20% were profitable overall, while every level from 30% upward made a loss. This is an association, not proof that discounts caused the losses.

## Recommendations

- First, review pricing and discounts for Tables and Bookcases.
- Review discounts of 30% and above.
- Review pricing and discounts on Texas Binders.
- Investigate what is driving the rest of the Texas losses.

## Project Files

| File | Description |
|---|---|
| `Superstore_Sales_Analysis.sql` | SQL queries for exploration and analysis |
| `Superstore_Sales_Analysis_Dashboard.pdf` | Power BI dashboard |
| `Superstore_Sales_Analysis_Report.pdf` | Project documentation and findings |

## Dashboard Preview

![Superstore Sales Dashboard](dashboard-preview.png)

[View Full Dashboard](Superstore_Sales_Analysis_Dashboard.pdf)

## How to Run the SQL Script

1. Replace `path/to/orders.csv` with the location of your CSV file.
2. Enable `LOCAL INFILE` on the server and in your MySQL client.
3. Run the script once on a new database.

## Limitations

- The analysis uses a sample dataset with dates up to December 2026, so findings may not reflect real business conditions.
- The observed relationships do not prove cause and effect.
