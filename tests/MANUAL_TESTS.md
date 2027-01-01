# Manual playtest checklist (not executed)

- [ ] Start Play in a fresh Baseplate: HUD, shop, guide and configured number of crystals appear; no errors in Output.
- [ ] Hold Shift while moving: speed increases, stamina drops; release and verify recovery. Exhaustion resets after recovery. Test keyboard, gamepad and mobile emulator.
- [ ] Respawn: stamina resets; consumables and quest state remain for the session.
- [ ] Shop: purchase once; price is subtracted and potion count grows by exactly one. Attempt purchase when balance is too low.
- [ ] Potion: use at full health (should not consume); lower Humanoid health in a private test session then use and verify restoration and quantity.
- [ ] Quest: crystal interactions before starting award no progress; start at guide, collect unique crystals, repeat a crystal, claim reward once, attempt repeat claim.
- [ ] Use two Studio test players: balances, inventory and quest progress are independent.
- [ ] Simulate malformed sprint events using a local test script: server ignores non-boolean payloads.
- [ ] Leave/rejoin: session data starts fresh. Expected limitation.
- [ ] Change Config values and repeat; avoid zero/negative settings.
