# Clicker Simulator (Roblox)

A simple clicker game: click to earn coins, buy upgrades, and two gamepasses
(**2x Coins** and **Auto Clicker**). Progress saves automatically.

## Setup in Roblox Studio (on PC)

1. Open **Roblox Studio** and create a new **Baseplate**.
2. In the **Explorer** window:
   - Right-click **ReplicatedStorage**, then Insert Object > **ModuleScript**. Rename it to `ClickerConfig` and paste in `ClickerConfig.lua`.
   - Right-click **ServerScriptService**, then Insert Object > **Script**. Rename it to `GameServer` and paste in `GameServer.lua`.
   - Open **StarterPlayer**, right-click **StarterPlayerScripts**, then Insert Object > **LocalScript**. Rename it to `ClickerUI` and paste in `ClickerUI.lua`.
3. Press **Play** to test. Clicking and upgrades should work. The shop stays hidden until you add gamepass IDs.
4. **File > Publish to Roblox** to save your game online.
5. To make saving work while testing in Studio, turn on
   **Game Settings > Security > Enable Studio Access to API Services**.

## Adding the gamepasses

1. Go to **create.roblox.com**, then Creations, then your game, then **Monetization > Passes**.
2. Create a pass called "2x Coins" and one called "Auto Clicker". Give each an image, turn on **Item for Sale**, and set a price. Cheap prices like 25–75 Robux sell better.
3. Copy each pass's **ID** (the number in its link) into `ClickerConfig`:
   ```lua
   Config.GamePasses = {
       DoubleCoins = 123456789,
       AutoClicker = 987654321,
   }
   ```
4. Publish again. The shop buttons now show up in the game.

## Things to know

- Roblox keeps a cut of each sale. You get roughly 70% of the Robux.
- Turning Robux into real money (**DevEx**) has requirements, including a minimum
  age and a high minimum amount of earned Robux. Check the current rules on
  Roblox's DevEx page.
- Keep gamepasses fair: things that are nice to have, not things players need
  in order to have fun. Games that pressure kids into paying can get taken down.
- To get players: give the game a good name, icon and thumbnail, share it with
  friends, and keep adding updates such as new upgrades, rebirths, pets or a
  leaderboard.
