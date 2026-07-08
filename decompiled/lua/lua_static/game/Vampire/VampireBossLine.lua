local VampireBossLine = class("VampireBossLine",function()
    return cc.Layer:create()
end)

function VampireBossLine:create(dict)
    -- local data = dictToLuaTable(dict)    
    local cell = VampireBossLine.new()
    cell:initView(dict)
end

function VampireBossLine:initView(dict)
    self:createLine()
    local batchNode = nil 
    if dict:objectForKey("parentNode") then
        batchNode = dict:objectForKey("parentNode")
    end
    if batchNode then
        batchNode:removeChildByTag(25)
        batchNode:addChild(self)       
        self:setTag(25)
    end
end

function VampireBossLine:createLine()
    local data = require("game.Vampire.VampireBossController").getInstance():getBossInfoData()
    if table.isNilOrEmpty(data) then
		return
	end
    if data.stateType >= 3 then
        return
    end
    local pointId = data.pointId
    local ResourceTilePoints = WorldController:call("getWorldPointsByType", pointId, 10, WorldCityType.ResourceTile)
    local tbl = string.split(ResourceTilePoints, ";")
    local maxNum = #tbl
    if maxNum > 10 then
        maxNum = 10
    end
    local point = WorldController:call("getPointByIndex", pointId)
    local dst = WorldController:call("getViewPointByTilePoint", point)
    dst.y = dst.y + _tile_height
    for i, pos in pairs(tbl) do
        local endPos = tonumber(pos)
        if endPos then
            local endPoint = WorldController:call("getPointByIndex", endPos)
            local src = WorldController:call("getViewPointByTilePoint", endPoint)
            local fade = cc.FadeIn:create(0.8)
            local blueLine = CCLineBatchedSprite:call("createForLua", "pthunder128.png", src, dst, 128, 128)
            blueLine:setOpacity(0)
            blueLine:runAction(fade)
            self:addChild(blueLine)
        end
    end
end

return VampireBossLine
