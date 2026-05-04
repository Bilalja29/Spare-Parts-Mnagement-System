# Spare Parts Management System (DBMS)

A normalized, high-performance relational database solution designed for automotive retailers. This project is modeled after 'Khurram Auto Parts' in Rawalpindi, Pakistan, addressing the transition from manual ledger-based tracking to automated inventory and credit management.

## 📌 Project Overview
The **Spare Parts Management System** handles complex retail operations, including product cataloging (CD70, CG125, etc.), multi-supplier purchase orders, credit-based dealer accounts, and real-time stock alerts.

### Key Features
*   **Inventory Management:** Tracks thousands of SKUs across categories and vehicle types.
*   **Financial Tracking:** Manages supplier dues, customer outstanding balances, and monthly profitability.
*   **Automated Calculations:** Uses Oracle SQL Virtual Columns for subtotal integrity (3NF compliance).
*   **Advanced Reporting:** Built-in views for stock status, customer ledgers, and sales performance.

## 🛠 Database Architecture
The system is implemented in **Oracle SQL** and adheres to **Third Normal Form (3NF)** to ensure data integrity and eliminate redundancy.

### Core Tables
*   `CATEGORY`: Product groupings by vehicle type (Car, Motorcycle, etc.)[cite: 1].
*   `PRODUCT`: Main inventory table with reorder levels[cite: 1].
*   `SUPPLIER`: Vendor contact and balance tracking[cite: 1].
*   `CUSTOMER`: Tracks CASH and CREDIT dealer accounts[cite: 1].
*   `PURCHASE_ORDER` & `PURCHASE_ITEM`: Supplier procurement records[cite: 1].
*   `SALE_ORDER` & `SALE_ITEM`: Customer transaction records[cite: 1].

## 🚀 Getting Started

### Prerequisites
*   Oracle Database (Express Edition, Cloud, or Enterprise)[cite: 1].
*   SQL Developer or any SQL client[cite: 1].

### Installation
1.  **Clone the Repository:**
    ```bash
    git clone [https://github.com/your-username/spare-parts-shop-dbms.git](https://github.com/your-username/spare-parts-shop-dbms.git)