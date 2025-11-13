---@type string
local TAG = "Item ID: "

-- Reference the global data table defined in MyAddon_Data.lua
---@class ItemUsageData
local ItemData = MyAddon_ItemData or {}

---------------------------------------------------------
-- SKILL ID → SKILL NAME mapping
---------------------------------------------------------
local SKILL_NAMES = {
    [164] = "Blacksmithing",
    [165] = "Leatherworking",
    [171] = "Alchemy",
    [182] = "Herbalism",
    [185] = "Cooking",
    [186] = "Mining",
    [197] = "Tailoring",
    [202] = "Engineering",
    [333] = "Enchanting",
    [393] = "Skinning",
    [755] = "Jewelcrafting",
    [773] = "Inscription",
}

---Get item ID from tooltip
---@param tip GameTooltip
---@return number|nil id
local function GetIdFromTooltip(tip)
    local _, link = tip:GetItem()
    if not link then return nil end
    return tonumber(link:match("item:(%d+)"))
end

---Add extra information about how the item is used
---@param tip GameTooltip
---@param id number
local function AddUsageToTooltip(tip, id)
    local data = ItemData[id]
    if not data then return end

    -- Reagent for (crafting)
    local reagentFor = data.reagent_for
    if reagentFor and #reagentFor > 0 then
        tip:AddLine(" ", 1, 1, 1)
        tip:AddLine("Reagent for:", 0.0, 1.0, 0.0)

        for _, recipe in ipairs(reagentFor) do
            local recipeName = recipe.name or "Unknown recipe"
            local skillId = recipe.skill and recipe.skill[1]
            local skillName = skillId and SKILL_NAMES[skillId] or "Unknown skill"

            tip:AddLine("  - " .. skillName .. ": " .. recipeName, 0.8, 0.8, 0.8)
        end
    end

    -- Objective of (quests)
    local objectiveOf = data.objective_of
    if objectiveOf and #objectiveOf > 0 then
        tip:AddLine(" ", 1, 1, 1)
        tip:AddLine("Objective of:", 0.0, 0.75, 1.0)

        for _, quest in ipairs(objectiveOf) do
            local qName = quest.name or "Unknown quest"
            local qId = quest.id

            if qId then
                tip:AddLine("  - " .. qName .. " (Quest " .. qId .. ")", 0.8, 0.8, 0.8)
            else
                tip:AddLine("  - " .. qName, 0.8, 0.8, 0.8)
            end
        end
    end
end

---Handles adding the item ID + conditional extended info
---@param tip GameTooltip
local function OnTooltipSetItem(tip)
    if not tip or tip:IsForbidden() then return end
    
    local id = GetIdFromTooltip(tip)
    if not id then return end

    tip:AddLine(TAG .. id)

    -- Only show extended data when SHIFT is held
    if IsShiftKeyDown() then
        AddUsageToTooltip(tip, id)
    else
        tip:AddLine("|cffaaaaaa(Press Shift for usage info)|r")
    end
end

GameTooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem)
