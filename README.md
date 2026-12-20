# Reels

Contains the **Asif Electricals** website and promo reels, plus the **Pizza Wazwan** restaurant website.

## 🌐 Websites

| Site | Path | Live |
|---|---|---|
| Asif Electricals | `index.html` | https://frknfrq1234.github.io/Reels/ |
| **Pizza Wazwan** (new) | `pizza/index.html` | https://frknfrq1234.github.io/Reels/pizza/ |

---

## 🍕 Pizza Wazwan

Wood-fired pizzeria + Kashmiri wazwan kitchen, Jammu.

- **Phone / WhatsApp:** 📞 **+91 97979 49420**
- **Cart:** add items from the menu, quantities persist in `localStorage`
- **Checkout:** the cart builds an itemised order message and opens **WhatsApp** (`wa.me/919797949420`) in a new tab — no online payment
- **Menu:** corn & mushroom pizza, chicken burst pizza, margherita, paneer tikka, wazwan special, plus **Kashmiri wazwan** (trami, rogan josh, rista, gushtaba, tabak maaz, seekh kabab, nadru monje, dum aloo) and sides/drinks (kahwa, phirni, garlic bread)
- **Wazwan is highlighted** in its own dark copper-toned band with a "Kashmir's pride" ribbon, and has its own ★ filter tab in the menu

### Look at it

![Pizza Wazwan home page](pizza/screenshots/home-desktop.png)

More views in `pizza/screenshots/`:

| File | View |
|---|---|
| `home-desktop.png` | Hero + header |
| `menu-desktop.png` | Full menu grid (23 dishes) |
| `wazwan-desktop.png` | Highlighted Kashmiri wazwan band |
| `cart-desktop.png` | Cart drawer, delivery form, WhatsApp checkout |
| `home-mobile.png` | Phone hero |
| `cart-mobile.png` | Phone cart |

### Files

| File | Purpose |
|---|---|
| `pizza/index.html` | The whole site — CSS + JS inline, no build step |
| `pizza/assets/*.jpg` | 15 food photographs (dishes, trami, hero, kitchen) |
| `pizza/screenshots/` | Desktop and mobile screenshots |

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
