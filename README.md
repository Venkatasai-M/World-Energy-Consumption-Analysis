# 🌍 World Energy Consumption Analysis

## 📌 Project Overview

The **World Energy Consumption Analysis** project is a MySQL-based data analytics project that explores global energy trends using datasets related to **energy consumption, energy production, greenhouse gas emissions, GDP, and population**.

The project demonstrates database design, data integration, and advanced SQL querying techniques to analyze the relationship between energy usage, economic growth, and environmental impact across multiple countries.

---

## 🎯 Objectives

- Analyze global energy consumption and production trends.
- Compare energy production with consumption across countries.
- Study greenhouse gas emissions and their impact.
- Analyze GDP, population, and energy relationships.
- Perform trend analysis using advanced SQL queries.
- Generate meaningful business insights from structured datasets.

---

## 🛠️ Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL
- CSV Datasets
- Git & GitHub

---

## 📂 Project Structure

```
World-Energy-Consumption-Analysis
│
├── Dataset
│   ├── country_3.csv
│   ├── population_3.csv
│   ├── production_3.csv
│   ├── consum_3.csv
│   ├── gdp_3.csv
│   └── emission_3.csv
│
├── SQL
│   ├── Create_Tables.sql
│   ├── Analysis_Queries.sql
│
├── README.md
└── LICENSE
```

---

## 🗄️ Database Schema

The project consists of six relational tables:

| Table | Description |
|--------|-------------|
| country | Stores country IDs and country names |
| population | Population data by country and year |
| gdp_3 | GDP values by country and year |
| production | Energy production by country, year, and energy source |
| consumption | Energy consumption by country, year, and energy source |
| emission_3 | CO₂ emissions and per-capita emissions |

---

## 📊 SQL Concepts Implemented

This project demonstrates:

- Database Design
- Primary Keys
- Foreign Keys
- Data Relationships
- Joins
- Aggregate Functions
- GROUP BY
- ORDER BY
- HAVING
- Subqueries
- Common Table Expressions (CTEs)
- Window Functions
- Analytical Queries

---

## 📈 Analysis Performed

The project answers several analytical questions, including:

- Total emissions by country
- Top GDP-performing countries
- Energy production vs. consumption
- Highest emission-producing energy sources
- Year-over-year emission trends
- GDP growth analysis
- Population vs. emissions
- Energy consumption trends
- Per-capita emission analysis
- Emission-to-GDP ratio
- Energy consumption per capita
- Production per capita
- Consumption relative to GDP
- GDP and production correlation
- Top populated countries and emissions
- Countries reducing emissions
- Global emission share
- Global yearly averages

---

## 📁 Dataset Information

The datasets include:

- Country Information
- Energy Consumption
- Energy Production
- GDP
- Population
- Greenhouse Gas Emissions

The data is imported into MySQL using the **Table Data Import Wizard**.
