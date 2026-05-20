# Currency Lore Future Idea

Status: design note, not implemented yet.

## Core idea

Pirate Treasure Delusion should keep the current safe focus on showing themed text messages on currency tooltips. The player does not literally hear the messages yet; they see strange, lore-flavored messages on certain items, especially Piastre and Guinea currency.

The first roleplay direction is:

- Certain worn armor or equipment makes the player able to see messages on coins.
- Currency is the first supported item type.
- The messages can come from PTD's own theme files or from future connected mods.
- Drowned Merchant Market and TradeNetwork can eventually provide their own message packs or market-state hints without directly changing PTD's core tooltip painter.

## The Conquistador's Curse

Working story hook:

Once the helm of a Conquistador is worn, money begins to talk to the player.
Piastre and Guinea stop feeling like inert currency and start acting like
whispering witnesses, greedy omens, or fragments of old treasure-madness.

This should remain grounded in PTD's current safe surface:

- The "talking money" is tooltip lore text first, not real audio, item mutation,
  inventory rewriting, or save-state corruption.
- The Conquistador's Helmet is the first proven thematic trigger, but the final
  implementation should prefer direct single-item equipment evidence over the
  current all-set status/effects signal.
- The curse should feel like it begins because of the helm, not because the
  player completed a full armor set.
- The visible messages can become stranger or more insistent while the curse is
  active, but the actual currency amount should stay readable.

Possible cure hook:

- The cure is only a design idea for now.
- Early safe versions can treat "cure" as session-only flavor: remove the helm,
  stop the watch, or use a future `ptd cure` debug route to return to normal
  tooltip text.
- Any persistent cure state, quest step, item consumption, shrine interaction,
  vendor bargain, or status effect must stay backlog-only until PTD has a
  proven low-impact trigger route and an explicit save-safety plan.
- Good cure flavor: the player may need to give up treasure, refuse a cursed
  coin, seek an old navigator's blessing, or wear a different mask to quiet the
  voices.

## Future narrator intro

Future presentation idea:

PTD can eventually have a small narrator-style introduction for the mod, either
as a short video, slideshow, page-turner, scrolling panel, or simple animated
screen. It should be a nice touch rather than a large feature.

Working opening line:

```text
This is the story of a pirate's treasure delusion.
```

Tone and direction:

- Use Windrose-adjacent nautical graphics and colors, but keep any public
  artwork original, generated, or otherwise safe to share.
- Treat the narrator as atmospheric framing for what the mod does: treasure
  appears to speak, money becomes suspect, and the curse is not understood until
  the end.
- Keep it charming, compact, and lightly ominous rather than lore-heavy.
- Good formats include a turning journal page, a ship-log scroller, a small
  parchment slideshow, or a short teaser video for the mod page.
- This intro should explain the mod's flavor and use without implying that PTD
  changes real currency, saves, prices, quests, or inventory.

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
- Keep the curse/cure story as flavor and UI-only behavior until a later design
  pass proves any persistent state is safe.
- Keep any future intro/promo asset compact, optional, and honest about PTD's
  display-only behavior.

## Suggested roadmap

1. v0.53: Prove CurrencyLoreTooltipFramework text messages are stable on live currency tooltips.
2. v0.54: Add safe equipment or armor gating for when messages appear.
3. v0.55: Add connected-mod message pack conventions.
4. v0.56 candidate: shorten the current watch and refine the Conquistador's
   Curse wording while staying tooltip-only.
5. Later: Draft a compact narrator intro storyboard for a page-turner, scroller,
   slideshow, or short video.
6. Later: Add optional audio hooks for selected messages.
7. Later: Explore a cure route only after trigger detection is low-impact and
   save-safe.
