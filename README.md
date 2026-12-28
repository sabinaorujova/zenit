# Zenit

Crypto investing app built with Flutter. Prices, charts and order books come live from the public Binance market data API, no key needed. The portfolio lives in memory and nothing is really bought or sold.

## Screens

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
