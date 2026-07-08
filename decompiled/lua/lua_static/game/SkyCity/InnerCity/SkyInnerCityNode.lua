local SkyInnerCityNode = class("SkyInnerCityNode", 
    function()
        return cc.Layer:create()
    end
)
local WidthNum = 8
local HeightNum = 8
local tileWidth = 164
local tileHeight = 84
local heightExt = 42
local TILE_TYPE = {
    GROUND = 1,
    DECORATION = 2,
}

local INNER_CITY_MODE = {
    NORMAL = 1,
    MOVE = 2,
    PLACE = 3,
    RE_PLACE = 4, -- 替换
}

local SkyCityOrnamentController = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
local SkyInnerCityCtrl = require("game.SkyCity.InnerCity.SkyInnerCityCtrl").getInstance()

function SkyInnerCityNode:ctor(params)

    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_slow_face")
    
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
            self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    self.rootIns = params.rootIns
    self.m_mapW = params.mapW
    self.m_mapH = params.mapH
    self.viewCenterPoint = params.viewCenterPoint
    self.isInAni = false
    self.tileTbl = {}
    self.decorationTbl = {}
    self:initMapBg()
    self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
end

function SkyInnerCityNode:setInnerCityMode(mode)
    if self.innerCityMode == mode then
        return
    end
    self.innerCityMode = mode
    self:updateCityViewByMode()
end

function SkyInnerCityNode:updateCityViewByMode()
    self.rootIns:setMovable(true)

    if self.innerCityMode == INNER_CITY_MODE.NORMAL then
        if self.placeTile then
            self.placeTile:removeFromParent()
            self.placeTile = nil
        end
        self.placeData = nil
        self.oldData = nil 
    end
    
    for k, v in pairs (self.decorationTbl) do
        if self.innerCityMode == INNER_CITY_MODE.MOVE 
           or self.innerCityMode == INNER_CITY_MODE.PLACE 
           or self.innerCityMode == INNER_CITY_MODE.RE_PLACE
           then
                if not self.decorationTbl[k].isDecoration then
                    v:showSelectFrame(true, 2)
                else
                    if self.innerCityMode == INNER_CITY_MODE.MOVE then 
                        v:showSelectFrame(not (self.placeData.parentTileIndex == self.decorationTbl[k].parentTileIndex), 3)
                    elseif  self.innerCityMode == INNER_CITY_MODE.RE_PLACE then 
                        v:showSelectFrame(not (self.oldData.parentTileIndex == self.decorationTbl[k].parentTileIndex), 3)
                    else 
                        v:showSelectFrame(true, 3)
                    end 
                    
                   
                end
            if self.beginMoveIndex and k == self.beginMoveIndex then
                if  self.innerCityMode == INNER_CITY_MODE.MOVE then 
                    self.rootIns:setMovable(false)
                     v:showSelectFrame(true, 1)
                elseif self.innerCityMode == INNER_CITY_MODE.RE_PLACE then 
                    -- self.rootIns:setMovable(false)
                    -- v:showSelectFrame(false, 2)
                end 
            end 
            -- and (self.innerCityMode == INNER_CITY_MODE.MOVE or self.innerCityMode == INNER_CITY_MODE.RE_PLACE) then
            --     self.rootIns:setMovable(false)
            --     v:showSelectFrame(true, 1)
            
        else
            v:showSelectFrame(false, 2)
        end
    end

    if self.innerCityMode == INNER_CITY_MODE.PLACE and not table.isNilOrEmpty(self.placeData) then
        self.placeTile = self:createPlaceTile()
        self.rootIns:setMovable(false)
        --这里需要先设置数据
        self.placeTile:setDecoration(self.placeData)
        self.placeTile:showSelectFrame(true, 1, self.beginMoveIndex)
    elseif  self.innerCityMode == INNER_CITY_MODE.RE_PLACE then 
        self.placeTile = self:createPlaceTile()
        self.rootIns:setMovable(false)
        --这里需要先设置数据
        self.placeTile:setDecoration(self.placeData)
        self.placeTile:showSelectFrame(true, 1, self.beginMoveIndex)
    end
end

function SkyInnerCityNode:beginMove(tbl)
    self.beginMoveIndex = tbl.beginMoveIndex
    self.placeData = tbl.placeData or {}
    self.oldData =  tbl.oldData
    self:setInnerCityMode(tbl.mode)
end

function SkyInnerCityNode:initMapBg()
    local colorLayer = cc.LayerColor:create(cc.c4b(135, 206, 255, 255))
    colorLayer:setContentSize(cc.size(self.m_mapW, self.m_mapH))
    self:addChild(colorLayer)

    -- 背景云
    local cloudNode = cc.Node:create()
    self:addChild(cloudNode)
    cloudNode:setPosition(self.viewCenterPoint)
    local cloudAnchor = {ccp(1, 0.5), ccp(0, 0.5)}
    for i=1, 2 do
        local spr = CCLoadSprite:createSprite("cloud.png")
        spr:setScale(2.5)
        spr:setOpacity(255)
        spr:setAnchorPoint(cloudAnchor[i])
        cloudNode:addChild(spr)
    end
    local winSize = cc.Director:getInstance():getIFWinSize()
    local moveBy = cc.MoveBy:create(28, ccp(-winSize.width, 0))
    local func = function()
        cloudNode:setPosition(self.viewCenterPoint) 
    end
    local delay1 = cc.DelayTime:create(0.5)
    local repeatForever = cc.RepeatForever:create(cc.Sequence:create(delay1, moveBy, cc.CallFunc:create(func)))
    cloudNode:runAction(repeatForever)

    -- 背景岛
    local bgNode = cc.Node:create()
    bgNode:setPosition(self.viewCenterPoint)
    self:addChild(bgNode)
    -- local picStr = "SC_IC_bg.png"
    -- local sprBg = CCLoadSprite:createSprite(picStr)

    self.landNode = cc.Node:create()
    bgNode:addChild(self.landNode)
    self.landNode:setVisible(false)

    local bgCenterPos = ccp(25, -240)
    self.groundNode = cc.Node:create()
    self.decorationNode = cc.Node:create()
    self.tileBtnsNode = cc.Node:create()
    self.groundNode:setPosition(bgCenterPos)
    self.decorationNode:setPosition(bgCenterPos)
    self.tileBtnsNode:setPosition(bgCenterPos)
    bgNode:addChild(self.groundNode) 
    bgNode:addChild(self.decorationNode) 
    bgNode:addChild(self.tileBtnsNode)
    self:addCityTile(self.groundNode, {tileType = TILE_TYPE.GROUND})
    runTimeDelayFunc(self, function()
        self:addCityTile(self.decorationNode, {tileType = TILE_TYPE.DECORATION})
        if SkyCityOrnamentController:isOthersInnerCity() then -- 其他玩家
            SkyCityOrnamentController:getPlayerInfo(self.rootIns.data)
        else
            SkyCityOrnamentController:reqCityDetail()
        end

    end, 0.01)

    -- runTimeDelayFunc(self, function()
    --     self.rootIns.uiNode:checkScienceHasUpdate()
    -- end, 1)

    -- 前景云
    local cloudNodeFont = cc.Node:create()
    self:addChild(cloudNodeFont)
    cloudNodeFont:setPosition(self.viewCenterPoint)
    local cloudFontPos = {ccp(-winSize.width/2, winSize.height/2), ccp(-winSize.width/2, -winSize.height/2+300)}
    for i=1, 2 do
        local spr = CCLoadSprite:createSprite("bldCloud.png")
        spr:setOpacity(255)
        spr:setPosition(cloudFontPos[i])
        cloudNodeFont:addChild(spr)
    end
    local delay2 = cc.DelayTime:create(0.5)
    local moveByFont = cc.MoveBy:create(28, ccp(winSize.width*1.5, 0))
    local funcFont = function()
        cloudNodeFont:setPosition(self.viewCenterPoint) 
    end
    local repeatForeverFont = cc.RepeatForever:create(cc.Sequence:create(delay2, moveByFont, cc.CallFunc:create(funcFont)))
    cloudNodeFont:runAction(repeatForeverFont)
end

function SkyInnerCityNode:getPlaceIndex(w_n, h_n)
    local placeIndex = 1
    if table.isNilOrEmpty(self.placeTbl) then
        self.placeTbl = {}
        for h=HeightNum, 1, -1 do
            for w=1, WidthNum do
                local posX = (w-h)*tileWidth/2
                local posY = (w+h)*tileHeight/2+heightExt
                local tmp = {
                    posX = posX,
                    posY = posY,
                    w_n = w,
                    h_n = h,
                }
                table.insert(self.placeTbl, tmp)
            end
        end
        table.sort(self.placeTbl, function(a, b)
            if a.posY == b.posY then
                return a.posX < b.posX
            else
                return a.posY > b.posY
            end
        end)
    end

    for k, v in ipairs(self.placeTbl) do
        if v.w_n == w_n and v.h_n == h_n then
            placeIndex = k
        end
    end
    return placeIndex
end

function SkyInnerCityNode:addCityTile(parent, params)
    local tileIndex = 0
    

    for h=HeightNum, 1, -1 do
        for w=1, WidthNum do
           
            local posX = (w-h)*tileWidth/2
            local posY = (w+h)*tileHeight/2+heightExt
            local pos = cc.p(posX, posY)
            params.x = WidthNum - h + 1
            params.y = w
            tileIndex = SkyInnerCityCtrl:GetIndexByGridWithMapSize( params.x, params.y, HeightNum, WidthNum)
            params.tileIndex = tileIndex
            params.rootIns = self.rootIns
            params.parentIns = self
            params.parentNode = parent
            params.placeIndex = self:getPlaceIndex(w, h)
            local tile = Drequire("game.SkyCity.InnerCity.SkyInnerCityTile"):create(params, pos)
            tile:setPosition(cc.p(posX, posY))
            parent:addChild(tile) 

            local zoder = w  *  1000  +   (HeightNum - h)
            if params.tileType == TILE_TYPE.GROUND then
                self.tileTbl[tileIndex] = tile
                SkyInnerCityCtrl.tileTbl[tileIndex] = tile
            else
                self.decorationTbl[tileIndex] = tile
                tile:setZOrder(zoder)
            end
        end
    end
end

-- 50	51	52	53	54	55	56	57       1,8  2,8  3,8  4,8  5,8  6,8  7,8  8,8
-- 49	26	27	28	29	30	31	58       1,7  2,7  3,7  4,7  5,7  6,7  7,7  8,7
-- 48	25	10	11	12	13	32	59       1,6  2,6  3,6  4,6  5,6  6,6  7,6  8,6
-- 47	24	9	2	3	14	33	60       1,5  2,5  3,5  4,5  5,5  6,5  7,5  8,5
-- 46	23	8	1	4	15	34	61       1,4  2,4  3,4  4,4  5,4  6,4  7,4  8,4
-- 45	22	7	6	5	16	35	62       1,3  2,3  3,3  4,3  5,3  6,3  7,3  8,3
-- 44	21	20	19	18	17	36	63       1,2  2,2  3,3  4,2  5,2  6,2  7,2  8,2
-- 43	42	41	40	39	38	37	64       1,1  2,1  3,1  4,1  5,1  6,1  7,1  8,1
function SkyInnerCityNode:setVicePointAction(index,range)
    local rangeMix = tonumber(range)
     if rangeMix  == 1 then 
        return 
     end 
     local mainPoint = SkyInnerCityCtrl:GetGridByIndexWithMapSize(index,WidthNum,HeightNum)
     local ds = rangeMix - 1
     for x = mainPoint.x , mainPoint.x - ds , -1 do
        for y = mainPoint.y,mainPoint.y + ds, 1 do 

            if not (x == mainPoint.x and y == mainPoint.y ) then  --这里设置副点信息 如果data 为null 视为清除
                local tileIndex  = SkyInnerCityCtrl:GetIndexByGridWithMapSize(x,y,WidthNum,HeightNum)
                self.decorationTbl[tileIndex]:setVicePointAction()
                
            end 
          
        end 
     end 
end 
-- 根据主点 设置副点类型
function SkyInnerCityNode:setTileZoder(index,range)
    local mainPoint = SkyInnerCityCtrl:GetGridByIndexWithMapSize(index,WidthNum,HeightNum)
    local rangeMix = tonumber(range)
    local ds = rangeMix - 1
   
    local maxIndex = 0
    for x = mainPoint.x , mainPoint.x - ds , -1 do
       for y = mainPoint.y,mainPoint.y + ds, 1 do 
     
        local zoder = x  *  1000  +   (HeightNum - y)
        maxIndex = math.max(maxIndex,zoder)
       end 
    end 
    
    self.decorationTbl[index]:setZOrder(maxIndex)
end 
function SkyInnerCityNode:setTileData(index,range,data)
     
    local rangeMix = tonumber(range)
     if rangeMix  == 1 then 
        return 
     end 
     local mainPoint = SkyInnerCityCtrl:GetGridByIndexWithMapSize(index,WidthNum,HeightNum)
     local ds = rangeMix - 1
     for x = mainPoint.x , mainPoint.x - ds , -1 do
        for y = mainPoint.y,mainPoint.y + ds, 1 do 

            if not (x == mainPoint.x and y == mainPoint.y ) then  --这里设置副点信息 如果data 为null 视为清除
                local tileIndex  = SkyInnerCityCtrl:GetIndexByGridWithMapSize(x,y,WidthNum,HeightNum)
                Dprint("@@@@ x ="..x.." y ="..y.." tileIndex = "..tileIndex)
                self.decorationTbl[tileIndex]:setTileData(index,data)
                self.decorationTbl[tileIndex]:updataPicOpacity(255)
                self.tileTbl[tileIndex]:updataPicOpacity(255)
            end 
          
        end 
     end 
    
end 

function SkyInnerCityNode:isViceTiles(index,range)

    local rangeMix = tonumber(range)
    local mainPoint = SkyInnerCityCtrl:GetGridByIndexWithMapSize(index,WidthNum,HeightNum)
    local ds = rangeMix - 1
    local isVices = true  
     for x = mainPoint.x , mainPoint.x - ds , -1 do
        for y = mainPoint.y,mainPoint.y + ds, 1 do 

            --if not (x == mainPoint.x and y == mainPoint.y ) then  --这里判断一下副点是不是可以放置
               
                if x <=0 or x > 8 or y <= 0 or y >8 then 
                    isVices = isVices and false  
                else 
                    local tileIndex  = SkyInnerCityCtrl:GetIndexByGridWithMapSize(x,y,WidthNum,HeightNum)
                    if self.decorationTbl[tileIndex].parentTileIndex then 
                        
                        if self.innerCityMode == INNER_CITY_MODE.RE_PLACE then
                           -- isVices = isVices and false  
                           if  self.oldData.parentTileIndex ~=  self.decorationTbl[tileIndex].parentTileIndex then 
                                isVices = isVices and false 
                           end 
                        elseif self.innerCityMode == INNER_CITY_MODE.MOVE then 
                            if  self.placeData.parentTileIndex ~=  self.decorationTbl[tileIndex].parentTileIndex then 
                                isVices = isVices and false 
                           end 
                        end 
                    
                       
                    end 
                end 
               
            --end 
          
        end 
     end 

     return isVices  
end 


function SkyInnerCityNode:getSkyCityName( statusId  )

    if   tonumber(statusId) > 0 then
		local res = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "effectart") 
		local str = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "addPic") 

		CCLoadSprite:call("loadDynamicResourceByName",res)

		if str ~= "" then 
			local arr = string.split(str, "|")
			return arr[1]..".png",tonumber(arr[2]),tonumber(arr[3])
		end 
	else 
		return "SC_IC_bg.png",0,0
	end
	return "SC_IC_bg.png",0,0
end

function SkyInnerCityNode:updateData(tbl)
    
    if tbl and tbl.isLevelUp then
        return
    end
    
    --if SkyCityOrnamentController.islandSkin ~= 0 then 
    if  SkyCityOrnamentController.islandSkin then 
        self.landNode:removeAllChildren()
        local name,x,y= self:getSkyCityName(SkyCityOrnamentController.islandSkin or 0)
        local bgSpr = CCLoadSprite:createSprite(name)
        bgSpr:setPosition(ccp(x,y))
        self.landNode:addChild(bgSpr)
        self.landNode:setVisible(true)
    end 
   


   -- end 
   
    local placeIndex = tbl and tbl.placeIndex or nil 
    local retractIndex = tbl and tbl.retractIndex or nil 
    for k, v in pairs (self.decorationTbl) do
        v.isDecoration = false
        v.d_data = {}
        v:setTileData()
        if retractIndex and retractIndex == v.tileIndex then -- 添加收起动画
            v:setDecoration(nil, 2)
        else
            v:setDecoration()
        end
        local mainPoint = SkyInnerCityCtrl:GetGridByIndexWithMapSize(v.tileIndex,WidthNum,HeightNum)
        local zoder = mainPoint.x  *  1000  +   (HeightNum - mainPoint.y)
        
        v:setZOrder(zoder)
       
       
        self.tileTbl[k]:updataPicOpacity(0)
    end
    
    local showData = SkyCityOrnamentController:isOthersInnerCity() and SkyCityOrnamentController.othersOrnaments or SkyCityOrnamentController.ornaments
    for k, v in pairs(showData or {}) do
        if self.decorationTbl[v.landIndex] then
            self.decorationTbl[v.landIndex].d_data = v
            if placeIndex and placeIndex == v.landIndex then -- 添加收起动画
                self.decorationTbl[v.landIndex]:setTileData()
                self.decorationTbl[v.landIndex]:setTileData(v.landIndex,v)

                self.decorationTbl[v.landIndex]:setDecoration(v, 1)
                if tonumber(v.config.massif) > 1 then 
                    self:setVicePointAction(v.landIndex,v.config.massif)
                end 
            else
                self.decorationTbl[v.landIndex]:setTileData()
                self.decorationTbl[v.landIndex]:setTileData(v.landIndex,v)
                self.decorationTbl[v.landIndex]:setDecoration(v)
            end
            
            self:setTileData(v.landIndex,v.config.massif,v)
            self.tileTbl[v.landIndex]:updataPicOpacity(255)

            if tonumber(v.config.massif) > 1 then 
                self:setTileZoder(v.landIndex,v.config.massif)
            end 
           
        end
    end

    runTimeDelayFunc(self, function()
        self.rootIns.uiNode:checkScienceHasUpdate()
    end, 1)
end

function SkyInnerCityNode:addTileBtns(pos, params)
    self.tileBtnsNode:removeAllChildren()
    local tilePop = Drequire("game.SkyCity.InnerCity.SkyInnerCityTileBtns"):create(params)
    tilePop:setPosition(pos)
    if tilePop then
        tilePop:onShow()
    end
    
    self.tileBtnsNode:addChild(tilePop)
end

function SkyInnerCityNode:clearTileBtns()
    self.tileBtnsNode:removeAllChildren()
end

function SkyInnerCityNode:tilePlaceRetractBack(tbl)
    if not CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
        return
    end
    local titleStr = getLang("52691735")
    local stackMaxArr = tbl.stackMaxArr or {}
    local overMaxStr = ""
    for _, v in pairs(stackMaxArr) do
        local config = SkyCityOrnamentController:findConfigById(v.decorationId)
        if config then
            local preStr = string.isNilOrEmpty(overMaxStr) and "" or ","
            local oneStr = getLang('52691731',v.level,getLang(config.name))
            overMaxStr = string.format("%s%s%s",overMaxStr,preStr,oneStr)
        end
    end
    
    runTimeDelayFunc(self, function()
        if not string.isNilOrEmpty(overMaxStr) then
            local limit = SkyCityOrnamentController:getDecorationStackMaxNum()
            local contentStr = getLang("52691729", overMaxStr, limit)
            YesNoDialogExp(titleStr, contentStr, nil, {oneBtnOK = true})
        end
    end, 2.1)
end

function SkyInnerCityNode:cleanTiled(data)

    self.decorationTbl[data.index]:setTileData()
    self:setTileData(data.index,data.range)

end 

function SkyInnerCityNode:retractBack(tbl)
    local data = self.decorationTbl[tbl].tileObjData
    if data  and data.config.massif == 2 then 
        self:setTileData(tbl,2,nil)
    end 
    self.decorationTbl[tbl]:setTileData()

  
end 
function SkyInnerCityNode:onEnter()
    gNotifierCenter:listen("SkyInnerCityView:updateData", self.updateData, self)  
    gNotifierCenter:listen("SkyInnerCityView:beginMove", self.beginMove, self) 
    gNotifierCenter:listen("SkyInnerCityView:setInnerCityMode", self.setInnerCityMode, self) 
    gNotifierCenter:listen("MsgSkyInnerCityTileBtnsClose", self.clearTileBtns, self)   
    gNotifierCenter:listen("MsgSkyInnerCityTileRetractCheck", self.tilePlaceRetractBack, self) 
    gNotifierCenter:listen("tilePlaceRetractBack", self.retractBack, self)
   -- gNotifierCenter:listen("MsgSkyInnerCityTileCleanTiled", self.cleanTiled, self) 

    gNotifierCenter:listen("MsgSkyInnerCityTilePlaceBack", self.tilePlaceRetractBack, self) 
    self:updateData()                
end

function SkyInnerCityNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

function SkyInnerCityNode:isDecorationByIndex(index)
    local isDecoration = false
    if self.decorationTbl[index]
    and self.decorationTbl[index].isDecoration then
        isDecoration = true
    end

    if self.innerCityMode == INNER_CITY_MODE.RE_PLACE  then 
        if  self.decorationTbl[index]  and  self.decorationTbl[index].tileObjData then 
            
            local  uuid = self.decorationTbl[index].tileObjData.uuid
            local  oldUuid = self.oldData.d_data.uuid
            isDecoration = not (uuid == oldUuid) 
        end 
    elseif  self.innerCityMode == INNER_CITY_MODE.MOVE then 
        local  uuid = self.decorationTbl[index].tileObjData.uuid
        local  oldUuid = self.placeData.d_data.uuid
        isDecoration = not (uuid == oldUuid) 
        
    end 
    return isDecoration
end

function SkyInnerCityNode:getIndexByPos(touchPos, placePos)
    local index = -1
    local relativePos = cc.p(0, 0)
    for k, v in pairs(self.tileTbl) do
        if isTouchInRhombus(v.ui.m_sprCityTile, touchPos.x, touchPos.y) then
            if not self.decorationTbl[k].isDecoration then
                index = v.tileIndex
            end
            if self.innerCityMode == INNER_CITY_MODE.RE_PLACE  then 
                if  self.decorationTbl[k]  and  self.decorationTbl[k].tileObjData then 
                   
                    local  uuid = nil 
                     
                    if  self.decorationTbl[index] then 
                        uuid = self.decorationTbl[index].tileObjData.uuid
                    end 
                    
                    local  oldUuid = self.oldData.d_data.uuid
                     if not (uuid == oldUuid) then 
                        index = v.tileIndex
                     end 
                end 
            elseif  self.innerCityMode == INNER_CITY_MODE.MOVE then 

                if self.decorationTbl[k].tileObjData then 
                    local  uuid = self.decorationTbl[k].tileObjData
                    local  oldUuid = self.placeData.d_data.uuid
                    if not (uuid == oldUuid) then 
                        index = v.tileIndex
                    end 
                end 
                
               
            end 

            
            if index == -1 and (not self.decorationTbl[k].isDecoration) then
                index = v.tileIndex
            end 
            relativePos = cc.pSub(v.pos, placePos)
        end
    end
    return index, relativePos
end

function SkyInnerCityNode:onTouchBegan(x, y)
    self.tileBtnsNode:removeAllChildren()
    self.touchPoint = ccp(x, y)
    return true
end

function SkyInnerCityNode:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then

    end
end

function SkyInnerCityNode:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if self.innerCityMode == INNER_CITY_MODE.MOVE 
       or self.innerCityMode == INNER_CITY_MODE.PLACE 
       or self.innerCityMode == INNER_CITY_MODE.RE_PLACE
       or self.isInAni then
        return
    end
   
    for k, v in pairs(self.tileTbl) do
        if isTouchInsideVis(v.ui.m_sprCityTile, x, y) 
        and isTouchInRhombus(v.ui.m_sprCityTile, x, y) then
            if self.innerCityMode == INNER_CITY_MODE.MOVE
               or self.innerCityMode == INNER_CITY_MODE.PLACE
               or self.innerCityMode ==  INNER_CITY_MODE.RE_PLACE
                then
                if atoi(self.beginMoveIndex) > 0 then
                    if not self.decorationTbl[k].isDecoration then
                        self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
                        self:reqPlace(v.tileIndex)
                    end
                    if self.beginMoveIndex == k then
                        self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
                    end
                end
            else
                local t_param = {
                    tileIndex = v.tileIndex,
                    isDecoration = false,
                }
                local tmpPos = v.pos
                if self.decorationTbl[v.tileIndex].isDecoration then
                    t_param.isDecoration = true

                    local tmpIndex = self.decorationTbl[v.tileIndex].parentTileIndex or   self.decorationTbl[v.tileIndex].parentTileIndex or v.tileIndex
                    t_param.d_data = self.decorationTbl[tmpIndex].d_data
                    t_param.parentTileIndex =  self.decorationTbl[tmpIndex].parentTileIndex
                    t_param.obj =  self.decorationTbl[tmpIndex].tileObjData
                    
                    tmpPos = self.tileTbl[tmpIndex].pos or v.pos
                end
                if t_param.isDecoration == false 
                and SkyCityOrnamentController:isOthersInnerCity() then
                    return
                end
                self:addTileBtns(tmpPos, t_param)
            end
        end
    end
end

function SkyInnerCityNode:reqPlace(tileIndex)
   

    local uuid = ""
    local oldUuid = ""
    if self.innerCityMode == INNER_CITY_MODE.MOVE then
        uuid = self.decorationTbl[self.beginMoveIndex].d_data.uuid
    elseif self.innerCityMode == INNER_CITY_MODE.PLACE then
        uuid = self.placeData.uuid
    elseif self.innerCityMode == INNER_CITY_MODE.RE_PLACE then
        uuid = self.placeData.uuid
        oldUuid = self.oldData.d_data.uuid
    end
    if isFunOpenByKey("sky_decoration_new") then 

        if self.innerCityMode == INNER_CITY_MODE.MOVE then
            uuid = self.decorationTbl[self.beginMoveIndex].d_data.uuid
            self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
            SkyCityOrnamentController:new_reqMove(tileIndex, uuid)
        elseif self.innerCityMode == INNER_CITY_MODE.PLACE then
            uuid = self.placeData.uuid
            self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
            SkyCityOrnamentController:new_reqPlace(tileIndex, uuid)
        elseif self.innerCityMode == INNER_CITY_MODE.RE_PLACE then
            uuid = self.placeData.uuid
            self:setInnerCityMode(INNER_CITY_MODE.NORMAL)

            SkyCityOrnamentController:new_reqReplace(tileIndex, uuid,oldUuid)
        end
       
    else 
        self:setInnerCityMode(INNER_CITY_MODE.NORMAL)
        SkyCityOrnamentController:reqPlace(tileIndex, uuid)
    end 
  
end

function SkyInnerCityNode:getPosByIndex(tileIndex)
    local pos = cc.p(0, 0)
    for k, v in pairs(self.tileTbl) do
        if v.tileIndex == tileIndex then
            pos = v.pos
        end
    end
    return pos
end

function SkyInnerCityNode:createPlaceTile()
    local pos = self:getPosByIndex(self.beginMoveIndex)

    local params = {
        tileType = TILE_TYPE.DECORATION,
        x = 0,
        y = 0,
        tileIndex = self.beginMoveIndex,
        placeIndex = self:getPlaceIndex(pos.y, WidthNum - pos.x + 1),
        rootIns = self.rootIns,
        parentIns = self,
        parentNode = self.decorationNode,
        posX = pos.x,
        posY = pos.y
    }
    local pos = cc.p(params.posX, params.posY)
    local tile = Drequire("game.SkyCity.InnerCity.SkyInnerCityTile"):create(params, pos)
    tile:setPosition(cc.p(params.posX, params.posY))
    params.parentNode:addChild(tile) 
    return tile
end
                        
return SkyInnerCityNode
