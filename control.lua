-- control.lua
-- Runtime script for Gleba Reimagined: Nauvis Naturalis.
--
-- Artificial Nauvis soil bonus: trees harvested from artificial soil give
-- extra wood. Vanilla tree-plant yields 4 wood; the bonus below doubles that.
--
-- How: every mining event that carries a result buffer (tower, player, robot)
-- is checked. If the mined tree-plant stood on artificial soil, extra wood is
-- inserted into the buffer before it is handed to the miner.

local SOIL       = "artificial-nauvis-soil"
local TREE       = "tree-plant"
local BONUS_WOOD = 4 -- added to vanilla's 4 -> 8 wood per tree on soil

-- True when `entity` is a planted tree standing on artificial soil.
local function on_soil(entity)
	if not (entity and entity.valid and entity.name == TREE) then
		return false
	end
	-- Tile coordinates are whole numbers; a tree's position is fractional.
	local pos  = entity.position
	local tile = entity.surface.get_tile(math.floor(pos.x), math.floor(pos.y))
	return tile and tile.valid and tile.name == SOIL
end

-- Adds the bonus wood to a mining result buffer if the tree was on soil.
local function add_bonus(entity, buffer)
	if buffer and buffer.valid and on_soil(entity) then
		buffer.insert({name = "wood", count = BONUS_WOOD})
	end
end

-- Agricultural tower harvest (no event filter exists for this one).
script.on_event(defines.events.on_tower_mined_plant, function(event)
	add_bonus(event.plant, event.buffer)
end)

-- Hand-chopping and construction-robot deconstruction, filtered to trees
-- so the handler doesn't run for every mined entity in the game.
local tree_filter = {{filter = "name", name = TREE}}

script.on_event(defines.events.on_player_mined_entity, function(event)
	add_bonus(event.entity, event.buffer)
end, tree_filter)

script.on_event(defines.events.on_robot_mined_entity, function(event)
	add_bonus(event.entity, event.buffer)
end, tree_filter)
