-- @Author: yanwei
-- @Date: 2022-09-02 14:38:26
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-02 14:38:26
-- 敦煌龙线
local DHDragonLine = class('DHDragonLine', cc.Node)

function DHDragonLine:create()
   local node = DHDragonLine.new()
   node:initView()
   return node
end

function DHDragonLine:initView()
    self.control = DHDragonController:getInstance()
    if self.control:isLoadData() then
        self:updateView()
    else
        self.control:reqBossData(function ()
            self:updateView()
        end)
    end
end

function DHDragonLine:updateView()
    local pointId = self.control:getDragonData('pointId')
    pointId = tonumber(pointId)
    local ResourceTilePoints = WorldController:call("getWorldPointsByType", pointId, 10, WorldCityType.ResourceTile)
    local tbl = string.split(ResourceTilePoints, ";")
    local maxNum = #tbl
    local configNum = self.control:getDataConfig('k1')
    configNum = tonumber(configNum) or 10
    if maxNum > configNum then
        maxNum = configNum
    end
    local point = WorldController:call("getPointByIndex", pointId)
    local dst = WorldController:call("getViewPointByTilePoint", point)
    dst.y = dst.y + _tile_height/2
    for i, pos in pairs(tbl) do
        local endPos = tonumber(pos)
        if endPos then
            local endPoint = WorldController:call("getPointByIndex", endPos)
            local src = WorldController:call("getViewPointByTilePoint", endPoint)
            local fade = cc.FadeIn:create(0.8)
            local blueLine = CCLineBatchedSprite:call("createForLua", "dhthunder128.png", src, dst, 128, 128)
            if not blueLine then
                blueLine = CCLineBatchedSprite:call("createForLua", "pthunder128.png", src, dst, 128, 128)
            end
            blueLine:setOpacity(0)
            blueLine:runAction(fade)
            self:addChild(blueLine)
        end
    end
end

return DHDragonLine