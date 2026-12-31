# DESLIVE MVP Acceptance Checklist

- [ ] Project imports and launches in Godot 4.3+ without script errors.
- [ ] Player moves in four directions and collides with the ground.
- [ ] Camera follows the player and keeps the character visible.
- [ ] Four activity stations are visible and interactable within range.
- [ ] Work consumes energy and awards credits/reputation.
- [ ] Study consumes energy and awards knowledge.
- [ ] Rest restores energy/health and advances the day.
- [ ] Market checks funds before purchase.
- [ ] HUD reflects every stat change.
- [ ] Successful work, study, rest and market activities grant the documented XP.
- [ ] XP advances the player level at the required threshold and updates the HUD.
- [ ] Completing work and study in the same day grants the daily objective reward once.
- [ ] Resting advances the day and resets the daily objective progress.
- [ ] Level and XP survive save/load; invalid progression values are rejected.
- [ ] Save and load restore stats and player position.
- [ ] Automated regression test rejects invalid stats and out-of-world positions without overwriting a valid save.
- [ ] Keyboard controls work; touch controls are available on mobile.
- [ ] Performance and input are verified on representative Android/iOS devices.
