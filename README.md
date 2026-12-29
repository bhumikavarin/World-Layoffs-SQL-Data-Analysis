# World Layoffs – SQL Data Analysis

## Project Overview
This project focuses on cleaning and analyzing global layoffs data using **MySQL**. The objective is to transform raw data into a structured dataset and explore layoff trends across companies, industries, countries, and years.

## Tools Used
- MySQL
- MySQL Workbench

## Project Workflow

### 1. Data Cleaning
- Identified and removed duplicate records using `ROW_NUMBER()`.
- Standardized company names, country names, and industry values.
- Converted date values into the appropriate DATE format.
- Handled NULL and blank values.
- Populated missing industry values using self-joins.
- Removed unnecessary columns after cleaning.

### 2. Exploratory Data Analysis (EDA)
- Analyzed maximum and minimum layoffs.
- Identified companies with 100% layoffs.
- Explored layoffs by company, country, and industry.
- Analyzed monthly and yearly layoff trends.
- Identified the top 5 companies with the highest layoffs in each year.
- Calculated yearly rolling totals.
- Identified the top 5 industries by total layoffs.

## SQL Concepts Used
- Common Table Expressions (CTEs)
- Window Functions: `ROW_NUMBER()`, `DENSE_RANK()`
- Aggregate Functions: `SUM()`, `MAX()`, `MIN()`
- Joins and Self-Joins
- String Functions: `TRIM()`, `SUBSTRING()`
- Date Functions: `STR_TO_DATE()`, `YEAR()`
- `GROUP BY`, `ORDER BY`, `WHERE`
- Data Cleaning and Data Transformation

## Project File
- `World_layoff_sql_data_analysis.sql` – Contains SQL queries for data cleaning and exploratory data analysis.

## Key Learning
Gained practical experience in handling raw datasets, identifying data quality issues, applying SQL transformations, and performing exploratory analysis to understand global layoff patterns.
