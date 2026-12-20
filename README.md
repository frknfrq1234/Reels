# Reels

Contains the **Asif Electricals** website and promo reels, plus the **Pizza in the Restaurant** website.

## 🌐 Websites

| Site | Path | Live |
|---|---|---|
| Asif Electricals | `index.html` | https://frknfrq1234.github.io/Reels/ |
| **Pizza in the Restaurant** (new) | `pizza/index.html` | https://frknfrq1234.github.io/Reels/pizza/ |

---

## 🍕 Pizza in the Restaurant

Wood-fired pizzeria + Kashmiri wazwan kitchen, Jammu.

- **Phone / WhatsApp:** 📞 **+91 97979 49420**
- **Cart:** add items from the menu, quantities persist in `localStorage`
- **Checkout:** the cart builds an itemised order message and opens **WhatsApp** (`wa.me/919797949420`) in a new tab — no online payment
- **Menu:** corn & mushroom pizza, chicken burst pizza, margherita, paneer tikka, wazwan special, plus **Kashmiri wazwan** (trami, rogan josh, rista, gushtaba, tabak maaz, seekh kabab, nadru monje, dum aloo) and sides/drinks (kahwa, phirni, garlic bread)
- **Wazwan is highlighted** in its own dark copper-toned band with a "Kashmir's pride" ribbon, and has its own ★ filter tab in the menu

### Look at it

![Pizza in the Restaurant home page](pizza/screenshots/home-desktop.png)

More views in `pizza/screenshots/`:

| File | View |
|---|---|
| `home-desktop.png` | Hero + header |
| `menu-desktop.png` | Full menu grid (23 dishes) |
| `wazwan-desktop.png` | Highlighted Kashmiri wazwan band |
| `cart-desktop.png` | Cart drawer, delivery form, WhatsApp checkout |
| `home-mobile.png` | Phone hero |
| `cart-mobile.png` | Phone cart |
| `admin-dashboard.png` | Admin dashboard (desktop) |
| `admin-orders.png` | Admin order log |
| `admin-menu.png` | Admin menu & price editor |
| `admin-mobile.png` | Admin dashboard on a phone |

### Admin panel → `pizza/admin.html`

Open **https://frknfrq1234.github.io/Reels/pizza/admin.html** (there is also a small
“Admin” link in the site footer). Default passcode **`pizza123`** — change it under
*Settings → Security*.

| View | What you can do |
|---|---|
| **Dashboard** | Today's orders / sales / items / average order, a 7-day sales chart, best-selling dishes, the latest orders with one-click status changes |
| **Orders** | Full order log, filter by New / Preparing / Done, mark status, message the customer on WhatsApp, delete, log a phone order by hand, or **paste a WhatsApp order** and have it parsed into items, totals and address |
| **Menu & prices** | Edit a dish name, description or price, flip **Sold out** (the public site then hides the Add button), add a new dish, delete, reset to the original menu |
| **Settings** | WhatsApp number, opening/closing time, delivery fee, free-delivery threshold, passcode, backup export/import |

**How far the changes reach.** The panel is a static page, so there is no server:
saved edits live in this browser's `localStorage` and instantly change how the site
looks *on this device*. To change it for every visitor, press **Save changes** in
*Menu* → **Download menu.json**, then upload that file to
`https://github.com/frknfrq1234/Reels/upload/main/pizza` (overwrite the old one).
GitHub Pages rebuilds in about a minute and the whole site picks up the new menu,
prices, sold-out items, phone number and hours. Orders are likewise local to the
browser — customer orders arrive in your WhatsApp inbox, which is the real record.

Ten sample orders are pre-loaded so the dashboard is not empty; remove them with
**Clear sample data** on the dashboard.

### Files

| File | Purpose |
|---|---|
| `pizza/index.html` | The whole site — CSS + JS inline, no build step |
| `pizza/admin.html` | Admin panel — orders, menu/prices, settings, publishing |
| `pizza/menu.json` | The live menu + restaurant settings the site reads on load |
| `pizza/assets/*.jpg` | 15 food photographs (dishes, trami, hero, kitchen) |
| `pizza/screenshots/` | Desktop, mobile and admin screenshots |

Note: 10 dishes (some wazwan, all sides/drinks) still use line-art tiles instead of
photography — the rest of the menu is photographed.

### Local preview

```bash
python3 -m http.server 8000 --directory pizza --bind 0.0.0.0
```

Then open http://localhost:8000

---

## ⚡ Asif Electricals

Single-page site with a glacier-glass design featuring:

- **Appliance sales & repair** — "every appliance available for repair and for sale"
- **Generator services** — good service & extra benefits
- **Contact:** 📞 **8492040309**

### Files

| File | Purpose |
|---|---|
| `index.html` | The website (glacier-glass UI, responsive) |
| `admin.html` | Admin panel |
| `assets/` | AI-generated images (generator, appliances, background) |
| `ai-prompts.md` | 12 AI image prompts in the same style |
| `reel_*.mp4` | Promo reels |
