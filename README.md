# Tata1mg
# Tata 1mg Multi-Vertical Healthcare Analytics (MySQL)

An end-to-end relational database and SQL analytics project modeling e-pharmacy, diagnostic lab, and tele-consultation operations across 15 Indian cities (`tata1mg_db`, 9 normalized tables).

## Key Business Findings & Recommendations

### 1. Revenue Concentration & Fulfillment Leakage
* **Metro Dominance:** **Delhi (16.74%)**, **Bengaluru (15.00%)**, and **Mumbai (13.10%)** generate **44.84%** of total order volume.
* **Monthly Performance:** Analyzed **1,800** October orders generating **₹18,97,452.05** in delivered revenue (**₹1,144.42 AOV**), while flagging **7.89% (142 orders)** lost to cancellations and returns.

### 2. Generic Medicine Substitution Impact
* **Chronic Care Savings:** Generic drug substitutions saved Diabetes patients **₹2,79,206.36** across **1,539** switched items (17.73% switch rate), followed by Cardiac (**₹1,35,864.28** saved; highest conversion rate at **18.59%**) and Digestive care (**₹1,37,535.99** saved; **18.27%** switch rate).
* **Recommendation:** Prompt automatic generic substitution nudges at checkout for chronic care refills to boost margins and customer retention.

### 3. Hyperlocal Express SLA & Seasonal Inventory Bottlenecks
* **Localized SLA Failure:** Pune recorded a **28.22%** late Express delivery rate (>60 mins)—more than **3.5x higher** than Delhi (8.13%) and Gurugram (8.05%), isolating an operational fleet bottleneck rather than a national issue.
* **Seasonal Stockouts:** Fever & Cold sales in North India surged **92.44% YoY** (from ₹41.3K to ₹79.5K), yet stockouts on just 3 core SKUs (*Hydrolyte ORS, Koflin DX Syrup, Feverol 650*) resulted in **82 affected orders** and **144 lost units** across Delhi and Gurugram.
* **Recommendation:** Increase pre-monsoon/dengue safety stock by ~90% for North India dark stores and audit Pune last-mile dispatch routing.

### 4. Diagnostic Lab Operations
* Ranked city-level phlebotomist productivity using `DENSE_RANK()`, identifying top performers completing **250 collections** in Ahmedabad and **229** in Bengaluru to establish regional capacity benchmarks.

## Technical Skills Demonstrated
* **Database Design:** 9-table normalized relational schema (`orders`, `order_items`, `products`, `customers`, `cities`, `lab_bookings`, `phlebotomists`).
* **Advanced SQL:** Multi-table `JOIN` & self-`LEFT JOIN` logic, Common Table Expressions (CTEs), Window Functions (`DENSE_RANK() OVER PARTITION BY`), Conditional Aggregation (`CASE WHEN`), Date/Time SLA calculations (`TIMESTAMPDIFF`), and YoY growth modeling.
<img width="1180" height="369" alt="Screenshot 2026-11-30 233618" src="https://github.com/user-attachments/assets/eb244504-817a-4fe6-8cd5-dba0c5e3a1ad" />
