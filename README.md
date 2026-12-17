# CCTV Dealer & Inventory Management System

A full-stack **CCTV Dealer & Inventory Management System** built with React (Vite), Node.js, Express.js, Local SQLite (`node:sqlite`), Tailwind CSS, Lucide React, Recharts, Cloudinary (with automatic offline local storage fallback), and Axios. Also packaged for Windows Desktop via Electron.

---

## Features Implemented

### 1. Admin Authentication & Security
- Initial single-admin registration (`POST /api/auth/register`)
- HttpOnly JWT cookie authentication with "Remember me" support (`POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`)
- Profile & password update from the **Settings** page (`PUT /api/auth/profile`, `PUT /api/auth/password`)

### 2. Live Admin Dashboard & Recharts Analytics
- **Total Dealers**, **Total Products**, **Total Product Categories**, **Total Inventory Value**, plus **Purchases, Dealer Payables, Sales, and Customer Receivables** fetched directly from SQLite
- Interactive **Recharts** visualizations (Category Stock & Valuation bar chart + Purchase vs Sales & Dues comparison chart) bundled locally for 100% offline usage
- **Product Category Overview**, **Latest Activities** feed, **Recently Added Dealers**, and **Recently Added Products**
- Protected by a React **ErrorBoundary** and **React.lazy()** route code-splitting so UI routes load fast and never crash to a blank screen

### 3. Dealer Management Module
- Register dealers with optional shop image, direct **Call (`tel:`)** & **WhatsApp (`wa.me`)** links, email, pincode, full address, city, state, and additional notes
- Card view & Table view toggle, search, **City & State filters**, sorting, and pagination
- Associated product count displayed per dealer + **View Products** button on every card/row
- **Protected Deletion & Bulk Reassign**: Prevents removing dealers linked to primary products or purchase bills, separates alternate-quote counts, and offers 1-click **Bulk Reassign Products** to another dealer

### 4. Product Management, Barcode, HSN & Multi-Dealer Pricing
- Dynamic **Associated Dealer** dropdown fetched from SQLite with **+ Quick Add Dealer** modal directly inside the product form
- Optional **Barcode / SKU** and **HSN Code** (default `85258900` for CCTV)
- Distinct numeric INR pricing fields (**Dealer Price**, **Selling Price**, **MRP**) with live profit margin & spread calculation
- Main Product Image + up to **5 Additional Product Images** with interactive **Lightbox Zoom** on Product Details
- **Multi-Dealer Pricing Comparison** (`DealerProductPrice`) so the same product can have alternate dealer quotes without duplicating product records
- **Printable Customer-Safe Rate Card** modal on the Products page (toggle Dealer Cost visibility on/off before printing)

### 5. Dealer Purchases / Inward Bills (`PO-xxxx`)
- Record supplier purchase invoices (`supplierInvoiceNo`, purchase date, optional bill PDF/image attachment)
- Automatic **Stock In** quantity updates and **Stock Movement** audit entries
- Automatic **GST** calculations, payment recording (`Unpaid` / `Partial` / `Paid`), dealer payable balance tracking, and printable Purchase Voucher

### 6. Customer Sales Billing & Quotations (`INV-xxxx` / `QTN-xxxx`)
- Create Customer **Quotations** (no stock deduction) or **GST Tax Invoices** (validates & deducts stock automatically, splits CGST/SGST)
- 1-click **Convert Quotation to Invoice**
- Customer payment recording, outstanding receivable tracking, and printable Tax Invoice / Quote layout

### 7. Inventory, Reports & Offline Operation
- **Inventory Management**: Track stock quantities, low-stock thresholds, Barcode Scan focus search, Stock In / Stock Out / Set Stock adjustments, and Stock Movement audit logs
- **Reports & Analytics**: Dealer-wise catalog, purchase, and payable summary, Category valuation chart, financial metrics, and CSV exports (Dealers, Products, Financials)
- **Global Search (Desktop & Mobile)** and **100% Offline Local Storage** (`IMAGE_STORAGE_MODE=auto|local|cloudinary` falls back seamlessly to `backend/uploads/` in both development and production without Cloudinary internet keys)

---

## Project Structure

```text
cctv-dealer-inventory/
├── backend/
│   ├── .env.example
│   ├── package.json
│   ├── tests/             # Node native test runner suite (npm test)
│   └── src/
│       ├── config/        # env, db, cloudinary (auto/local/cloudinary)
│       ├── controllers/   # auth, dashboard, dealers, products, purchases, invoices, inventory, reports, health
│       ├── middleware/    # authMiddleware, errorMiddleware, uploadMiddleware
│       ├── models/        # Admin, Dealer, Product, DealerProductPrice, Purchase, Invoice, StockMovement
│       ├── routes/        # Express API routers
│       ├── services/      # cloudinaryService (Cloudinary + offline disk uploads)
│       ├── utils/         # ApiError, asyncHandler, generateCode, tokenUtils, validationHelpers
│       ├── app.js
│       └── server.js
└── frontend/
    ├── .env.example
    ├── package.json
    └── src/
        ├── api/           # axiosClient, healthApi
        ├── components/    # auth, common (ErrorBoundary, PageLoader), dashboard, dealers, layout, products
        ├── context/       # AuthContext
        ├── hooks/         # useAuth, useDealerDetails, useProductDetails
        ├── layouts/
        ├── pages/         # Dashboard, Dealers, Products, Purchases, Billing, Inventory, Reports, Settings, SetupStatusPage, Auth pages
        ├── routes/        # AppRoutes (React.lazy code-split routes)
        ├── services/      # authService, dashboardService, dealerService, productService, purchaseService, invoiceService, inventoryService, reportsService
        └── utils/         # formatters, navigationConfig
```

---

## Setup Instructions

### Prerequisites
- Node.js 22+ (with built-in `node:sqlite`)
- No external database server required — uses local single-file SQLite (`portable/cctv_inventory.db`)
- Cloudinary account (optional — set `IMAGE_STORAGE_MODE=auto` or `local` to store images/bills offline on disk in `backend/uploads/` even when `NODE_ENV=production`)

### Quick Offline Startup (Single Command)
Run **one command** from either the project root or `frontend/`:
```bash
npx vite
```
Vite automatically initializes the local SQLite database and mounts the Express backend API (`/api`, `/api/v1`, `/uploads`, plus companion listener on port `5000` if free), so you do **not** need a separate terminal for `backend`.

### Manual / Separate Server Setup (Optional)

### 1. Configure Backend Environment
```bash
cd backend
cp .env.example .env
```
Edit `backend/.env`:
- `PORT=5000`
- `CLIENT_URL=http://localhost:5173` (comma-separated origins supported; local `localhost` dev ports are also allowed in development)
- `SQLITE_DB_PATH` (optional — defaults to `portable/cctv_inventory.db`)
- `JWT_SECRET=<strong-random-secret>`
- `IMAGE_STORAGE_MODE=auto` (`auto` uses local `backend/uploads` offline whenever Cloudinary keys are blank, even in production)
- `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` (optional for cloud image hosting)

Install dependencies and run backend tests (or start backend standalone if needed):
```bash
npm install
npm test
npm run dev
```

### 2. Configure Frontend Environment
```bash
cd ../frontend
cp .env.example .env
```
Verify `frontend/.env`:
```env
VITE_API_BASE_URL=/api/v1
```

Install dependencies and start the entire app (frontend + embedded backend + MongoDB):
```bash
npm install
npx vite
```
Open the URL printed by Vite (e.g., `http://localhost:5173`).

### 3. Initial Admin Setup
1. Open `/register` (the app redirects there automatically if no admin exists in MongoDB).
2. Enter your Admin details to create the primary administrator account.
3. Sign in at `/login` to access the dashboard.

---

## API Endpoints Summary

| Module | Endpoints |
| :--- | :--- |
| **Auth** | `GET /api/auth/setup-status`, `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`, `PUT /api/auth/profile`, `PUT /api/auth/password` |
| **Dashboard** | `GET /api/dashboard/summary` |
| **Dealers** | `POST /api/dealers`, `GET /api/dealers`, `GET /api/dealers/:id`, `GET /api/dealers/:id/products`, `GET /api/dealers/:id/products/count`, `POST /api/dealers/:id/reassign-products`, `PUT /api/dealers/:id`, `DELETE /api/dealers/:id` |
| **Products** | `POST /api/products`, `GET /api/products`, `GET /api/products/:id`, `PUT /api/products/:id`, `DELETE /api/products/:id`, `GET/POST /api/products/:id/dealer-prices`, `DELETE /api/products/:id/dealer-prices/:quoteId` |
| **Purchases** | `POST /api/purchases`, `GET /api/purchases`, `GET /api/purchases/:id`, `POST /api/purchases/:id/payments`, `DELETE /api/purchases/:id` |
| **Billing** | `POST /api/invoices`, `GET /api/invoices`, `GET /api/invoices/:id`, `POST /api/invoices/:id/convert`, `POST /api/invoices/:id/payments`, `DELETE /api/invoices/:id` |
| **Inventory** | `GET /api/inventory`, `POST /api/inventory/:productId/adjust` |
| **Reports** | `GET /api/reports/summary` |
| **Health** | `GET /api/v1/health` |
