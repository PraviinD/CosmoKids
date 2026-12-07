# Daily Space Discovery: curated offline catalogue

- **35 entries**: planets, moons, comets, stars, dwarf planets, asteroids, galaxies, nebulae, star clusters, a supernova remnant, and a black hole.
- Every item includes a NASA information-page link for further fact-checking, a short fact, and separate Junior/Explorer descriptions.
- All artwork in the app is illustrative, **not a real astronomical photograph**. All entries are stored in Dart and need no live API key, internet access, or extra Firebase collections.
- A calendar-date selection rule uses the user's local year/month/day, converted to a UTC date number. The same date selects the same entry even across daylight-saving changes. The selected entry changes at local midnight (and also on app return to foreground).
- A small app can show the same sequence again after 35 days. Dates depend on the device clock and timezone. This is a Daily Discovery rotation, **not a claim that the object is observable in the sky today**.
- Sources: NASA Science pages are recorded in each `SpaceDiscovery.sourceUrl` field. See https://science.nasa.gov/solar-system/ , https://science.nasa.gov/universe/ and the item-specific links.

This extra feature does not replace the approved six core features or the independent Flame feature. No new permissions, external API or Firestore rules are needed.
