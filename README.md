# Chinook Database Analysis: Performance & Trends

This project provides an analytical deep dive into the Chinook music store database. The goal was to evaluate artist popularity, sales representative performance, and inventory health to support evidence-based decision-making.

## 📊 Key Analytical Findings

### 1. Artist Popularity in Playlists
Top 5 artists whose tracks are most frequently added to customer playlists. Deep Purple leads the catalog with 672 track inclusions.

### 2. Inventory Health: Unsold Tracks
Identification of artists with significant "dead stock" (>30 unsold tracks). Iron Maiden and Deep Purple have the highest volume of unsold content, suggesting a potential strategy to adjust catalog focus.

### 3. Monthly Sales KPIs (AOV, ARPU, Revenue)
A seasonal analysis of store health. I identified key spikes in revenue and anomalies in sales performance, noting that ARPU fluctuations often highlight sales activity among the store's most loyal customers.

### 4. Sales Representative Performance
Comparative analysis of sales activity by employee. While revenue volume is relatively stable, individual performance varies, with Jane consistently leading in total sales volume.

### 5. Employee Benchmarking
Identification of high-performing sales staff. I filtered for representatives whose average order value (AOV) exceeds the company average, revealing that Steve maintains the highest average check, while Jane leads in total customer reach.

### 6. Media Type Distribution
An analysis of consumer preferences across different media formats. MPEG audio files are the clear industry standard on this platform, vastly outperforming AAC formats.

---

## 🛠 Technical Toolkit
*   **SQL:** Aggregations, Joins, Window Functions, and Subqueries (BigQuery).
*   **Visualisation: Data Studio, Google Sheets
*   **Analysis:** Business KPI calculations, Inventory Auditing, and Employee Performance Benchmarking.

*Full SQL code is available in [analysis.sql](analysis.sql).*