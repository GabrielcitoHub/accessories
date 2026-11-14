---@class World : World
local World, super = HookSystem.hookScript(World)

function World:spawnAccessories()
    ---@type Character[]
    local characters = {}

    local player = self.player
    if player then
        table.insert(characters, player)
    end

    local followers = self.followers
    if followers then
        for i, follower in ipairs(followers) do
            table.insert(characters, follower)
        end
    end

    local temp_followers = Game.temp_followers
    if temp_followers then
        for i, temp_follower in ipairs(temp_followers) do
            table.insert(characters, temp_follower)
        end
    end

    for i, chara in ipairs(characters) do
        local party = Game:getPartyMember(chara.party)
        if not party then goto continue end

        local shouldWearAccessories = true
        if party.shouldWearAccessories then
            local shouldWear = party:shouldWearAccessories()
            if shouldWear ~= nil then
                shouldWearAccessories = shouldWear
            end
        end

        if not shouldWearAccessories then goto continue end

        local equipped = party.equipped
        local armors = equipped.armor

        if not equipped or not armors then goto continue end

        for i, armor in ipairs(armors) do
            local id = armor.accessory_id or armor.id

            local shouldWearAccessory
            if party.shouldWearAccessory then
                shouldWearAccessory = party:shouldWearAccessory(id)
            end

            ---@type Accessory
            local accessory = Registry.getAccessory(id)
            if accessory then
                ---@type Accessory
                local accessoryInstance = accessory()

                local wear = false
                if shouldWearAccessory ~= nil then
                    wear = shouldWearAccessory
                else
                    wear = accessoryInstance:shouldDisplay(chara.party)
                end

                if wear then
                    local actor_id = accessory.actor or armor.accessory_actor or ("accessory/" .. id)

                    ---@type CharacterAccessory
                    local characterAccessory = CharacterAccessory(accessoryInstance, actor_id, chara) -- we already have the accessory instance so lets pass it, passing the accessory id here would work too
                    if characterAccessory then
                        local w, h = chara.actor:getSize()
                        characterAccessory:move(w / 2, h / 2)

                        if i > 1 then
                            characterAccessory.dupe = true
                        end

                        characterAccessory.dupe_index = i

                        chara:addChild(characterAccessory)

                        if party.onAccessoryCreate then
                            party:onAccessoryCreate(characterAccessory, actor_id)
                        end
                    end
                end
            end
        end

        ::continue::
    end
end

--- Spawns characters in the world for the current party
---@param marker?   string|KristalObjectRef|Position                            The marker or coordinates to spawn the player at
---@param party?    (PartyMember|string)[]                                      A table of party members to spawn (Defaults to [`Game.party`](lua://Game.party))
---@param extra?    (Follower|Actor|string|[Follower|Actor|string,integer])[]   Additional followers to add that are not in the party (defaults to [`Game.temp_followers`](lua://Game.temp_followers))
---@param facing?   FacingDirection                                             The direction the party should be facing when they spawn
function World:spawnParty(marker, party, extra, facing)
    super.spawnParty(self, marker, party, extra, facing)

    if Registry.paths and Registry.paths["accessories"] and Registry.accessories then
        self:spawnAccessories()
    else
        self.timer:afterCond(function ()
            return Registry.paths ~= nil and Registry.paths["accessories"] ~= nil and Registry.accessories ~= nil
        end, function ()
            self:spawnAccessories()
        end)
    end
end

return World