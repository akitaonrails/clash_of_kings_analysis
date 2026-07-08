

local MapComponent = class("MapComponent", cc.Layer)

function MapComponent:ctor() 

    self.container = cc.Layer:create()
    self.container:setAnchorPoint(ccp(0,0))
    self:addChild(self.container)

    self.mapNode = cc.Node:create()
    self.container:addChild(self.mapNode, 0) --tile层

end

function MapComponent:setMap(mapFileName) 
    local map = cc.TMXTiledMap:createNeedLoop(mapFileName)
    if map == nil then 
        Dprint("tiledMap create faild: "..mapFileName)
        return
    end

    self.mapNode:removeAllChildren()
    self.mapNode:addChild(map)
    map:updateAllMap()
    self.container:setContentSize(map:getContentSize())

    self.m_touchDelegateView = HFViewport:call("create")
    self.m_touchDelegateView:call("setViewPortTarget", self.container)
	self.m_touchDelegateView:call("setZoomLimitationMin", 0.5)
    self.m_touchDelegateView:call("setZoomLimitationMax", 1)
	self.m_touchDelegateView:call("setWorldBound", cc.rect(0,0, 12800,6400))
    self.m_touchDelegateView:call("applyZoom", 1)
    self:addChild(self.m_touchDelegateView)

    self.tileRow = 50
    self.tileLine = 50
    self.tileWidth = 256
    self.tileHeight = 128
    self.mapWith = self.tileRow * self.tileWidth
    self.mapHeight = self.tileLine * self.tileHeight

    self:gotoTile(25, 25)
end

function MapComponent:gotoTile(cellx, celly)
    local p = self:getPointByTile(cellx, celly, true)
    local x = p.x
    local y = p.y

    local scale = self.container:getScaleX()
    local rMapWidth = self.mapWith * scale
    local rMapHeight = self.mapHeight * scale
    local tWith = self.tileWidth * scale
    local tHeight= self.tileHeight * scale
    local winSize = cc.Director:getInstance():getIFWinSize()
    if x >= rMapWidth then 
        x = rMapWidth - winSize.width/2
    end

    if x < winSize.width/2 then 
        x = winSize.width/2
    end
    if y >= rMapHeight then 
        y = rMapHeight - winSize.height/2
    end

    if y < winSize.height/2 then 
        y = winSize.height/2
    end
    self.container:setPositionX(-1*x+winSize.width/2)
    self.container:setPositionY(-1*y+winSize.height/2)
end

function MapComponent:getPointByTile(cellx, celly, hasScale) --上面有单独计算行军线的方法，需要同步修改
    local scale = self.container:getScaleX()
    if hasScale == false then 
        scale = 1 
    end
    local rMapWidth = self.mapWith * scale
    local rMapHeight = self.mapHeight * scale
    local tWith = self.tileWidth * scale
    local tHeight= self.tileHeight * scale
    -- Dprint("原始的位置x", cellx)
    -- Dprint("原始的位置y", celly)
    local occupyNum = "1"
    local key = self:conversionKey(cellx, celly)
    local d = null --self.mapSecPoints[key]
    if  d ~= nil then 
        occupyNum = d.occupyNum
        
        cellx = tonumber(d.x)
        celly = tonumber(d.y)
    else
        -- if self.mapData[key] ~= nil then 
        --     occupyNum = self.mapData[key].data.occupyNum
        -- end
    end

    local x = rMapWidth / 2 + (cellx - celly) * tWith / 2
    local y = rMapHeight - (cellx + celly) * tHeight / 2 - tHeight/2
    if occupyNum == "4" then
        -- x = x + self.tileWidth/2
        y = y + self.tileHeight/2
    end
    if occupyNum == "9" then
        -- x = x + self.tileWidth
        y = y + self.tileHeight
    end
    -- Dprint("最终的位置x", cellx)
    -- Dprint("最终的位置y", celly)
    return ccp(x+self.tileWidth/2, y)
end

function MapComponent:conversionKey(cellx, celly)
    return cellx.."_"..celly
end

return MapComponent