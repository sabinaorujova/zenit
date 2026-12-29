# Zenit

Crypto investing app built with Flutter. Prices, charts and order books come live from the public Binance market data API, no key needed. The portfolio lives in memory and nothing is really bought or sold.

<p align="center">
  <img src="docs/preview.webp" width="360" alt="Zenit in action">
</p>

<p align="center"><a href="https://github.com/sabinaorujova/zenit/raw/main/docs/zenit.mp4">Download the video</a></p>

## Screenshots

<table>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/portfolio.webp" width="200" alt="Portfolio"><br><sub>Portfolio</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/market.webp" width="200" alt="Market"><br><sub>Market</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/coin_detail.webp" width="200" alt="Coin detail"><br><sub>Coin detail</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/price_alert.webp" width="200" alt="Price alert"><br><sub>Price alert</sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/buy.webp" width="200" alt="Buy"><br><sub>Buy</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/swap.webp" width="200" alt="Swap"><br><sub>Swap</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/simulator.webp" width="200" alt="Simulator"><br><sub>Simulator</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/earn.webp" width="200" alt="Earn"><br><sub>Earn</sub></td>
  </tr>
</table>

## Features

- Portfolio: profit and loss, market list, hidden balance, recent activity
- Coin detail with a scrubbable live chart and a price alert set by dragging a line
- Buy and sell with hold to confirm
- Staking with a reward that grows live
- Live buyer and seller balance, market mood gauge
- Swap at a rate held for 15 seconds
- "What would it be worth?" simulator: one time or monthly buys, largest drop, history replay

## Structure

Feature-first Clean Architecture, Cubit, get_it, dio, az / en / ru.

`setupDependencies(mockMode: true)` swaps the live market for the bundled history in `assets/market`.

```bash
flutter run
```
