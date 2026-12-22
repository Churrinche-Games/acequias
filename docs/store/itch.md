# Acequias: itch.io page

`churrinche-games.itch.io/acequias`. The description field is rich text, not Markdown: open
`build/itch-description.html` (made from the description below), select all, copy and paste it in,
so the bold, lists and links come along.

## Edit game

| Field | Enter |
|---|---|
| Title | Acequias |
| Project URL | `acequias` |
| Short description or tagline | `Llevá el agua de los Andes a la viña. / Bring Andean water to the vineyard.` |
| Classification | Games |
| Kind of project | HTML |
| Release status | Released |
| Pricing | **$0 or donate** (pay what you want), suggested donation empty |
| Uploads | `build/acequias-web.zip` through butler (below), "This file will be played in the browser" |
| Embed options | Viewport 540 × 960; Mobile friendly (orientation: portrait); Fullscreen button; no scrollbars |
| Genre | Puzzle |
| Tags | logic, puzzle, water, relaxing, nature, argentina, singleplayer, daily |
| AI generation disclosure | Yes: code, graphics, sounds, text |
| Custom noun | (empty) |
| Community | Comments |
| Visibility | Public, once the upload is in |
| Cover image | `build/store/cover-630x500.png` |
| Screenshots | `build/store/screenshots/en-US/en-US-1080x1920-{1-play,2-green,3-trail,4-calendar}.png`, in that order |

## Description

---

**Acequias**: en Mendoza, el agua baja de los Andes y llega a las viñas por acequias. En este campo
las piezas quedaron todas giradas: acomodalas hasta que el agua corra por cada canal. Cuando no
queda nada seco, la viña reverdece y se carga de uvas.

- 100 fincas, desde 4×4 hasta 9×9, y un riego nuevo cada día.
- Siempre se resuelve pensando, sin adivinar. Las pistas te explican el porqué.
- Dibujos propios en estilo grabado. Música y sonidos propios.
- Español e inglés. Sin reloj, sin anuncios, sin cuentas, sin recopilar datos.

Jugalo acá en el navegador, o en Android desde [Google Play](https://play.google.com/store/apps/details?id=com.churrinche.acequias).
Con el dedo o el mouse; con teclado, flechas y espacio.

**Acequias**: in Mendoza, Argentina, water comes down from the Andes and reaches the vineyards through
acequias, small open channels. In this field every piece got turned around: set them right until the
water runs through each channel. Once nothing is dry, the vineyard turns green and heavy with grapes.

- 100 farms, from 4×4 to 9×9, and a new field every day.
- Pure logic, never a guess. Hints explain why.
- Original engraving-style art. Original music and sounds.
- Spanish and English. No clock, no ads, no accounts, no data collection.

Play it here in your browser, or on Android from [Google Play](https://play.google.com/store/apps/details?id=com.churrinche.acequias).
Use a finger or the mouse; on a keyboard, the arrows and space.

🍇 **Acequias es gratis y lo va a seguir siendo. / Acequias is free and will stay free.**
Si te gusta / If you enjoy it: [Cafecito](https://cafecito.app/churrinche-games) ·
[GitHub Sponsors](https://github.com/sponsors/Churrinche-Games) · [Ko-fi](https://ko-fi.com/churrinchegames)

Código / Source: [github.com/Churrinche-Games/acequias](https://github.com/Churrinche-Games/acequias)

---

## Upload

After the page exists (it can stay as a draft):

```sh
tools/export.sh web
~/.local/bin/butler push build/web churrinche-games/acequias:web
```
