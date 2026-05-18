# Currency Lore Future Idea

Status: design note, not implemented yet.

## Core idea

Pirate Treasure Delusion should keep the current safe focus on showing themed text messages on currency tooltips. The player does not literally hear the messages yet; they see strange, lore-flavored messages on certain items, especially Piastre and Guinea currency.

The first roleplay direction is:

- Certain worn armor or equipment makes the player able to see messages on coins.
- Currency is the first supported item type.
- The messages can come from PTD's own theme files or from future connected mods.
- Drowned Merchant Market and TradeNetwork can eventually provide their own message packs or market-state hints without directly changing PTD's core tooltip painter.

## Future audio idea

After the text framework is stable, explore optional sound support. The preferred mood is low, distorted, normal NPC-style dialogue, like a corrupted merchant whisper or half-heard market voice.

Audio should be treated as a later layer, not part of the first v0.53 safety test.

Safer audio milestone path:

1. Add optional audio metadata to message objects, but do not play sound yet.
2. Test a harmless placeholder sound trigger.
3. Add volume, cooldown, and enable/disable settings.
4. Only then try atmospheric distorted dialogue-style audio.

## Guardrails

- Do not mix text, equipment gating, connected-mod messages, audio playback, and vendor changes into one milestone.
- Keep tooltip text as the first proven surface.
- Keep real economy/vendor changes in TradeNetwork until they are deliberately integrated.
- Keep PTD no-inventory-write behavior intact.

## Suggested roadmap

1. v0.53: Prove CurrencyLoreTooltipFramework text messages are stable on live currency tooltips.
2. v0.54: Add safe equipment or armor gating for when messages appear.
3. v0.55: Add connected-mod message pack conventions.
4. Later: Add optional audio hooks for selected messages.
