--[[ 
    城内区域解锁
    @author: Awen
    @date: 2021-02-19
 ]]
local ImperialSceneZoneUnlockManager = class("ImperialSceneZoneUnlockManager")
local instance = instance or nil

local CONFIG = {
    ["52121001"] = {
        cloud = {
            {x = 50, y = 1500, scale = 3, rotation = 20, touch = true},
            {x = 50, y = 1400, scale = 3, rotation = 190},
            {x = 350, y = 1400, scale = 2, rotation = 20},
            {x = 580, y = 1350, scale = 3, rotation = 70, touch = true},
            {x = 250, y = 1250, scale = 3, rotation = 190},
        },
        lock = {x = 200, y = 1400},
    },
    ["52121002"] = {
        cloud = {
            {x = 1150, y = 1700, scale = 2.2, rotation = 240, touch = true},
            {x = 1300, y = 1650, scale = 2.8, rotation = 70},
        },
        lock = {x = 1250, y = 1680},
    },
    ["52121003"] = {
        cloud = {
            {x = 1700, y = 1650, scale = 2.2, rotation = 240, touch = true},
            {x = 1850, y = 1600, scale = 2.8, rotation = 70},
            {x = 1700, y = 1500, scale = 3, rotation = 200},
        },
        lock = {x = 1800, y = 1550},
    },
    ["52121004"] = {
        cloud = {
            {x = 2000, y = 1850, scale = 3, rotation = 210},
            {x = 2350, y = 1700, scale = 3, rotation = 30, touch = true},
            {x = 2250, y = 1650, scale = 3, rotation = 210},
            {x = 2450, y = 1550, scale = 3, rotation = 190, touch = true},
        },
        lock = {x = 2250, y = 1700},
    }
}

local POSITION = {
    ["5"] = "52121004",
    ["12"] = "52121002",
    ["9990009"] = "52121004",
    ["9990011"] = "52121004",
    ["9990012"] = "52121002",
}

function ImperialSceneZoneUnlockManager.getInstance()
    if not instance then 
        instance = ImperialSceneZoneUnlockManager.new() 
    end
    return instance
end

function ImperialSceneZoneUnlockManager:fireEventRef(key, dict)
    if key == "isUnlock" then
        local pos = dict:valueForKey("pos"):getCString()
        if string.isNilOrEmpty(POSITION[pos]) == false then
            for _,v in ipairs(self:getZoneList()) do
                if POSITION[pos] == v.id then
                    if v.status == "0" then
                        dict:setObject(CCString:create("1"), "state")
                    else
                        dict:setObject(CCString:create("0"), "state")
                    end
                    return
                end
            end
        end
        for _,v in pairs(self.xmlData or {}) do
            if v.position == pos then
                for _,vv in ipairs(self:getBlockList()) do
                    if v.id == vv.id then
                        if vv.status == "0" then
                            dict:setObject(CCString:create("1"), "state")
                        else
                            dict:setObject(CCString:create("0"), "state")
                        end
                        return
                    end
                end
                break
            end
        end
    end
end

function ImperialSceneZoneUnlockManager:init(layer)
    self.layerImperial = layer
    utils.requestServer("zoneUnlock.data", nil, nil, function ( tbl )
        self.zoneList = tbl.zoneList
        self.blockList = tbl.blockList
        
        if table.isNilOrEmpty(self.zoneList) == false and table.isNilOrEmpty(self.blockList) == false then
            if self.xmlData == nil then
                self.xmlData = CCCommonUtilsForLua:getGroupByKey("zone_unlock")
            end

            for i,v in ipairs(self.zoneList or {}) do
                v.order = self.xmlData[v.id].order
            end
            table.sort(self.zoneList, function(a, b)
                return atoi(a.order) < atoi(b.order)
            end)

            self:addLayer()
        end
    end)
end

function ImperialSceneZoneUnlockManager:isOpen(id)
	if isFunOpenByKey("zone_unlock") then
        for i,v in ipairs(self.zoneList or {}) do
            if v.id == id then
                return v.status == "1"
            end
        end
    end

    return true
end

function ImperialSceneZoneUnlockManager:addLayer()
    local tag = 20210219
    self.layerImperial:removeChildByTag(tag)
    self.layerUnlock = Drequire("game.ImperialScene.ImperialSceneZoneUnlockLayer").create()
    self.layerUnlock:setTag(tag)
    self.layerImperial:addChild(self.layerUnlock, 2110)
end

function ImperialSceneZoneUnlockManager:getConfig(id)
    return CONFIG[id]
end

function ImperialSceneZoneUnlockManager:getZoneList(index)
    if index then
        return self.zoneList and self.zoneList[index] or {}
    end
    return self.zoneList or {}
end

function ImperialSceneZoneUnlockManager:getZoneSize()
    return #self:getZoneList()
end

function ImperialSceneZoneUnlockManager:getBlockList(index)
    if index then
        return self.blockList and self.blockList[index] or {}
    end
    return self.blockList or {}
end

function ImperialSceneZoneUnlockManager:getTilePos(id)
    return self.xmlData[id].position    
end

function ImperialSceneZoneUnlockManager:unlock(id, type)
    utils.requestServer("zoneUnlock.unlock",
        {{"id",CCString:create(tostring(id))}}, nil, function ( tbl )
            if type == "1" then --区域
                for i,v in ipairs(self:getZoneList() or {}) do
                    if v.id == tbl.id then
                        v.status = "1"
                        self.layerUnlock:unlockZone(i)
                        break
                    end
                end
            elseif type == "2" then --地块
                for i,v in ipairs(self:getBlockList() or {}) do
                    if v.id == tbl.id then
                        v.status = "1"
                        self.layerUnlock:unlockTile(i)
                        break
                    end
                end
            end
        end)
end

return ImperialSceneZoneUnlockManager