# GoCart - Modern Flutter eCommerce Web & Mobile Platform

GoCart is an eCommerce platform built with Flutter (Material 3) supporting **Web**, **Android**, **iOS**, and **Desktop** (Windows/macOS/Linux). It supports customer shopping flows, multi-image product showcases (up to 4 angles/lifestyle shots), administrative management, and a hybrid backend architecture that works out of the box with **Local Storage** and connects to **XAMPP MySQL (`gocart_db`)** via a single-file PHP API (`ecommerce_api.php`).

---

## 🚀 Key Features

### 🛍️ Customer Experience
- **Hero Promo Carousel & Category Filters**: Dynamic banner slider and horizontal category switcher.
- **Debounced Live Search & Sort**: Filter by Price (Low/High), Rating, and Newest.
- **4-Image Multi-Angle Product Showcase**:
  - Interactive full-width swipeable image slider.
  - Thumbnail selector strip with instant image switching.
  - Image position indicators (`1 / 4`, `2 / 4`, etc.).
- **Interactive Shopping Cart & Coupons**: Add/remove items, quantity adjusters, promo codes (`GOCART10`, `SAVE20`), free shipping calculation ($50+), and tax calculations.
- **One-Tap Buy Now & Multi-Step Checkout**: Shipping address form, payment method selector, and animated order confirmation.
- **Order Tracking Timeline**: Visual step-by-step order progress (`Pending` ➔ `Processing` ➔ `Shipped` ➔ `Delivered`).
- **Wishlist & Customer Profile**: Save favorite products with 1-click move to cart.

### 🛡️ Store Administrator Control Panel
- **Store Analytics**: Key metrics for Total Products, Active Orders, Total Revenue, and Low-Stock alerts.
- **4-Image Product Publisher**: Form with 4 distinct image URLs (Front, Side, Back, Detail/Lifestyle) with live visual 4-tab preview before publishing.
- **Instant Product CRUD**: Edit details, adjust stock, modify prices, or delete products with immediate store sync.
- **Order Dispatcher**: Update customer order delivery status.
- **Catalog Reset**: One-tap restore to default 4-image seed catalog.
- **Admin PIN Authentication**: Quick toggle between Customer and Administrator mode (Default PIN: `1234`).

---

## 🗄️ XAMPP & MySQL Setup (`gocart_db`)

### 1. Copy the PHP API to XAMPP
Copy `backend/ecommerce_api.php` into your XAMPP `htdocs` folder:
```
C:\xampp\htdocs\gocart_api\ecommerce_api.php
```

### 2. Start XAMPP Services
Open the **XAMPP Control Panel** and start **Apache** and **MySQL**.

### 3. Database Auto-Initialization
`ecommerce_api.php` automatically creates the database **`gocart_db`**, sets up all tables (`products`, `categories`, `orders`, `order_items`, `users`, `wishlist`), and populates the 4-image catalog if the database is empty!

You can also import [`database/schema.sql`](database/schema.sql) directly in **phpMyAdmin** (`http://localhost/phpmyadmin`).

### 4. Connect GoCart to XAMPP
1. Open the GoCart app.
2. Go to the **Profile & Settings** tab.
3. Under **Backend & MySQL Server**, switch **Connect to XAMPP Server** to **ON**.
4. Tap **Configure XAMPP API URL** to test connection (Ping).
   - **Flutter Web / Chrome**: `http://localhost/gocart_api/ecommerce_api.php`
   - **Android Emulator**: `http://10.0.2.2/gocart_api/ecommerce_api.php`
   - **Physical Mobile Device**: `http://<YOUR_COMPUTER_LOCAL_IP>/gocart_api/ecommerce_api.php`

---

## 📡 Single-File REST API (`$task` Methods)

`ecommerce_api.php` accepts requests with `$task` via HTTP `GET` or `POST`:

| `$task` Action | Method | Description |
|---|---|---|
| `ping` | `GET`/`POST` | Server health check and MySQL connection test |
| `get_products` | `GET`/`POST` | Fetch all products with 4 image URLs and category/search filters |
| `get_product_by_id` | `GET`/`POST` | Fetch single product by `id` |
| `add_product` | `POST` | Insert new product with up to 4 images (`imageUrl`, `imageUrl2`, `imageUrl3`, `imageUrl4`) |
| `update_product` | `POST` | Update product details and images |
| `delete_product` | `POST`/`GET` | Delete product by `id` |
| `get_categories` | `GET`/`POST` | Fetch store categories |
| `create_order` | `POST` | Create customer order with line items |
| `get_orders` | `GET`/`POST` | Fetch order history |
| `update_order_status` | `POST` | Update order status (`Pending`, `Processing`, `Shipped`, `Delivered`, `Cancelled`) |
| `reset_catalog` | `POST`/`GET` | Truncate and re-seed 4-image default catalog |

---

## 💻 Running the App in VS Code

1. Open `d:\eccomerce_web` in VS Code.
2. Press **`F5`** or open the **Run & Debug** tab (`Ctrl + Shift + D`).
3. Select your target device:
   - **`GoCart (Chrome - Web)`**
   - **`GoCart (Windows Desktop)`**
   - **`GoCart (Default Device)`**
4. Click **Start Debugging**.

Or run from the terminal:
```bash
flutter run -d chrome
```

---

## 🧪 Automated Testing

Run the test suite:
```bash
flutter test
```
Run static analysis:
```bash
dart analyze
```
