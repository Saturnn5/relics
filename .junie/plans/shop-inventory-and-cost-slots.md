---
sessionId: session-261108-215313-1tgt
---

# Requirements

### Overview & Goals
Provide a robust, low-friction shop and purchasable inventory slot architecture. The system enables merchants and specialized containers to hold items with designated costs, deducts currency cleanly from the player's wallet upon acquisition, and provides immediate visual feedback.

### Scope
- **In Scope**:
  - Evaluation and refinement of `EconomyComponent` to support signals and safe transactions.
  - Adding item pricing metadata to `ItemData` and price override capability to `InventorySlot`.
  - Creating `ShopInventory` and enhancing `InventorySlotUI` / `DragManager` to validate costs during transfers.
  - Implementing `ShopWindow` integrated with `PanelUIManager` and player wallet display.
- **Out of Scope**:
  - Complex dynamic barter systems or haggling mechanics.
  - Multiplayer / networked currency reconciliation.

### User Stories
- As a player, I want to see item prices clearly on shop slots so that I can make informed purchasing decisions without surprises.
- As a player, I want attempting to buy an unaffordable item to fail cleanly without losing items or coins so that my inventory state remains consistent.
- As a developer, I want merchant inventories to reuse existing `Inventory` and `InventorySlotUI` primitives so that code maintenance is minimized.

### Functional Requirements
- **Currency Management**: `EconomyComponent` tracks player currency, exposes affordability checks, and emits signals on balance changes.
- **Item Pricing**: Items define a `base_cost` in `ItemData`; individual slots in a shop can optionally override the cost (`custom_cost`).
- **Purchase Validation**: Dragging an item from a shop inventory to a player inventory commits the purchase only if `EconomyComponent.transaction(cost)` succeeds; otherwise, the action is aborted and the item returns to the shop slot.
- **UI & Feedback**: Shop slots display their price tag. The shop interface displays the player's current coin total and updates immediately when transactions occur.

# Technical Design

### Current Implementation
- `EconomyComponent` (`scripts/components/economy_component.gd`) manages integer `coins` and a multiplier, but lacks change signals and query helpers (`can_afford`).
- `InventoryComponent` (`scripts/components/inventory_component.gd`) holds `MainInventory`, `RuneInventory`, and `EquipmentInventory`.
- `InventorySlot` (`scripts/components/inventory_component/inventory_slot.gd`) stores `item`, `quantity`, and `slot_type`, but has no pricing concept.
- `InventorySlotUI` (`scripts/user_interface/inventory_ui/inventory_slot_ui/inventory_slot_ui.gd`) handles drag-and-drop via `DragManager` (`scripts/user_interface/inventory_ui/drag_manager.gd`), immediately emptying the source slot upon drag start and restoring it if cancelled.
- `ShopWindow` (`scripts/user_interface/shop_ui/shop_window.gd`) is currently an empty `UIWindow` stub.

### Key Decisions
- **Retain and Refine EconomyComponent**: The component-based pattern maximizes utility by cleanly decoupling wallet state from inventory state. Adding signals and helper methods prevents polling and eliminates race conditions.
- **Hierarchical Cost Resolution**: Base costs belong on `ItemData`, while `InventorySlot` supports an optional `custom_cost` override (e.g. for discounts or free items).
- **Transaction-on-Accept Transfer Model**: When items are dragged out of a `ShopInventory`, the transaction is validated and deducted at the moment of placement into the player inventory (`accept_item()`). If unaffordable, the drop is rejected and `DragManager.cancel_or_keep()` safely returns the item to the shop slot.

### Architecture Diagram
```mermaid
graph LR
    ShopSlotUI[Shop Slot UI] -->|Drag Item| DragManager[Drag Manager]
    DragManager -->|Drop on Player Slot| PlayerSlotUI[Player Slot UI]
    PlayerSlotUI -->|Check & Transact| EconomyComp[EconomyComponent]
    EconomyComp -->|Success| PlayerInv[Player Inventory]
    EconomyComp -->|Failure / Abort| ShopInv[Shop Inventory]
    EconomyComp -->|coins_changed| ShopWindow[Shop Window HUD]
```

### Proposed Changes
- **EconomyComponent Enhancements** (`scripts/components/economy_component.gd`):
  - Add `signal coins_changed(new_amount: int, change: int)`.
  - Add `can_afford(cost: int) -> bool` and `get_coins() -> int`.
  - Fix integer calculation in `add_coins()` to `int(num_coins * coin_mult)`.
- **Item Data Pricing** (`resources/inventory/item_data.gd`):
  - Add `@export var base_cost: int = 0`.
- **Cost-Aware Slots & Shop Inventory**:
  - In `scripts/components/inventory_component/inventory_slot.gd`, add `var custom_cost: int = -1` and `func get_cost() -> int`.
  - Add `scripts/components/inventory_component/shop_inventory.gd` subclassing `Inventory` with helper methods for setting priced stock.
- **UI & Drag-Drop Validation**:
  - In `scripts/user_interface/inventory_ui/inventory_slot_ui/inventory_slot_ui.gd`, display price labels when connected to a `ShopInventory` or cost-bearing slot.
  - In `accept_item()` / `drop_one_item()`, detect if `DragManager.from_inventory` is a `ShopInventory`; if so, validate `player.economy_component.transaction(item_cost)` before placing item.
- **Shop Window Implementation** (`scripts/user_interface/shop_ui/shop_window.gd` & `.tscn`):
  - Implement window initialization with `ShopInventory`, connect coin displays to `EconomyComponent.coins_changed`, and display shop slots using `InventorySlotDisplay`.

### Data Models / Contracts
```gdscript
# scripts/components/economy_component.gd
class_name EconomyComponent extends Node

signal coins_changed(new_amount: int, change: int)

var coins : int = 0
var coin_mult : float = 1.0

func can_afford(cost: int) -> bool:
    return cost >= 0 and coins >= cost

func transaction(num_coins : int) -> bool:
    if num_coins < 0 or coins < num_coins:
        return false
    coins -= num_coins
    coins_changed.emit(coins, -num_coins)
    return true
```

```gdscript
# scripts/components/inventory_component/inventory_slot.gd
var custom_cost : int = -1

func get_cost() -> int:
    if custom_cost >= 0:
        return custom_cost
    if item != null:
        return item.base_cost
    return 0
```

### Risks & Mitigations
- **Item Duplication or Loss on Aborted Drag**: If a player drags a shop item and drops it in an invalid area or cannot afford it, `DragManager.cancel_or_keep()` must reliably restore the item to the shop inventory without deducting funds.
- **Partial Stack Purchases**: Right-click drag-half or single-drop must scale the transaction cost proportionally (`cost * quantity`).

# Testing

### Validation Approach
Verify currency transactions, drag-and-drop purchase flows, UI updates, and error handling through direct scenario testing.

### Key Scenarios
- **Affordable Purchase**: Player with sufficient coins drags an item from a shop slot to an empty main inventory slot; item transfers and coins decrease by the item price.
- **Insufficient Funds Purchase**: Player with fewer coins than the item price attempts to drop the item into their inventory; drop is rejected, coins remain unchanged, and item returns to shop slot.
- **Stack / Quantity Purchasing**: Buying a quantity `n` of a stacked item correctly computes total cost (`cost * n`) and executes transaction atomically.
- **Real-time Balance Feedback**: Purchasing an item or earning coins updates the shop window and HUD currency labels immediately via `coins_changed` signal.

### Edge Cases
- **Zero Cost / Free Items**: Ensure items with `cost == 0` transfer smoothly without failing the transaction check.
- **Drag Cancelled / Dropped Outside**: Verify dropping outside UI restores shop inventory slot without modifying coin balance.
- **Inventory Full**: Attempting to purchase when player inventory has no space aborts transaction and retains player coins.

# Delivery Steps

###   Step 1: Refine EconomyComponent and add currency signals
The EconomyComponent provides robust transaction handling with reactive signal broadcasting and safe type casting.

- Update `scripts/components/economy_component.gd` to emit `signal coins_changed(new_amount: int, change: int)` on balance updates.
- Add `can_afford(cost: int) -> bool` and `get_coins() -> int` helper queries to avoid redundant state manipulation.
- Fix arithmetic casting in `add_coins()` to `int(num_coins * coin_mult)` for deterministic integer currency calculations.
- Attach `EconomyComponent` to `Entities/player/player.gd` as an onready dependency and expose it through `PlayerManager.player`.

###   Step 2: Implement item base costs and cost-aware inventory slots
Items define baseline currency values and slots support optional price overrides.

- Add `@export var base_cost: int = 0` to `resources/inventory/item_data.gd`.
- Extend `scripts/components/inventory_component/inventory_slot.gd` with `var custom_cost: int = -1` and a `get_cost() -> int` method resolving custom or item base costs.
- Create `ShopInventory` (`scripts/components/inventory_component/shop_inventory.gd`) inheriting from `Inventory` to represent merchant stock.

###   Step 3: Extend Slot UI and DragManager for purchase validation
Dragging or buying items from shop slots validates currency and executes transactions atomically.

- Add price label and coin indicator support to `scripts/user_interface/inventory_ui/inventory_slot_ui/inventory_slot_ui.gd`.
- Update `accept_item()` and `drop_one_item()` in `inventory_slot_ui.gd` to verify affordability and trigger `EconomyComponent.transaction()` when moving items from a `ShopInventory` to player inventory.
- Ensure `scripts/user_interface/inventory_ui/drag_manager.gd` cancels and returns items to shop slots without financial loss if the player cannot afford the purchase or drops into invalid space.

###   Step 4: Implement ShopWindow and UI panel integration
ShopWindow displays purchasable inventory items with active currency feedback and smooth panel management.

- Implement `scripts/user_interface/shop_ui/shop_window.gd` to bind merchant `ShopInventory` to an `InventorySlotDisplay`.
- Connect player `EconomyComponent.coins_changed` signal to a currency HUD/header element in the shop window for real-time balance feedback.
- Wire `ShopWindow` lifecycle into `PanelUIManager` so it seamlessly coexists with player inventory and equipment columns.