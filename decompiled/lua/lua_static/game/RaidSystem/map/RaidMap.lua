--[[
    副本地图

    地图层级

    --操作指示特效层
    --行军动画
    --行军线
    --特效层
    --boss层
    --建筑层，主要为玩家城堡
    --tile层
]]
--[[
    关于单格子和 n格子的计算方式
    可以想象当前地图格子和excel表非常相似，当一个建筑占领2*2 或者3*3尺寸
    此时 相当于执行了 合并单元格 ，每个个字组都有一个主点和n个副点。副点xy作为key存储于mapSecPoints中
    如果获取x,y的信息，先从mapSecPoints中]判定是否为副点，并对应查找主点信息即可
]]
local RaidMap = class("RaidMap", cc.Layer)
local R = tostring
function RaidMap:ctor() 

    CCLoadSprite:call("loadDynamicResourceByName", "kongluoboss_face")
	CCLoadSprite:call("loadDynamicResourceByName", "pveboss_common_face")

    self.mapSecPoints = {}
    self.mapData = {}
    self.marchData = {}
    self.tagerHeadArray = {}
    
    self.tileTable = Drequire("game.RaidSystem.map.RaidMapTileTable")
    self.cmd = require("game.RaidSystem.map.RaidMapCmd").new()

    self.container = cc.Layer:create()
    self.container:setAnchorPoint(ccp(0,0))
    self:addChild(self.container)

    self.mapNode = cc.Node:create()
    self.container:addChild(self.mapNode, 0) --tile层

    self.groundEffect = cc.Node:create()
    self.container:addChild( self.groundEffect, 1 ) --地面特效层

    self.bossNode = cc.Node:create()
    self.container:addChild(self.bossNode, 2) --boss层

    self.buildingNode = cc.Node:create()
    self.container:addChild(self.buildingNode, 3) --建筑层，主要为玩家城堡

    self.virtualBuildingNode = cc.Node:create()
    self.container:addChild(self.virtualBuildingNode, 4) --虚拟建筑层，用与添加一些虚拟建筑

    self.effectNode = cc.Node:create()
    self.container:addChild(self.effectNode, 5) --特效层

    self.blessingNode = cc.Node:create()
    self.container:addChild(self.blessingNode, 6) --boss护盾特效加持层

    self.lineNode = cc.Node:create()
    self.container:addChild(self.lineNode, 7) --行军线

    self.armyNode = cc.Node:create()
    self.container:addChild(self.armyNode, 8) --行军动画

    self.uiEffect = cc.Node:create()
    self.container:addChild(self.uiEffect, 9) --操作指示特效层

    self.m_touchDelegateView = HFViewport:call("create")
    self.m_touchDelegateView:call("setViewPortTarget", self.container)
	self.m_touchDelegateView:call("setZoomLimitationMin", 0.5)
    self.m_touchDelegateView:call("setZoomLimitationMax", 1)
    self.m_touchDelegateView:call("applyZoom", 0.5)
    self:addChild(self.m_touchDelegateView)

    local getPointCallback = function(x, y,oNum)
        local rel = self:getMarchPointByTile(x, y, false,oNum)
        return rel
    end
    

    local  getOccupNumCallback = function(x,y)
        local key = self:conversionKey(x, y)
        local d = self.mapSecPoints[key]
        local  occupyNum = "1"
        if  d ~= nil then 
            occupyNum = d.occupyNum
        else
            if self.mapData[key] ~= nil then 
                occupyNum = self.mapData[key].data.occupyNum
            end
        end
        return occupyNum
    end 
    self.lineMarchGroup = Drequire("game.RaidSystem.map.MarchGroup").new()
    self.lineMarchGroup:setNode(self.lineNode)
    self.lineMarchGroup:setArmyNode(self.armyNode)
    self.lineMarchGroup:setImage("foot64.png")
    self.lineMarchGroup:setSize(40, 40)
   
    self.lineMarchGroup:setColor(cc.c3b(133, 196, 249))
    self.lineMarchGroup:setStatusRemove(true)
    self.lineMarchGroup:setPointFunc(getPointCallback)
    self.lineMarchGroup:setTagOccupyNumFunc(getOccupNumCallback)
    self.lineMarchGroup:setKeyFunc(function(data)
        -- ----dump(data)
        return data.uuid
    end)
    self.lineMarchGroup:refresh()

    self.bossMarchGroup = Drequire("game.RaidSystem.map.MarchGroup").new()
    self.bossMarchGroup:setNode(self.blessingNode)
    self.bossMarchGroup:setArmyNode(self.armyNode)
   -- self.bossMarchGroup:setImage("pthunder128.png")
    self.bossMarchGroup:setImage("kongluo_hdx.png")
    self.bossMarchGroup:setSize(128, 128)
    self.bossMarchGroup:setStatusRemove(false)
    self.bossMarchGroup:setPointFunc(getPointCallback)
    self.bossMarchGroup:setTagOccupyNumFunc(getOccupNumCallback)
    self.bossMarchGroup:setKeyFunc(function(data)
        return self:conversionKey(data.x, data.y)
    end)
    self.bossMarchGroup:refresh()


    self.curseGroup = Drequire("game.RaidSystem.map.MarchGroup").new() --诅咒连线
    self.curseGroup:setNode(self.blessingNode)
    self.curseGroup:setArmyNode(self.armyNode)
   -- self.bossMarchGroup:setImage("pthunder128.png")
    self.curseGroup:setImage("kongluo_zzx.png")
    self.curseGroup:setSize(128, 128)
    self.curseGroup:setStatusRemove(false)
    self.curseGroup:setPointFunc(getPointCallback)
    self.curseGroup:setTagOccupyNumFunc(getOccupNumCallback)
    self.curseGroup:setKeyFunc(function(data)
        return self:conversionKey(data.x, data.y)
    end)
    self.curseGroup:refresh()


    local function onRegisterTouch(event, x, y)
        if event == "began" then
            self:onSingleTouchBegan(x, y)
        elseif event == "moved" then
            self:onSingleTouchMoved(x, y)
        else
            self:onSingleTouchEnded(x, y)
        end
    end

    local touchHandler = self:registerHandler(onRegisterTouch)
    self.m_touchDelegateView:call("setLuaTouchDelegate", touchHandler)

	registerScriptObserver(self, self.onCityMove, "RaidSystem_cityMove")
    registerScriptObserver(self, self.onMarchChange, "RaidSystem_march")
    registerScriptObserver(self, self.onAttackMonster, "RaidSystem_attackMonster") --怪物被攻打
    registerScriptObserver(self, self.onPointReflush, "RaidSystem_point_reflush")
   -- registerScriptObserver(self, self.onNewDungeonBossReturn, "pushNewDungeonBossReturn")
    gNotifierCenter:listen("pushNewDungeonBossReturn", self.onNewDungeonBossReturn, self) 

    self.TPlayerTpsNum = {75,50,25,10,5,0}
    self.TPlayerTpsState = {}
end

function RaidMap:destroy()
	unregisterScriptObserver(self, "RaidSystem_cityMove")
 
    gNotifierCenter:ignore("pushNewDungeonBossReturn", self.onNewDungeonBossReturn, self) 
	unregisterScriptObserver(self, "RaidSystem_march")
	unregisterScriptObserver(self, "RaidSystem_attackMonster")

    self.lineMarchGroup:unSchedule()
    self.bossMarchGroup:unSchedule()
    self.curseGroup:unSchedule()
end

function RaidMap:setViewportSize(size)
    -- self.m_touchDelegateView:setContentSize(size)
    -- self.m_touchDelegateView:call("setWorldBound", cc.rect(0, 0, size.width,size.height))
end


function RaidMap:onSingleTouchBegan(x, y)
   -- Dprint( "onSingleTouchBegan -- "..x..":"..y )
    self.touchPt = nil
    self.touchPt = cc.p(x, y) --self.container:convertToNodeSpace(cc.p(x, y))

    if self.uiEffect ~= nil then 
        self.uiEffect:removeAllChildren()
    end
end

function RaidMap:onSingleTouchMoved(x, y)
    -- ------dump( "onSingleTouchMoved"..x..":"..y )
end

function RaidMap:clearUIEffectLayer()
    if self.uiEffect ~= nil then 
        self.uiEffect:removeAllChildren()
    end
end

-- function RaidMap:getTileByPoint2(pt)
--     local x = pt.x
--     local y = pt.y
--     local scale = 1 --self.container:getScaleX()
--     local rMapWidth = self.mapWith * scale
--     local rMapHeight = self.mapHeight * scale
--     local tWith = self.tileWidth * scale
--     local tHeight= self.tileHeight * scale

--     local cellx = math.floor(self.tileLine - y / tHeight + x / tWith - self.tileRow / 2);
--     local celly = math.floor(self.tileLine - y / tHeight - x / tWith + self.tileRow / 2);
--     if cellx < 0 or celly < 0 or cellx > self.tileRow or celly > self.tileLine then 
--         return nil 
--     end
--     return ccp(cellx, celly)
-- end
function RaidMap:gotoTileAndShowAtk(x,y)
    self:gotoTile(x, y)
    local  cell = {}
    cell.x = x
    cell.y = y 
    if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        self:showTouchEffect(cell)
    end

    if self.uiEffect ~= nil then 
        self.uiEffect:removeAllChildren()
    end

    self:showMenuWithCell(cell)
end 
function RaidMap:onSingleTouchEnded(x, y)
  --  Dprint( "onSingleTouchEnded -- "..x..":"..y )
    local p = cc.p(x, y) --self.container:convertToNodeSpace(cc.p(x, y))
    ----dump(p)
    ----dump(self.touchPt)
    if self.touchPt and cc.pGetDistance(p, self.touchPt) < 20 then 
        -- ----dump(self.touchPt)
        ----dump(self.container:convertToNodeSpace(p))
        local clickp = self.container:convertToNodeSpace(p)
        clickp.x = clickp.x - self.tileWidth/2
        local cell = self:getTileByPoint(clickp)
        -- ----dump(cell)
        if cell == nil then return end
       -- Dprint( "onSingleTouchEnded -- "..cell.x.."_"..cell.y )
        if CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
            self:showTouchEffect(cell)
        end
        self:showMenuWithCell(cell)
    end
    self.touchPt = nil
end

function RaidMap:showMenuWithPoint(x, y)
    if self.uiEffect ~= nil then 
        self.uiEffect:removeAllChildren()
    end
    self:showMenuWithCell(ccp(tonumber(x), tonumber(y)))
end



function RaidMap:isBeTouchTags(type)-- 这里是地图点类型
    
    return  type == R(RaidMapTileType.MONSTER) or type == R(RaidMapTileType.BOSS) or type == R(RaidMapTileType.BOSS_SEPARATION) or type == R(RaidMapTileType.MONSTER_BIG)
end 


function RaidMap:findMapType(info,type)

    local infos = string.split(info,";")
    
    if #infos == 1 then 

        return info == type
    else 
        
        for _ ,v in pairs(infos) do 

            if v == type then  return true end 
        end 
    end 
   
    return false 
end 
function RaidMap:showMenuWithCell(cell)
    local key = self:conversionKey(cell.x, cell.y)  
    local d = self.mapSecPoints[key]
    if d ~= nil then 
        cell.x = d.x
        cell.y = d.y
        key = self:conversionKey(d.x, d.y)  
    end
-- "1:刷怪区域
    -- 2:玩家刷新区域
    -- 3:出生点
    -- 4:坦克位置
    -- 5：障碍点"
    --根据mapinfo来判断是否展示菜单
    local mapinfo = self:findMapInfo(cell.x, cell.y)
    if mapinfo.type == "5" or mapinfo.type == "3" then 
        return
    end
    -- if  mapinfo.type == "3" then  --这里暂时测试用，后面需要修改回来
    --     return
    -- end
    ------dump( key )
    ------dump(  self.mapData[key] )
    --判断当前点的位置上是否有其他玩家
    if self.mapData[key] ~= nil then 
        if  not self:isBeTouchTags(self.mapData[key].data.type) then 
            return
        end
    end

    --功能代码，此处应该弹出菜单，先实现其对应的两个功能
    --如果地图点为空，则执行迁城
    --如果地图点为boss，则执行出征
    --这里后续地块超过12 要注意 判断方式 
  
   -- if self.mapData[key] == nil and self:canMoveCity() and  self:findMapType(mapinfo.type,"2")  then 
   if self.mapData[key] == nil  and  self:findMapType(mapinfo.type,"2")  then 
        --点击有效，处理显示菜单
        local p = self:showTouchEffect(cell)
        local menu =  Drequire("game.AtlantisBossRaid.battle.AtlantisBossMoveCityMenu"):create(self, 1, cell.x, cell.y)
        local s = self.touchEffect:getContentSize()
        menu:setPosition( p)--ccp( p.x + s.width/2, p.y+s.height/2 ) )
        -- menu:setPosition( self:getPointByTile(cell.x, cell.y, false) )
        self.uiEffect:addChild( menu )
    else
        --判断，如果点信息是boss或者小怪，则出征
        ------dump(  self.mapData[key] )
        if self:canMarch() and self.mapData[key]~=nil and 
          (self:isBeTouchTags(self.mapData[key].data.type)) then 
            --点击有效，处理显示菜单
            local p = self:showTouchEffect(cell)
            local menu =  Drequire("game.AtlantisBossRaid.battle.AtlantisBossMoveCityMenu"):create(self, 2, cell.x, cell.y)
            local s = self.touchEffect:getContentSize()
            menu:setPosition( p) --ccp( p.x + s.width/2, p.y+s.height/2 ) )
            -- menu:setPosition( self:getPointByTile(cell.x, cell.y, false) )
            self.uiEffect:addChild( menu )
        end
    end
end

function RaidMap:updateMapTiledBuff(mapInfo) --更新地图上buff 只需要一次
     
    if not mapInfo then return end 

    for k, v in pairs(mapInfo) do
        if v.buffFlag and v.buffFlag == "1" then 
            local atlasfile = "sk_kongluo_shgh_face.atlas"
			local jsonfile = "sk_kongluo_shgh_face.json"
			local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
			if beAttackSelfEffect then
				local p = self:getPointByTile(tonumber(v.x), tonumber(v.y) ,false)
				beAttackSelfEffect:setPosition( p )
				self.groundEffect:addChild(beAttackSelfEffect)
				beAttackSelfEffect:setAnimation(0, "animation", true)
				-- beAttackSelfEffect:stopAllActions()
				-- beAttackSelfEffect:runAction(utils.getDelayAction(animTime, function (  )
				-- 	beAttackSelfEffect:removeFromParent()
				--end))
			end
        end
    end
end

function RaidMap:setWorldGetCallback(callback)
    self.worldGetCallback = callback
end

--显示菜单
function RaidMap:showTouchEffect(pt)
    self.touchEffect = CCLoadSprite:createSprite("world_tile_white.png");
    -- self.touchEffect:setAnchorPoint(ccp(0.5, 0))
    local key = self:conversionKey(pt.x, pt.y)
    local d = self.mapSecPoints[key]
    -- ----dump( pt )
    -- ----dump( self.mapSecPoints )
    local orx = pt.x 
    local ory = pt.y
    local occupyNum = "1"
    if  d ~= nil then 
        occupyNum = d.occupyNum
        orx = d.x
        ory = d.y
    else
        if self.mapData[key] ~= nil then 
            occupyNum = self.mapData[key].data.occupyNum
        end
    end
    
    local p = self:getPointByTile(orx, ory, false)
    if occupyNum == "9" then 
        -- p.x = p.x - self.tileWidth
        self.touchEffect:setScale(3)
       -- self.touchEffect:setPosition(p)
    end
    if occupyNum == "4" then 
        -- p.x = p.x - self.tileWidth/2
        self.touchEffect:setScale(2)
       

    end

    self.touchEffect:setPosition(p)
    self.touchEffect:setOpacity(128)
    self.uiEffect:addChild( self.touchEffect )
    return p
end

function RaidMap:setMap(mapFileName, tileRow, tileLine, tileWidth, tileHeight, raidId, mapConfigName, bound,mapGroup)
    mapFileName =  "dresource/" .. mapFileName
    local mapFullpath = cc.FileUtils:getInstance():fullPathForFilename(mapFileName)
    local map = cc.TMXTiledMap:createNeedLoop(mapFullpath)
    if map == nil then 
        Dprint("tiledMap create faild: "..mapFullpath)
        return
    end


    -- local launchFrame = CCLoadSprite:call("createScale9Sprite", "kongluo_boss_mapBg.png");
	-- launchFrame:setInsetBottom(10)
	-- launchFrame:setInsetLeft(10)
	-- launchFrame:setInsetRight(10)
	-- launchFrame:setInsetTop(19)
	-- launchFrame:setAnchorPoint(ccp(0.5, 1))
	-- launchFrame:setPosition(cc.p(viewSize.width / 2, viewSize.height + offsetY))
	-- launchFrame:setContentSize(cc.size(500, launchHeight + 20))
	-- self:addChild(launchFrame,-1)
	--launchFrame:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))


    self.tileRow = tileRow
    self.tileLine = tileLine
    self.tileWidth = tileWidth
    self.tileHeight = tileHeight
    self.mapWith = tileRow * tileWidth
    self.mapHeight = tileLine * tileHeight

    local winSize = self:getContentSize()--cc.Director:getInstance():getIFWinSize()
	self.m_touchDelegateView:call("setZoomLimitationMin", 0.5 ) --winSize.height / self.mapHeight)
	self.m_touchDelegateView:call("setWorldBound", bound)
    self.m_touchDelegateView:call("applyZoom", 0.5)
     

    -- map:setPositionX(256*-3)
    -- map:setPositionY(128*2)
    self.mapNode:removeAllChildren()
    self.mapNode:addChild(map)
    map:updateAllMap()

    self.raidId = raidId
    local callback = function(tbl)
        ------dump(tbl)
        self:showTiles(tbl)
        if self.worldGetCallback ~= nil then 
            self.worldGetCallback(tbl)
        end
    end
    self.cmd:worldGet(raidId, callback)
    
    --加载地图的属性配置
    self:initMapInfo(mapConfigName,mapGroup)
    
    -- local iconSpr = CCLoadSprite:createSprite( "bg_xuetiao_hong.png" )
    -- iconSpr:setAnchorPoint(0, 0)
    -- iconSpr:setPositionX( 256 * 15 )
    -- iconSpr:setPositionY( 0 )
    -- self.mapNode:addChild(iconSpr, 100)
end

function RaidMap:initMapInfo(mapConfigName,mapGroup)
    local config = luaXmlController:getGroupByKey(mapConfigName)
    local  realmapGroup = mapGroup or "2" --这里容错处理要随战场变化修改
    self.mapConfig = {}
    for _, v in pairs(config) do

        if v.group == realmapGroup then
            self.mapConfig[v.pos] = v
        end 
    end
end

function RaidMap:findMapInfo(cellx, celly)
    if self.mapConfig == nil then return nil end
    local key = cellx..","..celly
    return self.mapConfig[key]
end

function RaidMap:getTileByPoint(pt)
    -- local x = math.abs(self.container:getPositionX()) + pt.x
    -- local y = math.abs(self.container:getPositionY()) + pt.y
    local x = pt.x
    local y = pt.y
    local scale = 1 -- self.container:getScaleX()
    local rMapWidth = self.mapWith * scale
    local rMapHeight = self.mapHeight * scale
    local tWith = self.tileWidth * scale
    local tHeight= self.tileHeight * scale

    local cellx = math.floor(self.tileLine - y / tHeight + x / tWith - self.tileRow / 2)
    local celly = math.floor(self.tileLine - y / tHeight - x / tWith + self.tileRow / 2)

    -- local key = self:conversionKey(cellx, celly)  
    -- local d = self.mapSecPoints[key]
    -- if d ~= nil then 
    --     cellx = d.x
    --     celly = d.y
    -- end

    if cellx < 0 or celly < 0 or cellx >= self.tileRow or celly >= self.tileLine then 
        return nil 
    end
    return ccp(cellx, celly)
end

function RaidMap:getMarchPointByTile(cellx, celly, hasScale,oNum) --上面有单独计算行军线的方法，需要同步修改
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
    local occupyNum = oNum or "1"
    local key = self:conversionKey(cellx, celly)
    local d = self.mapSecPoints[key]
    if  d ~= nil then 
        occupyNum = d.occupyNum
        
        cellx = d.x
        celly = d.y
    else
        if self.mapData[key] ~= nil then 
            occupyNum = self.mapData[key].data.occupyNum
        end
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

function RaidMap:getPointByTile(cellx, celly, hasScale) --上面有单独计算行军线的方法，需要同步修改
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
    local d = self.mapSecPoints[key]
    if  d ~= nil then 
        occupyNum = d.occupyNum
        
        cellx = tonumber(d.x)
        celly = tonumber(d.y)
    else
        if self.mapData[key] ~= nil then 
            occupyNum = self.mapData[key].data.occupyNum
        end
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

function RaidMap:gotoTile(cellx, celly)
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
--地块信息折这里需要加bbuff 
function RaidMap:showTiles(tbl)
    ------dump(tbl)
    for _, v in pairs(tbl.info) do
        -- ------dump(v.citySkin)
        self:showTile(v, false)
    end
    if tbl.marchInfo ~= nil then 
        for _, v in pairs(tbl.marchInfo) do
            self.lineMarchGroup:addMarch(v)
        end
    end
    gNotifierCenter:trigger("MSG_UPDATE_HEADIMAGE")
end

function RaidMap:showTile(data, playBirthAnim)
    -- ------dump(data)
    -- ------dump(data.citySkin)
    if data == nil then return end

     --添加先找一下点上有没有怪 
    
    
    local tileTableAction = self.tileTable[data.type]
    if tileTableAction == nil then return end
    if tileTableAction.UnderNodeAddFiles ~= nil then 
        for _, v in pairs(tileTableAction.UnderNodeAddFiles) do
            Drequire(v)
        end
    end
    if tileTableAction.AddUnderNodeFunc ~= nil then  --添加建筑
        local node = tileTableAction.AddUnderNodeFunc(self, data, playBirthAnim)
        if node ~= nil then 
        
            local d = {}
            d.data = data
            local  oCtl =  require("game.AtlantisBossRaid.battle.raidObjectCtl"):new(node)
            d.oCtl = oCtl
            d.key = self:conversionKey(data.x, data.y) 
            
            local isKey = self:conversionKey(data.x, data.y) 
            local tNode = self.mapData[isKey]
            if   tNode and   self:isMonsterAndBoss(tNode.data.type)then   
                Dprint("@@@@添加怪物时，为删除"..isKey)
                tNode.node:stopAllActions()
                tNode.node:removeFromParent()
       
                local tmpData = {}
                tmpData.type = tNode.data.type
                tmpData.masterId = tNode.data.monsterId 
                tmpData.x = tNode.data.x
                tmpData.y = tNode.data.y
                self:rmOccupyNumWithoutOne(tNode.data)         
            end 

            self.mapData[d.key] = d
            d.node = node
            self:AddOccupyNumWithoutOne(data)
            

            -- if  self:isMonsterAndBoss(data.type) then  --添加头像 
            --     local tmpData = {}
            --      tmpData.type = data.type
            --      tmpData.masterId = data.monsterId 
            --      tmpData.x = data.x
            --      tmpData.y = data.y
            --      self:addTagersArray(tmpData)
            -- end  

        end
    end

   
end

--是否可迁城
function RaidMap:canMoveCity()

    

    if self.moveCdEndTime == nil then return true end
    if self.moveCdEndTime < getTimeStamp() then 
        return true
    end
    return false
end

--是否可以出征
function RaidMap:canMarch()
    return self.canMarchAction == true
end

--迁城
function RaidMap:MoveCity(x,y)
    --  if not self:canMoveCity() then  
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("52585091"))
    --     return 
    --  end 
    self.cmd:MoveCity(self.raidId,  x, y, function(tbl)
        ------dump("迁城成功，锁定操作，等待推送")
        ------dump(tbl )
        if tbl.success ==  "1" then 
            --迁城成功，锁定操作，等待推送
        end
    end)
end

function RaidMap:checkMap()
    for  k,v in pairs(self.mapData) do 
         local tmpKey =    self:conversionKey(v.data.x, v.data.y)
        if tmpKey  == k then 
        else 
           Dprint("@@@@@@@@")
        end 
    end 
end 
function RaidMap:reSpriteByType(type)

    for  k,v in pairs(self.mapData) do 
        if v.node.data.type == type then 
            self:rmPlayer(v.node.data.x, v.node.data.y)
        end 
    end 
end 
function RaidMap:onChangeMove(od,nd)

    
    local key = self:conversionKey(od.x, od.y)
    local tile = self.mapData[key]
    local newkey = self:conversionKey(nd.x, nd.y)
    
    if not tile then  return end
    if key == newkey then  --boss没换位置，就播放个出现
        if tile.node ~= nil then
            tile.node:playeActionEndCallBack(nil,"skillconfig2") --换完为止波哥动画
        end 
        return 
    end 
    local newP = self:getPointByTile(tonumber(nd.x), tonumber(nd.y), false)
    
    
    self:rmOccupyNumWithoutOne(tile.data)

    if tile.node ~= nil then 
     tile.node:setPosition(newP)
    end 

   -- self:checkMap()
    self.mapData[key] = nil   --切换boss时注意坐标切换
    tile.data.x  = nd.x
    tile.data.y  = nd.y
    self.mapData[newkey] = tile
   
    if tile.node ~= nil then 
        tile.node:udpateEnemyName()
    end 
    --self:checkMap()
    self:AddOccupyNumWithoutOne(tile.data)
  --  self:onChangePointSecond(od,nd,tile.data.occupyNum,tile.data)

    if tile.node ~= nil then
        tile.node:playeActionEndCallBack(nil,"skillconfig2") --换完为止波哥动画
    end 
    
  --  Dprint("@@@替换boss结束")
end 

function  RaidMap:getMasterHead()
    local  head = {}

    for _,v in pairs(self.mapData) do 
        
        if self:isMonsterAndBoss(v.data.type) then 
            if not  head[v.data.type] then
                head[v.data.type] = {}
            end 
            local d = {}
            d.x = v.data.x 
            d.y = v.data.y 
            d.type = v.data.type
            d.monsterId = v.data.monsterId
            table.insert(head[v.data.type],d)
        end 
    end 
    
    return head
end 
-- function RaidMap:onChangePointSecond(od,nd,occupyNum,newData) --od

--     local data = od
--     -- if  self.mapSecPoints[od.x.."_"..od.y] then  --这里是个坑，负点中加入了住点信息，因此得交换一把
--     --     self.mapSecPoints[od.x.."_"..od.y] = nil 
--     --     self.mapSecPoints[nd.x.."_"..nd.y] = newData 
--     -- end 
--     if occupyNum == "9" then 
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = nil 
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-2)] = nil
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = nil
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = nil
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-2)] = nil
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y)] = nil
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-1)] = nil
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-2)] = nil
--     elseif occupyNum == "4" then 
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = nil
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = nil
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = nil
--     end
    

--     local data  = nd
--     if occupyNum == "9" then 
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = newData 
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-2)] = newData
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = newData
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = newData
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-2)] = newData
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y)] = newData
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-1)] = newData
--         self.mapSecPoints[tonumber(data.x-2).."_"..tonumber(data.y-2)] = newData
--     elseif occupyNum == "4" then 
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y-1)] = newData
--         self.mapSecPoints[tonumber(data.x).."_"..tonumber(data.y-1)] = newData
--         self.mapSecPoints[tonumber(data.x-1).."_"..tonumber(data.y)] = newData
--     end

--     self.mapSecPoints[od.x.."_"..od.y] = nil  --主点替换
--     self.mapSecPoints[nd.x.."_"..nd.y] = newData 
-- end 
--迁城操作
function RaidMap:onCityMove()
    local data = RaidSystem.getInstance().cityMoveData
    ------dump("迁城操作")
    ------dump( data )
    local key = self:conversionKey(data.oldPointX, data.oldPointY)
    local d = self.mapData[key]
    --玩家迁城时，移除其身上的所有行军
    if data.moveUid ~= nil then 
        self.bossMarchGroup:rmMarchWithUid(data.moveUid)
    end

    if d == nil and CCCommonUtilsForLua:isFunOpenByKey("AtlantisBossRaid_debug") then 
        --dump("迁城出问题了！")
        --dump(data)
        --dump(self.mapData)
    end

    if d ~= nil then 
        local tile = self.mapData[key]

        
        local newkey = self:conversionKey(data.nowPointX, data.nowPointY)
         
        local od = {}
        od.x = data.oldPointX
        od.y =  data.oldPointY  
        
 
        local  curesTags =  self:daltetCures(od)

        self.mapData[key] = nil 
        self.mapData[newkey] = tile 
        d.data.x = data.nowPointX
        d.data.y = data.nowPointY

        local callback = function(node, tx, ty )
            local newP = self:getPointByTile(tonumber(tx), tonumber(ty), false)
            node:setPosition(newP)
            self:sortBuildings()
             
            local nd = {}
            nd.x = data.nowPointX
            nd.y = data.nowPointY
            if data.isSafe ~= "1" and data.haveCallTheRoll == "1" then 
                self:updateReleaserInfo2(nd,curesTags)
            end 
            gNotifierCenter:trigger("MSG_VIVE_CURSE",nd) 
        end
        if data.isSafe == "1" then --城堡死亡
            if PlayerInfoController:getUid() ~= data.moveUid then
                d.node:playDeathEffect(callback, tonumber(data.cdEndTime), data.nowPointX, data.nowPointY)
            else
                d.node:playDeathEffect(callback, nil, data.nowPointX, data.nowPointY)
            end
        else --城堡移动
            --todo 接下来要根据玩家的uid来确定玩家迁城的cd时间，并锁定操作
            -- if PlayerInfoController:getUid() == data.moveUid then --当前玩家自己移动了
            --     self.moveCdEndTime = self:msTos(data.cdEndTime)
            --     d.node:playMoveEffect(callback)
            -- else
            --     callback()
            -- end
            --所有玩家移动，都要播放动画
            if data.cdEndTime ~= nil and PlayerInfoController:getUid() == data.moveUid then 
                self.moveCdEndTime = self:msTos(data.cdEndTime)
            end
            d.node:playMoveEffect(callback, data.nowPointX, data.nowPointY)
        end
    end
end

--出征
function RaidMap:March(x,y)
    self.cmd:march(self.raidId,  x, y, function(tbl)
        ----dump("出征")
        ----dump(tbl)
        self.lineMarchGroup:addMarch( tbl )
        CCSafeNotificationCenter:postNotification("RaidSystem_map_march")
    end)
end

function RaidMap:onMarchChange()
    ----dump("出征队列变化")
    ----dump( RaidSystem.getInstance().marchData )
    self.lineMarchGroup:addMarch(RaidSystem.getInstance().marchData)
end

--怪物被攻打推送
function RaidMap:onAttackMonster()
    local data = RaidSystem.getInstance().attackMonsterData
    self:beAttack(data.targetPointX, data.targetPointY, data.attackHurt, data.nowHp,data.crit)
end


function RaidMap:playMonsterAttackAnim(cellx,celly)
    local obj = self.mapData[self:conversionKey(cellx, celly)]
    if obj ~= nil then
        obj.node:playAttackAnim()
    end
end

--地图单点推送
function RaidMap:onPointReflush()
    local data = RaidSystem.getInstance().pointData
    self:showTile(data.info)
end

--boss归位
function RaidMap:onNewDungeonBossReturn(tbl)

    if tbl then 
      local od = {}
      od.x = tbl.oldX 
      od.y = tbl.oldY 

      local nd = {}
      nd.x = tbl.newX 
      nd.y = tbl.newY 

      local key = self:conversionKey(od.x, od.y)
      local d = self.mapData[key]
      if d ~= nil then  --先播消失 然后换位置
        d.node:playeActionEndCallBack(function() 
            self:onChangeMove(od,nd)
        end ,"skillconfig1",false) 
      end 
   
    end 
end 

function RaidMap:findTileCellXYByUID(uid)
    for _, v in pairs(self.mapData) do
        if v.data.uid == uid then 
            return ccp(tonumber(v.data.x), tonumber(v.data.y))
        end
    end
    return nil
end

function RaidMap:searchBoss()
    for _, v in pairs(self.mapData) do
        if v.data.type == "3" then
            return v.data
        end
    end
end 

--搜索小怪或者boss boss分身需要特殊处理 这里先不做处理
function RaidMap:searchMonsterAndBoss()
    ------dump( self.mapData )
    local monsters = {}
    for _, v in pairs(self.mapData) do
        if self:isMonster(v.data.type,true) then 
            table.insert(monsters, v)
        end
    end
    if #monsters <= 0 then 
        for _, v in pairs(self.mapData) do
            if v.data.type == "3" then
                return v
            end
        end
    else
        local idx = math.random(1, #monsters)
        return monsters[idx]
    end
end
function RaidMap:setTempData(d,key,value)
    local obj = self.mapData[self:conversionKey(d.x, d.y)]
    
      if  obj~= nil  then 
        obj.oCtl:setCraftData(key,value)
      end 
end 

--转阶段专用 
function RaidMap:updateBossBySkillChangeAndPos(od,nd)
  
    self.cmd:worldDetail(self.raidId,  nd.x,nd.y, function(tbl)
        --dump(tbl)
        if tbl.info ~= nil  then 
             
            local obj = self.mapData[self:conversionKey(od.x, od.y)]

            if  obj~= nil  then  --这里如果不好用改成update 
                self:rmBossBlessing(obj.data)
                self:rmPlayer(obj.data.x, obj.data.y)
            end

            self:showTile(tbl.info, false)
            
            gNotifierCenter:trigger("MSG_CLEAN_SKILLGROUP") 

            local  ctl =  require("game.AtlantisBossRaid.battle.BattleController").getInstance()
            ctl:getBaseInfo() 

        end
    end)
    
end 
--转阶段专用 
function RaidMap:updateBossBySkillChange(d)
  
    self.cmd:worldDetail(self.raidId,  d.x,d.y, function(tbl)
        --dump(tbl)
        if tbl.info ~= nil  then 
             
            local obj = self.mapData[self:conversionKey(d.x, d.y)]

            if  obj~= nil  then  --这里如果不好用改成update 
                self:rmBossBlessing(obj.data)
                self:rmPlayer(obj.data.x, obj.data.y)
            end

            self:showTile(tbl.info, false)
            
            gNotifierCenter:trigger("MSG_CLEAN_SKILLGROUP") 

            local  ctl =  require("game.AtlantisBossRaid.battle.BattleController").getInstance()
            ctl:getBaseInfo() 

        end
    end)
    
end 
function RaidMap:addMonster(d)
    local obj = self.mapData[self:conversionKey(d.x, d.y)]

    if  obj~= nil  then 
        self:rmBossBlessing(obj.data)
        self:rmPlayer(obj.data.x, obj.data.y)
    end 


    self.cmd:worldDetail(self.raidId,  d.x,d.y, function(tbl)
        --dump(tbl)
        if tbl.info ~= nil  then 
            
            self:showTile(tbl.info, false)
        end

    end)
end  


function RaidMap:removeMonsterPlayAction(d,callback) --移除怪物 
    local obj = self.mapData[self:conversionKey(d.x, d.y)]
    if obj ~= nil then
        obj.node:deathSpinePlay(function() 
             self:playZZ(d)
             self:removeMonster(d,callback)
             gNotifierCenter:trigger("MSG_UPDATE_HEADIMAGE")
         end)
    end 
    
end 
function RaidMap:removeMonster(d,callback) --移除怪物 

    local obj = self.mapData[self:conversionKey(d.x, d.y)]
    if obj ~= nil then
        obj.node:playeActionEndCallBack(function()
            self:rmBossBlessing(obj.data)
            self:rmPlayer(obj.data.x, obj.data.y)
            if callback then 
                callback()
            end 
        end, nil)
    end 
end 


function RaidMap:beAttack(cellx,celly, subHp, nowHp,crit)
    local obj = self.mapData[self:conversionKey(cellx, celly)]
    if obj ~= nil then
        if self:isMonster(obj.data.type)  then 
            obj.node:setDeathCallback(function(x,y)
                self:rmBossBlessing(obj.data)
                self:rmPlayer(obj.data.x, obj.data.y,nil,true)
            end)
        end
        obj.node:beAttack(subHp, nowHp,crit)
    end
    --如果小怪都死了，那么护罩消失
    if not self:hasMonster() then
        CCSafeNotificationCenter:postNotification("RaidSystem_onlyBoss")
        local obj = self.mapData[self.bossKey]
        if obj ~= nil then
            obj.node:hideShield()
        end
    end
end

function RaidMap:isMonsterAndBoss(type) --是否排除分身
   
    return  type == R(RaidMapTileType.MONSTER)  or type == R(RaidMapTileType.BOSS_SEPARATION) or type == R(RaidMapTileType.MONSTER_BIG) or type == R(RaidMapTileType.BOSS)
end   

function RaidMap:isMonster(type,isDeleteBMaster) --是否排除分身
    if isDeleteBMaster == true then 
        return type == R(RaidMapTileType.MONSTER) or type == R(RaidMapTileType.MONSTER_BIG)
    end 
    return  type == R(RaidMapTileType.MONSTER)  or type == R(RaidMapTileType.BOSS_SEPARATION) or type == R(RaidMapTileType.MONSTER_BIG)
end   
--当有生成小怪的技能时，先调用次操作，将已有的小怪过滤一遍，看是否有已死亡但是未消失的小怪
function RaidMap:updateAllMonster()
    for _,v in pairs(self.mapData) do 
        if   self:isMonster(v.data.type)  then
            --dump("确认点")
            self.cmd:worldDetail(self.raidId,  v.data.x, v.data.y, function(tbl)
                --dump(tbl)
                if tbl.info==nil or tbl.info.type == nil or tbl.info.type == "0" then 
                    self:beAttack(v.data.x, v.data.y, 0, 0 )
                end
            end)
        end
    end
end

function RaidMap:setHpWithUid(uid, hp)
    for _, v in pairs(self.mapData) do
        if v.data.uid == uid then 
            v.node:setHp(hp)
            return
        end
    end
end

function RaidMap:hasMonster()
    for _,v in pairs(self.mapData) do
      --  R(RaidMapTileType.MONSTER_BIG)
      --  if  self:isMonster(v.data.type,true) and tonumber(v.data.hp) > 0 then 
      if  v.data.type == R(RaidMapTileType.MONSTER_BIG)  and tonumber(v.data.hp) > 0 then  --这里是守护怪 
            return true
        end
    end
    return false
end

function RaidMap:setCityTileHp(cellx, celly, hp)
    local key = self:conversionKey(cellx, celly)
    local obj = self.mapData[key]
    if obj ~= nil then
        obj.node:setHp(hp)
    end
end

function RaidMap:rmPlayer(cellx, celly, uid,isClean)
    local key = self:conversionKey(cellx, celly)
    local obj = self.mapData[key]
    if obj then
        obj.node:deleteCurseTime()
        obj.node:stopAllActions()
        obj.node:removeFromParent()
        local dd  = {}
        dd.x = cellx
        dd.y = celly

        if  self:isMonsterAndBoss(obj.data.type) then 
            local tmpData = {}
            tmpData.type = obj.data.type
            tmpData.masterId = obj.data.monsterId 
            tmpData.x = cellx
            tmpData.y = celly

            local s = {} 
            s.sType = tostring(6)
            s.range = 2

        
           

            if obj.data.type == R(RaidMapTileType.MONSTER) then 
                self:deleteReleaserInfo(tmpData,s) --怪物死亡后，移除他对应的新军
            end 
          
        end 
        self:rmOccupyNumWithoutOne(obj.data)
    end
    self.mapData[key] = nil

    if isClean then 
        gNotifierCenter:trigger("MSG_UPDATE_HEADIMAGE")
    end     
    --玩家退出时移除身上所有的行军线
    if uid ~= nil then 
        self.bossMarchGroup:rmMarchWithUid(uid)
    end
   
end

function RaidMap:searchEmptyTilesWithType(type)
    local tiles = {}
    for _, v in pairs(self.mapConfig) do
        if v.type == type then 
            local xy = string.split(v.pos, ",")
            local key = self:conversionKey(xy[1], xy[2])
            if self.mapData[key] == nil then 
                table.insert(tiles, xy)
            end
        end
    end
    return tiles
end

function RaidMap:searchRandomEmptyTileWithType(type)
    local rel = self:searchEmptyTilesWithType(type)
    local idx = math.random(1, #rel)
    return rel[idx]
end

function RaidMap:conversionKey(cellx, celly)
    return cellx.."_"..celly
end

function RaidMap:deleteLineRollCall(DR,DT)  --DR 释放技能的人 DT -- 释放目标

    local  march =  {}
    local rKey = self:conversionKey(DR.x, DR.y)
    local tKey = self:conversionKey(DT.x, DT.y)
    march.x = rKey
    march.y = tKey
  --  gNotifierCenter:trigger("MSG_VIVE_CURSE",DT)  
   self.curseGroup:rmMarch(march)
end 


function RaidMap:addLineRollCall(DR,DT)

     local  march =  {}
     march.startPointX = DR.x 
     march.startPointY = DR.y 
     march.targetPointX = DT.x
     march.targetPointY = DT.y

     local rKey = self:conversionKey(DR.x, DR.y)
     local tKey = self:conversionKey(DT.x, DT.y)
     march.x = rKey
     march.y = tKey
   --  
    self.curseGroup:addMarch(march)
end 


function RaidMap:playZZ(rd)
    local rKey = self:conversionKey(rd.x, rd.y)
    local obj = self.mapData[rKey]
    if obj ~= nil then
       local  dCraft =  obj.oCtl:getCraftData("6") 

       if not dCraft then  return end 
       local tagter = dCraft.tagters[1]  --目前

       self:playZZSpine(tagter,2)
    end 
end 
function RaidMap:playZZSpine(d,range)
    local cx =  tonumber( d.x )
    local cy =  tonumber( d.y ) 

    local  cxMin  = cx - range < 0  and 0 or cx - range
    local  cxMax  =  cx + range <  self.tileRow  and cx + range or self.tileRow - 1
 
    local  cyMin  = cy - range < 0  and 0 or cy - range
    local  cyMax  =  cy + range <  self.tileLine  and cy + range or self.tileLine -1
     
    local playEffect =  function(x,y) 
        local _animationObj = utils.createSpineAnimation("sk_kongluo_xgzz_face.atlas", "sk_kongluo_xgzz_face.json")
        if _animationObj then
            local p = self:getPointByTile(tonumber(x), tonumber(y) ,false)
            _animationObj:setPosition( p )
            self.effectNode:addChild(_animationObj)

            _animationObj:setAnimation(0, "animation", false)
            local animTime = _animationObj:call("getAnimationDuration", "animation")
            _animationObj:runAction(utils.getDelayAction(animTime, function (  )
                _animationObj:removeFromParent()
            end))
        end
    end 
    for  r = cxMin  , cxMax do 
        for   l = cyMin  , cyMax do
                playEffect(r,l)
        end  
    end 

end  
function RaidMap:deleteReleaserInfo(DR,data)
    local rKey = self:conversionKey(DR.x, DR.y)
    local obj = self.mapData[rKey]
    if obj ~= nil then
       local  dCraft =  obj.oCtl:getCraftData(data.sType) 

       if not dCraft then  return end 
       local tagter = dCraft.tagters[1]  --目前技能目标只有一个


     
       local prefix = self:getSinglePrefix(DR,tagter)
       self:deleteEffectToTiled(tagter,prefix,dCraft.range,true)
       obj.oCtl:cleanCraftData(data.sType)
       self:deleteLineRollCall(DR,tagter)
       local tKey = self:conversionKey(tagter.x, tagter.y)
       local tobj = self.mapData[tKey] --存储一下谁在谁在我真身上放了技能， 死亡后 需要清楚
       if tobj ~= nil then  --删除玩家身上信息
          tobj.oCtl:deleteCraftTages(data.sType,DR)
          gNotifierCenter:trigger("MSG_VIVE_CURSE",tagter)  

          local  craft =  tobj.oCtl:getCraftData(data.sType)

          if craft and craft.tagters  then 
            if #craft.tagters > 0 then 
               
            else
                tobj.node:deleteCurseTime() --只有玩家身上没有点名怪了再清除
            end 
           
          else 
            tobj.node:deleteCurseTime()
          end
       end
       
    end 
   
end 
function RaidMap:onExit()

    for _,v in pairs(self.mapData) do 
        
        if v and v.node then 
            v.node:deleteCurseTime()
        end 
    end 
end  

function  RaidMap:isMySelfForMap(d)-- if   then ()
    -- body
    local tKey = self:conversionKey(d.x, d.y)
    local tobj = self.mapData[tKey] 

    if tobj ~= nil then 
        
        return tobj.data.uid  == PlayerInfoController:getUid()
    end 

    return false 
end

function RaidMap:isViewCurse(d)
    local tKey = self:conversionKey(d.x, d.y)
    local tobj = self.mapData[tKey] 
     
    if tobj ~= nil then  --不等于玩家自身 返回false 
    
            local skType = tostring(6)
            local  dCraft =  tobj.oCtl:getCraftData(skType) 

            if not dCraft then  
                return false 
            end 

            local tagters = dCraft.tagters
            if not tagters then  
                return false 
            end 

            return  #tagters > 0
    end 
     
    return false 
end 
function RaidMap:updateReleaserInfo2(newDT,data) --从新添加一组新的

    if   not data then return end 
   
    if  #data == 0 then return end 
    
    local tKey = self:conversionKey(newDT.x, newDT.y)
    local tobj = self.mapData[tKey] --存储一下谁在谁在我真身上放了技能， 死亡后 需要清楚
    if tobj ~= nil then

        local skType = tostring(6)
        tobj.oCtl:cleanCraftData(skType) 
        tobj.oCtl:setCraftData(skType,2)
    
        local  dCraft =  tobj.oCtl:getCraftData(skType) 

        for k,dr in pairs(data) do 
            tobj.oCtl:addCraftTages(skType,dr)
            self:addLineRollCall(dr,newDT)
            local prefix = self:getSinglePrefix(dr,newDT)
            self:addEffectToTiled(newDT,prefix,dCraft.range)
         end

         for k,dr in pairs(data) do 
            local drKey =  self:conversionKey(dr.x, dr.y)
            local drobj = self.mapData[drKey]
            if drobj  then 
                local  dCraft =  drobj.oCtl:cleanCraftData(skType) 
                drobj.oCtl:setCraftData(skType,2)
                drobj.oCtl:addCraftTages(skType,newDT)
            end 
         end

         gNotifierCenter:trigger("MSG_VIVE_CURSE",newDT) 

    end 
end 
function RaidMap:daltetCures(DT) --只删除玩家身上的效果 
    local tKey = self:conversionKey(DT.x, DT.y)
    local tobj = self.mapData[tKey] --存储一下谁在谁在我真身上放了技能， 死亡后 需要清楚

    local reTagters = {}
    if tobj ~= nil then

        local skType = tostring(6)
        local  dCraft =  tobj.oCtl:getCraftData(skType) --这里先写死，后期考遍历完成 
         if not dCraft then  return end 

         local tagters = dCraft.tagters
         if not tagters then  return reTagters end 
        
         --删除效果 
         for k,dr in pairs(tagters) do 

            local dKey = self:conversionKey(dr.x, dr.y)
            local dobj = self.mapData[dKey] --存储一下谁在谁在我真身上放了技能， 死亡后 需要清楚
            
            if dobj then 
                table.insert(reTagters,dr)
            end 
           
            self:deleteLineRollCall(dr,DT)
            local prefix = self:getSinglePrefix(dr,DT)
            self:deleteEffectToTiled(DT,prefix,dCraft.range,false)
         end
         tobj.oCtl:cleanCraftData(skType)
    end
   
    return reTagters
end 
--技能信息挂在到目标
function RaidMap:addReleaserInfo(DR,DT,data)

    local rKey = self:conversionKey(DR.x, DR.y)
    local tKey = self:conversionKey(DT.x, DT.y)
    local range = data.range or 1
    local robj = self.mapData[rKey]
    if robj ~= nil then
        robj.oCtl:setCraftData(data.sType,range) -- 技能范围存储
        robj.oCtl:addCraftTages(data.sType,DT) -- 把释放的目标和技能村起来
        
    end
    

    local tobj = self.mapData[tKey] --存储一下谁在谁在我真身上放了技能， 死亡后 需要清楚
    if tobj ~= nil then
        tobj.oCtl:setCraftData(data.sType,range) -- 技能范围存储
        tobj.oCtl:addCraftTages(data.sType,DR) -- 把释放技能的人存起来
        if tobj.node then 
            tobj.node:addCurseTime(DT.cdEndTime) 
        end 
    end

    self:addLineRollCall(DR,DT)
    local prefix = self:getSinglePrefix(DR,DT)
    self:addEffectToTiled(DT,prefix,range)
    
    gNotifierCenter:trigger("MSG_VIVE_CURSE",DT)
    
end 

function RaidMap:getSinglePrefix(DR,DT)
   local name  = DR.x .."_"..DR.y.."|"..DT.x.."_"..DT.y 

   return name 
end 

function RaidMap:deleteEffectToTiled(d,prefix,range,isEffect)

    local cx =  tonumber( d.x )
    local cy =  tonumber( d.y ) 
  --  self.tileRow = tileRow
   --  self.tileLine
    local  cxMin  = cx - range < 0  and 0 or cx - range
    local  cxMax  =  cx + range <  self.tileRow  and cx + range or self.tileRow - 1
 
    local  cyMin  = cy - range < 0  and 0 or cy - range
    local  cyMax  =  cy + range <  self.tileLine  and cy + range or self.tileLine -1
     
    -- local playEffect =  function(x,y) 
    --     local _animationObj = utils.createSpineAnimation("sk_kongluo_xgzz_face.atlas", "sk_kongluo_xgzz_face.json")
    --     if _animationObj then
    --         local p = self:getPointByTile(tonumber(x), tonumber(y) ,false)
    --         _animationObj:setPosition( p )
    --         self.effectNode:addChild(_animationObj)

    --         _animationObj:setAnimation(0, "animation", false)
    --         local animTime = _animationObj:call("getAnimationDuration", "animation")
    --         _animationObj:runAction(utils.getDelayAction(animTime, function (  )
    --             _animationObj:removeFromParent()
    --         end))
    --     end
    -- end 
    for  r = cxMin  , cxMax do 
        for   l = cyMin  , cyMax do
             local  name = prefix.."#"..r.."_"..l
            --  if isEffect then 
            --     playEffect(r,l)
            --  end 
             self.groundEffect:removeChildByName(name)
             
        end  
    end 

end 
function RaidMap:addEffectToTiled(d,prefix,range,effectName) --这里先写死，后面根据skill表格配置 获取相应的地块特效名称
   local cx =  tonumber( d.x )
   local cy =  tonumber( d.y ) 
 --  self.tileRow = tileRow
  --  self.tileLine
   local  cxMin  = cx - range < 0  and 0 or cx - range
   local  cxMax  =  cx + range <  self.tileRow  and cx + range or self.tileRow - 1

   local  cyMin  = cy - range < 0  and 0 or cy - range
   local  cyMax  =  cy + range <  self.tileLine  and cy + range or self.tileLine -1
 
   for  r = cxMin  , cxMax do 
       for   l = cyMin  , cyMax do
        local atlasfile = "sk_yujingkuang_face.atlas"
        local jsonfile = "sk_yujingkuang_face.json"
        local beAttackSelfEffect = utils.createSpineAnimation(atlasfile, jsonfile)
        if beAttackSelfEffect then
            local  name = prefix.."#"..r.."_"..l
            local p = self:getPointByTile(tonumber(r), tonumber(l) ,false)
            beAttackSelfEffect:setPosition( p )
            self.groundEffect:addChild(beAttackSelfEffect)
            beAttackSelfEffect:setName(name)
            beAttackSelfEffect:setAnimation(0, "animation", true)
        end
       end  
   end 
end 

--增加 一个 boss 护盾加持 
function RaidMap:addBossBlessing(data,spineName)
    CCSafeNotificationCenter:postNotification("RaidSystem_addMonster")
    ----dump(data)
    if data.targetPointX == nil or data.targetPointY == nil then 

        if  not data.targetPoints or  (not data.targetPoints[1]) then return end 
        data.targetPointX = data.targetPoints[1].targetPointX
        data.targetPointY = data.targetPoints[1].targetPointY
    end

    self.bossMarchGroup:addMarch(data)
    --添加护罩特效
    local key = self:conversionKey(data.targetPointX, data.targetPointY)
    self.bossKey = key
    local obj = self.mapData[key]
    if obj ~= nil then
        obj.node:showShield(spineName)
    end
end

function RaidMap:rmBossBlessing(data)
    self.bossMarchGroup:rmMarch(data)
end

function RaidMap:msTos(t)
    return tonumber(t)/1000
end

function RaidMap:AddOccupyNumWithoutOne(data)
    if data.occupyNum == nil then return end
    self:OccupyNumWithoutOneSet(data, data)
end

function RaidMap:rmOccupyNumWithoutOne(data)
    if data.occupyNum == nil then return end
    self:OccupyNumWithoutOneSet(data, nil)
end

function RaidMap:separationRoll(d,callback) --分身技能一阶段，先播放mastr动画，然后在召唤小怪 并换位置
    local obj = self.mapData[self:conversionKey(d.x, d.y)]
    if obj ~= nil then
        obj.node:playeActionEndCallBack(function()
            if callback then 
                callback()
            end 
        end,"skillconfig1",false)
    end 
end 

function RaidMap:OccupyNumWithoutOneSet(data, value)
    local num = tonumber(data.occupyNum)
    if num <= 1 then return end 
    local orgx = tonumber(data.x)
    local orgy = tonumber(data.y)
    local sq = math.sqrt(num)
    local len = sq - 1
    for row = 0, len do 
        for cel=0, len do
            
            local x = tonumber(data.x)-row
            local y = tonumber(data.y)-cel
          --  Dprint("@@@ x =  "..x.."y = "..y)
            if x == orgx and y == orgy then
            else  
               -- Dprint("@@@入库 x =  "..x.."y = "..y)
                self.mapSecPoints[x.."_"..y] = value
            end
        end
    end
   -- Dprint("@@@@===================")
end

function RaidMap:sortBuildings()
    local c = self.buildingNode:getChildrenCount()-1
    for i=0, c do
        local cur = self.buildingNode:getChildByIndex(i)
        for t=0, c do 
            local d = self.buildingNode:getChildByIndex(t)
            if cur:getPositionY() < d:getPositionY() then 
                self.buildingNode:reorderChild(cur, 0)
            end
        end
    end
end


function RaidMap:deleteTagersArray(data)

    -- local isUpdateUI = false  
    -- if  not  self.tagerHeadArray[data.type]  then

    --     return 
    -- end
    
    -- if  #self.tagerHeadArray[data.type] == 0 then

    --     return 
    -- end

    -- local reIndex = 0 

    -- for index = 1, #self.tagerHeadArray[data.type] do 
        
    --     local  tag =  self.tagerHeadArray[data.type][index]
    --     if tag.x == data.x and  tag.y == data.y then 
    --         reIndex =  index
    --         break
    --     end 
    -- end 
    
    -- if reIndex  > 0 then 
    --     table.remove(self.tagerHeadArray[data.type],reIndex)
    --     if  data.type ~= R(RaidMapTileType.MONSTER) then
    --         isUpdateUI = true 
    --     else 
    --         if  #self.tagerHeadArray[data.type] == 0  then 
    --             isUpdateUI = true 
    --         end 
    --     end 
    
    --     if isUpdateUI then 
            --
    --    end
    -- end 
   
end  
--这里管理添加出和进入，并判断是否更新ui
-- data   type masterId  x,y 
function RaidMap:addTagersArray(data)
   
end 

return RaidMap