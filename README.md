# Toke'n Time

Project Zomboid Build 42 plugin. Players grow cannabis, dry it, mix it with scavenged goods, then sell it to each other or press bricks for the seed merchant.

## Loop

1. If Toke'n Time is loaded, the Weed Merchant keeps its own Wandering Quartermasters schedule alongside the other merchants. It favors farm roads beside large fields. Get in that van and press F.
2. Buy Sour Diesel, Northern Lights, Skunk, or Granddaddy Purple seeds. The merchant never sells harvested plant.
3. Plow a square, sow the seeds, water the plant, and harvest when the tile says **Ready to harvest**.
4. Dry fresh bud. A nearby drying rack raises quality one step.
5. Mix dried bud with a scavenged ingredient using a mortar and pestle, or a placed mortar grinder / concrete mixer.
6. Bag mixed or dried bud in a plastic bag.
7. Roll dried, mixed, or bagged bud with rolling papers. Smoke the joint like a cigarette. Every strain calms you and eases pain. Sour Diesel also cuts fatigue, Northern Lights makes you sleepier, Skunk leans on pain relief, and Granddaddy Purple is the strongest painkiller. Those numbers live in `TT.JointEffects`.
8. Press ten portions of one strain with twine into a brick. The weed merchant buys bricks for 10% over the brick price. The ammo quartermaster and the mechanic buy bricks for 25% under that price. The medic does not buy bricks.

Growth currently uses vanilla hemp crop sprites as a stand-in. Strain, quality, and mix profiles live on the item name.

## Mix ingredients

Cucumber, Banana, Painkillers, Donut, Beta Blockers, Toothpaste, Sleeping Pills, Gas Can, Cola, Vegetable Oil, Canned Beans, Jalapeno, Battery, Disinfectant, Caffeine Pills, Lard.

## Install

- Requires **Wandering Quartermasters** and its vehicle mods, including **TacticalArmoredFleetB42**
- Workshop item: `3864148805`
- Enable TAF, then Wandering Quartermasters, then **Toke'n Time**
- Every client needs those mods. Subscribe to the Workshop item. A local copy in `Zomboid\mods` overrides the Workshop copy.
- Load order: TAF, Wandering Quartermasters, Toke'n Time

Admin: right-click the world and use **Wandering Quartermasters → Spawn Weed Merchant here**.

Grow, brick, price, and Weed Merchant visit options live under **Toke'n Time**.
