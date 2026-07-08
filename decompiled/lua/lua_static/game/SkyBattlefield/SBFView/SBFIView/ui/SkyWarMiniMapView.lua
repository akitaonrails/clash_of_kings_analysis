
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local SkyWarMiniMapView = class("SkyWarMiniMapView", PopupBaseView)


local bg = {"zhanchangzhujiemian07","zhanchangzhujiemian09","zhanchangzhujiemian08","zhanchangzhujiemian06"}

local MINIMAP_SCALE = 1
local MINIMAP_HD_SCALE = 1
local margin = -30
local margin1 = 26
local TAG_WIDTH = 1788 
local TAG_HEIGHT = 1771

local AngleConst = 180 / math.pi
--动画方向误差角度
local AniAngle = 22.5

local ccud = cc.UserDefault:getInstance()

local mult_camp_colors_key = "mult_camp_colors"
local myUUid  = GlobalDataCtr.getUuid()


local yellow = cc.c3b(255,255,153)
local green = cc.c3b(132,233,170)
-- local TAG_WIDTH = 1788  
-- local TAG_HEIGHT = 899 
function SkyWarMiniMapView:create()
    local view = SkyWarMiniMapView.new()
    if view:initView() then return view end
end

--png name
local lengedArr = {
    {"sky_build_sign_432.png","52661122"}, --大资源矿
    {"sky_build_sign_430.png","52661124"}, --税收站
    {"sky_build_sign_car.png","52661123"}, --矿车
    {"sky_build_sign_godds.png","52661109"}, --女神

    {"sky_build_sign_gate1.png","52661108"}, --城门
    {"sky_build_sign_428.png","52661110"}, --据点
    {"sky_build_sign_426.png","52661128"}, --关口
    -- {"sky_build_sign_428.png","52661110"}, --据点
    -- {"sky_build_sign_430.png","52661124"}, --税收站
    -- {"sky_build_sign_432.png","52661122"}, --大资源矿
    -- {"sky_build_sign_gate1.png","52661108"}, --城门
    -- {"sky_build_sign_godds.png","52661109"}, --女神
    -- {"sky_build_sign_car.png","52661123"}, --矿车
}
function SkyWarMiniMapView:ctor()
    self.m_mapW = 0
    self.m_mapH = 0
    self.m_openBtns = false
    self.buildMap = {}
    self.blessData = {}

    self.m_fream  = 1
    self.skCtrl = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
    self.currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")
    
    local key =  myUUid.."_"..mult_camp_colors_key
    local isMult =    ccud:getBoolForKey(key,true)
    self.mult_camp_colors = isMult -- 是否为多阵营颜色
    -- self.isSkyWarKingMap = self.skCtrl:isSkyBattlefield()
end

--miniMap
function SkyWarMiniMapView:initView()
    if self:init(true, 0) == false then return false end

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    -- CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "SeaWarMiniMap_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "NationalWarMiniMap_face")
    -- CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimapNew")
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonMinimap")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_mini_map_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_mini_mapArea_face")
    
    
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.m_container = cc.Node:create()
    self.m_mapBatchNode = cc.Node:create()
    self.m_nameBatchNode = cc.Node:create()
    self.m_buildBatchNode = cc.Node:create()
    self.m_carBatchNode = cc.Node:create()
    self.m_escCarBatchNode = cc.Node:create()
    self.m_lineBatchNode = cc.Node:create()
  --  self.m_timeBatchNode = cc.Node:create()

    self.m_areaNode = cc.Node:create()
    self.m_areaNode:setVisible(false)

    self.m_areaNameNode = cc.Node:create()
    self.m_areaNameNode:setVisible(false)


    self.m_container:addChild(self.m_mapBatchNode)
    self.m_container:addChild(self.m_nameBatchNode, 1)
    self.m_container:addChild(self.m_areaNode, 2)
    self.m_container:addChild(self.m_buildBatchNode, 3)
  --  self.m_container:addChild(self.m_timeBatchNode, 4)
    self.m_container:addChild(self.m_lineBatchNode, 5)
    self.m_container:addChild(self.m_carBatchNode, 6)
    self.m_container:addChild(self.m_escCarBatchNode,7)
    self.m_container:addChild(self.m_areaNameNode,8)

    -- self.m_escCarBatchNode:setZOrder(9999999)

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()
    if self.ipadLike then
        self.m_mapW = TAG_WIDTH
        self.m_mapH = 1400
    else
        self.m_mapW = TAG_WIDTH * MINIMAP_SCALE
        if self.winSize.height < TAG_HEIGHT then
            self.m_mapH = TAG_HEIGHT * MINIMAP_SCALE
        else
            self.m_mapH = self.winSize.height
        end
    end

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))

    if self.ipadLike then
        self.m_container:setScale(1.5)
        self.m_viewPort:call("setZoomLimitationMin", 1.5)
        self.m_viewPort:call("setZoomLimitationMax", 1.5)
    end

    --居中
    local centerX = self.winSize.width / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    self:addFunctionBtns()
    self:setTag(HFVIEWPORT_VIEW_TAG)
   
    self:initSkyWarMap()
    self:initCampName()
    self:initLengedView()
    self:addAreaNode()
    return true
end


function SkyWarMiniMapView:addAreaNode()
    local centerSp  = CCLoadSprite:createSprite("tiankongzhanchangranse01.png")
    centerSp:setAnchorPoint(ccp(0.5,0.5))
    centerSp:setColor(yellow)
    centerSp:setPosition(ccp(self.viewCenterPoint.x,self.viewCenterPoint.y - 18))
    self.m_areaNode:addChild(centerSp)
    
    self.areaArr = {}
    self.areaArr["center"] = {}
    self.areaArr["out"] = {}
    self.areaArr["inner"] = {}

    for index =  1,4 do  --内城颜色不变 
        local pName = (index == 1 or index == 3) and "tiankongzhanchangranse033.png" or "tiankongzhanchangranse022.png"
        local areaNode =  CCLoadSprite:createSprite(pName)
        areaNode:setAnchorPoint(ccp(0.5,0.5))
        areaNode:setColor(green)
      --  areaNode:setColor(cc.c3b(0,0,255))
        if  index == 1 then 
            areaNode:setPosition(ccp(self.viewCenterPoint.x + 350,self.viewCenterPoint.y +  160))
        elseif  index == 2 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  + 350,self.viewCenterPoint.y -200))
        elseif  index == 3 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  - 350,self.viewCenterPoint.y -200))
        elseif  index == 4 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  - 350,self.viewCenterPoint.y + 160 ))
        end
        self.m_areaNode:addChild(areaNode)

        self.areaArr["out"][tostring(index)] = areaNode
    end 


    for index =  1,4 do  --内城颜色不变 
        local pName = (index == 1 or index == 3) and "tiankongzhanchangranse033.png" or "tiankongzhanchangranse022.png"
        local areaNode =  CCLoadSprite:createSprite(pName)
        areaNode:setAnchorPoint(ccp(0.5,0.5))
        areaNode:setColor(green)
        if  index == 1 then 
            areaNode:setPosition(ccp(self.viewCenterPoint.x + 420,self.viewCenterPoint.y +  190))
        elseif  index == 2 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  + 420,self.viewCenterPoint.y -230))
        elseif  index == 3 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  - 420,self.viewCenterPoint.y -230))
        elseif  index == 4 then
            areaNode:setPosition(ccp(self.viewCenterPoint.x  - 420,self.viewCenterPoint.y + 190 ))
        end
        self.m_areaNode:addChild(areaNode)

        self.areaArr["inner"][tostring(index)] = areaNode
    end 
    

    self.areaNameArr = {}
    --self.areaNameArr["center"] = {}
    -- self.areaNameArr["out"] = {}
    -- self.areaNameArr["inner"] = {}
     
    local centerName = self:getAreaName(getLang("52661304"),0)
    self.areaNameArr["center"] =  centerName
    centerName:setPosition(ccp(self.viewCenterPoint.x + 150,self.viewCenterPoint.y + 150))
    self.m_areaNameNode:addChild(centerName)

    

    for index =  1,4 do  --内城颜色不变 
      
        local centerName = self:getAreaName(getLang("52661305"),index)
        if  index == 1 then 
            centerName:setPosition(ccp(self.viewCenterPoint.x + 600,self.viewCenterPoint.y +  210))
        elseif  index == 2 then
            centerName:setPosition(ccp(self.viewCenterPoint.x  + 580,self.viewCenterPoint.y -260))
        
        elseif  index == 3 then
            centerName:setPosition(ccp(self.viewCenterPoint.x  - 600,self.viewCenterPoint.y -260))
        elseif  index == 4 then
            centerName:setPosition(ccp(self.viewCenterPoint.x  - 600,self.viewCenterPoint.y + 210 ))
        end
        self.m_areaNameNode:addChild(centerName)
        self.areaNameArr[tostring(index)] = centerName
    end 
    

    self:updateAreaColor()
end 


function SkyWarMiniMapView:getAreaName(name,index)

    local node = cc.Node:create()

    local bg1 = CCLoadSprite:call("createScale9Sprite", "Mail_frame009.png")    
    bg1:setContentSize(cc.size(250,60))
    bg1:setPreferredSize(cc.size(250,60))
    node:addChild(bg1)
    
    

    local bg2 = CCLoadSprite:call("createSprite", "Mail_frame_xiao.png")    
    node:addChild(bg2)
    
    local bg1Size = bg1:getContentSize()
    local bg2Size = bg2:getContentSize()
    
    if index == 3 or index == 4 then 
        bg2:setFlipX(true)
        bg2:setPosition(ccp(bg1Size.width/2 + bg2Size.width/2 - 1,0))
    else 
        bg2:setPosition(ccp(-bg1Size.width/2 - bg2Size.width/2 + 1,0))
    end 
  

    local nameTxt = CCLabelIF:call("create","")
  --  nameTxt:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
    nameTxt:call("setString",name)
    nameTxt:call("setFontSize",20)
    node:addChild(nameTxt)

    return node 
    -- CCLoadSprite:call("createScale9Sprite", "UI_frame_qianse.png")
	-- img:setContentSize(cc.size(nodeSize.width, 60))
    
end 

function SkyWarMiniMapView:updateAreaColor()
     
     local arr = SkyBattlefieldController.publicAreas

     for  k, data in pairs(arr["out"])  do 
        local node =  self.areaArr["out"][tostring(data)]

        if node then 
            node:setColor(yellow)
        end 
     
     end
     
     for  k, data in pairs(arr["inner"])  do 
        local node =  self.areaArr["inner"][tostring(data)]

        if node then 
            node:setColor(yellow)
        end 
          
        local name = self.areaNameArr[tostring(data)]
        if name then 
            name:setVisible(false)
        end 
     end 
end 

function SkyWarMiniMapView:playActionByName()
    
    local fadeTime = 0.3
   -- local delayTime = 0.2 

    local playAction  =  function(node,delayTime)
        local childrens = node:getChildren()

        for i = 1,#childrens do
            local node = childrens[i]
            node:setOpacity(0)

            local delay = cc.DelayTime:create(delayTime)
            local fade_in = cc.FadeTo:create(fadeTime, 255)
            local seq = cc.Sequence:create(delay,fade_in)
            node:runAction(seq)
        end  

    end

    local centerName = self.areaNameArr["center"]
    playAction(centerName,0.2)

    for index =  1,4 do  --内城颜色不变 
        local node = self.areaNameArr[tostring(index)]
        if node:isVisible() == true then 
            playAction(node,0.4)
        end 
    end 

end 


function SkyWarMiniMapView:setAreaColor(key,data)

     for k, v in pairs(self.areaArr[key]) do 
        v:setColor(cc.c3b(255,255,0)) --默认为公共区域 黄色
        if tostring(data.side)  ==  k then  --如果找到了区域，私有 蓝色
            v:setColor(cc.c3b(0,0,255))
        end 
     end 
end 
function SkyWarMiniMapView:updateCampTitleBg()
 


    for k, v in pairs(self.campTitleBg) do
        local bgName = self.mult_camp_colors and bg[tonumber(k)] or "name_bg"
        local sf = CCLoadSprite:call("loadResource",bgName..".png")
        v:setSpriteFrame(sf)
    end 

    if self.myCampFlag then 
        self.myCampFlag:setVisible(self.mult_camp_colors)
    end 
    
end 
function SkyWarMiniMapView:initCampName()
  
    local nodePoint = {ccp(1400,1200),ccp(1400,500),ccp(500,500),ccp(500,1200)}
    local nodeRoat = {31,60,28,28}
    local campData = SBFCampCtrl.getInstance().m_allCampData
    self.campTitleBg = {} 
    for k, v in pairs(campData) do
        local side = tonumber(v.side)
        local node  = cc.Node:create()
        local bgName = self.mult_camp_colors and bg[side] or "name_bg"

        local titleBg  = CCLoadSprite:createSprite(bgName..".png")
        self.campTitleBg[tostring(side)] = titleBg
        local campName = SBFCampCtrl.getInstance():getCampName(v,v.angelType)
      --  local name = v.name == "" and getLang("52661034")..v.campCoding or getLang(v.name)
        local label = CCLabel:create()
        label:setAnchorPoint(ccp(0.5, 0.5))
        label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        label:setSystemFontSize(20)
        label:setColor(cc.c3b(255, 255, 255))
        label:setString(campName)
        
       

        node:addChild(titleBg)
        node:addChild(label)
        node:setPosition(nodePoint[side])
        self.m_nameBatchNode:addChild(node)
        
        if SkyBattlefieldController.myDirection == tonumber(side) then 
            self.myCampFlag = CCLoadSprite:createSprite("sky_face_"..side..".png")
            CCCommonUtilsForLua:call('setSpriteMaxSize', self.myCampFlag, 64, true)
            self.myCampFlag:setPositionX(-100)
            self.myCampFlag:setVisible(self.mult_camp_colors)
            node:addChild(self.myCampFlag)
        end 
       
    end
end 
function SkyWarMiniMapView:initSkyWarMap()

  
    local sprBg = CCLoadSprite:createSprite("sky_mini_map.png")
    sprBg:setAnchorPoint(ccp(0.5,0.5))
    sprBg:setPosition(ccp(self.viewCenterPoint.x,self.viewCenterPoint.y))
    --sprBg:setScale(1.3)
    self.m_mapBatchNode:addChild(sprBg)
end



function SkyWarMiniMapView:initLengedView()
    
    self.legendNode = cc.Node:create()
    self.legendNode:setZOrder(9999)
    
    self.legendNode:setVisible(false)

    self:addChild(self.legendNode)
    local height = 0 
    local width = 0
    
   
    local  lineCnt = 0
    local cellW = 200
    local cellH = 40
    local  columnCnt = 0
    local arrNum = #lengedArr

    if  arrNum <= 4 then 
        lineCnt = arrNum
        columnCnt = 1
    else 
        lineCnt = math.ceil(arrNum / 2)
        columnCnt = 2
    end 
    local originPos = ccp( -columnCnt * cellW * 0.5 + cellH * 0.5 , cellH * 0.5)

    for  index   = 1,arrNum do 

        local   m_index = index -1 
        local columnIdx =  math.floor(m_index / lineCnt) 
        local lineIdx = m_index % lineCnt
        local lineH = lineCnt -1 - lineIdx
        local columnW = columnIdx
        local posx = columnW * cellW
        local posy = lineH * cellH

        local data = lengedArr[index]
  
        local iconSpr = CCLoadSprite:createSprite(data[1])
        CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 36, true)
        iconSpr:setAnchorPoint(ccp(0.5,0.5))
        iconSpr:setPosition(ccp(originPos.x + posx ,originPos.y + posy))
        self.legendNode:addChild(iconSpr)


        local m_contentLabel = cc.LabelTTF:create()
        if (columnIdx < columnCnt - 1) then 
        
            m_contentLabel:setDimensions(cc.size(cellW - cellH, 0))
         end
       
        m_contentLabel:setString(getLang(data[2]))
        m_contentLabel:setColor(ccc3(221, 221, 221))
        m_contentLabel:setFontSize(18)
        m_contentLabel:setAnchorPoint(0,0.5)
        m_contentLabel:setPosition(ccp(originPos.x +posx + cellH * 0.5,originPos.y +posy ))
        m_contentLabel:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
        m_contentLabel:setHorizontalAlignment(kCCTextAlignmentLeft)
        self.legendNode:addChild(m_contentLabel)
    end 

     local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
     bg:setPreferredSize(cc.size(columnCnt * cellW + 20, lineCnt * cellH + 20))
     bg:setAnchorPoint(ccp(0.5,0))
     bg:setPositionY(-10)
     self.legendNode:addChild(bg,-1)
	-- bg:setContentSize(cc.size(136, 24))
	-- timeNode:addChild(bg)
    local winSize = cc.Director:getInstance():getIFWinSize()
    self.legendNode:setPosition(ccp(winSize.width * 0.52, 30))
    if   self.ipadLike then 
       
        self.legendNode:setPositionY(50)
    end 
   

   
end 
function SkyWarMiniMapView:initCentre()

    local colorLayer = cc.LayerColor:create(cc.c4b(255, 255, 0, 255))
    colorLayer:setContentSize(cc.size(20,20))
    --colorLayer:setAnchorPoint(ccp(0.5,0.5))
    
    local pointId = WorldController:call("getIndexByPoint", ccp(350,350))

    local mapPos = self:getMapPosByPointId(pointId)
    --mapPos.y = mapPos.y - margin1
    colorLayer:setTag(pointId)
    colorLayer:setPosition(mapPos.x -11, mapPos.y - 45)
    colorLayer:setZOrder(pointId)
    colorLayer:setOpacity(0)
    self.m_buildBatchNode:addChild(colorLayer)

end
function SkyWarMiniMapView:initEscortLine() --押镖线及文字

    
    local stations = {}


    for _,v in pairs( SBFEController.getInstance().station) do
        stations[#stations + 1] = v
    end 

    table.sort(stations,function(a,b) 

        return tonumber(a.index) < tonumber(b.index)
    end)
    
    self.mRotation =  {}
    for i = 1 ,#stations  do
        local v = stations[i]
        local index = tonumber(v.index) 
        local point = tonumber(v.point)

        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("camel_roman"..index..".png")

        if frame then 
            local icon = cc.Sprite:createWithSpriteFrame(frame)
            local mapPos = self:getMapPosByPointId(point)
            icon:setPosition(mapPos.x, mapPos.y +10)
            icon:setZOrder(99999)
            self.m_lineBatchNode:addChild(icon)
        end 
        
        local next = (i + 1)
        next =next >#stations and 1 or next 
        local nextData =  stations[next]
         
        local nextPoint = tonumber(nextData.point)
         

        local startPoint = self:getMapPosByPointId(point)
        local endPoint = self:getMapPosByPointId(nextPoint)
  
        
        local src = ccp(startPoint.x,startPoint.y -18) 
        local dst = ccp(endPoint.x,endPoint.y - 18)  

      
        local marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 20, 20)
        marchLine:setColor(cc.c3b(255,127,0))
         
        self.m_lineBatchNode:addChild(marchLine)
        self.mRotation[#self.mRotation + 1] = marchLine:getRotation()
    end 
end 


function SkyWarMiniMapView:addBackBtns()
    self.m_returnBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    if self.ipadLike then
        self.m_returnBtn:setScale(2)
        self.m_returnBtn:setPosition(btnSize.width, 240)
    else
        self.m_returnBtn:setPosition(btnSize.width / 2, 120)
    end

    local btnSp1 = CCLoadSprite:createSprite("fanhui.png")
    if self.ipadLike then btnSp1:setScale(2) end
    btnSp1:setPosition(self.m_returnBtn:getPosition())
    self:addChild(btnSp1)
end 

function SkyWarMiniMapView:addSginBtns()
    self.m_signBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_signBtn)

    local btnSize = self.m_signBtn:getContentSize()
    if self.ipadLike then
        self.m_signBtn:setScale(2)
        self.m_signBtn:setPosition(self.winSize.width - btnSize.width, 240)
    else
        self.m_signBtn:setPosition(self.winSize.width -btnSize.width / 2, 120)
    end

    local btnSp2 = CCLoadSprite:createSprite("tiankongzhanchangbuchong07.png")
    btnSp2:setScale(0.8)
    if self.ipadLike then btnSp2:setScale(1.6) end
    btnSp2:setPosition(self.m_signBtn:getPosition())
    self:addChild(btnSp2)
end 

function SkyWarMiniMapView:refreshCampData(ref)
    if SBFCampCtrl.getInstance().m_subFSM ~= SkyStageType.SKY_WAR then
        return
    end
    local tbl = dictToLuaTable(ref)

	local campRank = tbl.rank
    --local campData = SkyBattlefieldController.campData
    local layerSize = self:getContentSize()
   
    for i = 1,#campRank,1 do
        local cell = Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampScoreCell"):create()
        if cell then
            cell:upDataView(campRank[i])
            cell:setPosition(5+(153 + 5)*(i-1), layerSize.height -30 )
            self:addChild(cell)
        end
    end
end

function SkyWarMiniMapView:addAreaBtns()
    self.m_areaBtn = CCLoadSprite:createSprite("bnt_02.png")
    self:addChild(self.m_areaBtn)

    local btnSize = self.m_areaBtn:getContentSize()
    if self.ipadLike then
        self.m_areaBtn:setScale(2)
        self.m_areaBtn:setPosition(self.winSize.width - btnSize.width, 480)
    else
        self.m_areaBtn:setPosition(self.winSize.width -btnSize.width / 2, 240)
    end

    local btnSp2 = CCLoadSprite:createSprite("tiankongzhanchangbuchong19.png")
    btnSp2:setScale(0.6)
   
    if self.ipadLike then btnSp2:setScale(1.2) end
    local x , y  = self.m_areaBtn:getPosition()
    btnSp2:setPosition(ccp(x,y -10))
    self:addChild(btnSp2)
end 

function SkyWarMiniMapView:addFunctionBtns()

    
    self:addBackBtns()
    self:addSginBtns()
    self:addAreaBtns()
    self:initCampColorBtn()
    SBFCampCtrl.getInstance():reqRankData(SBFCampCtrl.getInstance().m_loop)
end

function SkyWarMiniMapView:initCampColorBtn()

     
    local btnNode = CCNode:create()
    self:addChild(btnNode)
   
    
    self.colroBtn = CCLoadSprite:createSprite("skyMinMapButton1.png")
    self.colroBtn:setScale(1.5)
    btnNode:addChild(self.colroBtn)
    
    self.colroBtnSign = CCLoadSprite:createSprite("skyMinMapButton2.png")
    self.colroBtnSign:setScale(1.5)

    local img2 = CCLoadSprite:createSprite("skyMinMapButton3.png")
    local img3 = CCLoadSprite:createSprite("skyMinMapButton5.png")
     
    local btnSize = self.colroBtn:getContentSize()
    local btnSize1 = self.colroBtnSign:getContentSize()

    --self.mult_camp_colors = false 
    local width = self.mult_camp_colors and (-btnSize.width/2 + 10)   or  (btnSize.width/2  - 10) 
   -- self:addChild(img1)

    btnNode:addChild(self.colroBtnSign)
    btnNode:addChild(img2)
    btnNode:addChild(img3)
     
    self.colroBtnSign:setPosition(width , 0)
    img2:setPosition(-btnSize.width/2 - 35 , 0)
    img3:setPosition(btnSize.width/2 + 35, 0)
   -- self.colroBtn:setPosition(btnSize.width, 240)

   
    local layerSize = self:getContentSize()
    if self.ipadLike then
        btnNode:setPosition(layerSize.width - btnSize.width / 2 - 100, layerSize.height - 100)
    else
        btnNode:setPosition(layerSize.width - btnSize.width / 2 - 100, layerSize.height - 100)
    end
   
    
end 
--初始话建筑标记

--   or tonumber(build.pointType)  == WorldCityType.SKY_GODDESS_OCCUPT
--                  or tonumber(build.pointType)  == WorldCityType.SKYBATTLEFIELD_OUTER_GATE 
--                  or tonumber(build.pointType)  == WorldCityType.SKYBATTLEFIELD_INNER_GATE 

function SkyWarMiniMapView:initMapBuild()
     
    self.buildSignArr =  {}

    for point,build in pairs(self.skCtrl.sky_build_data or {}) do 

      
        if tonumber(build.sky_build_state)  == SkyBattlefieldController.BuildState.destroy  
         and   ( tonumber(build.pointType)  == WorldCityType.SKYBATTLEFIELD_GODDESS ) then 
        elseif tonumber(build.pointType)  == WorldCityType.SKY_NPC then 

        else  
            self.buildSignArr[tostring(point)] = build

            local picName ,scale,pos=  self:getPicName(tonumber(build.pointType),build.sky_npc,build.sky_type)
            local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName..".png")
        
            if frame then
                local icon = cc.Sprite:createWithSpriteFrame(frame)
                icon:setAnchorPoint(ccp(0.5,0))
                icon:setScale(scale)
                build.signNode = icon
                self:addThing2Map(self.m_buildBatchNode, point, icon,pos)
            end
            
            --增加倒计时

            -- if self:isUpdateColor(build) then  --再闪烁当中的 建筑

            --     local timeNode = self:createCountdownNode()
            --     local mapPos = self:getMapPosByPointId(pointId)
            --     if pos then 
            --         mapPos.y =  mapPos.y + posOffset.y
            --         mapPos.x =  mapPos.x + posOffset.x
            --     end 
            --     mapPos.y = mapPos.y + margin + 20
            --     timeNode:setPosition(mapPos.x, mapPos.y)
            --     timeNode:setZOrder(pointId)
            --     timeNode:setName(pointId)
            --     self.m_timeBatchNode:addChild(timeNode)
            -- end 
            
        end 
       
    end 
end 

function SkyWarMiniMapView:createCountdownNode()
    -- 创建进度条的形式
    local timeNode = cc.Node:create()
    local timeBg = CCLoadSprite:createSprite("frame_02png.png")
    timeBg:setScaleX(0.4)
    timeBg:setScaleY(0.4)

    local timeBm = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))

    timeBm:setTag(666)
    timeBm:setPositionY(-38)
    timeBg:setPosition(-3, -38)
    timeNode:addChild(timeBg)
    timeNode:addChild(timeBm)
    --timeNode:setVisible(false)

    return timeNode
end
--阵营颜色
function SkyWarMiniMapView:getColorByCampId(campId) 
     
    -- ["1"] = cc.c3b(63,123,88),
    -- ["2"] = cc.c3b(149,75,37),
    -- ["3"] = cc.c3b(142,122,28),
    -- ["4"] = cc.c3b(29,45,122),
    if   self.mult_camp_colors then 
        return SkyBattlefieldController:getCampColor(campId) 
       -- return   cc.c3b(127,127,127)
    else 
          local myCampId  = tonumber(SkyBattlefieldController.myCampId) 
        
          if campId ~= -1 then 
            if tonumber(campId) == myCampId  then 
                 return  cc.c3b(0,82,206)
            end 
            return    cc.c3b(255,0,0)
          else 
            return  cc.c3b(127,127,127) 
          end 
         
    end 
   
   
end 


function SkyWarMiniMapView:updateEscortCarColor() --动态

    for _,car in pairs(self.arry_escort_cars or {}) do 
        local color = self:getColorByCampId(car.campId)
        car.sprite:setColor(color)
    end 
    
end 
function SkyWarMiniMapView:addEscortCar(param) --动态

  
    local data = dictToLuaTable(param)
     
    self.arry_escort_cars = {}
    for _,car in pairs(data.caravans or {}) do 

        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("sky_build_sign_car.png")

        if  frame then 
            local icon = cc.Sprite:createWithSpriteFrame(frame)
            icon:setScale(0.25)
            self:addThing2Map(self.m_escCarBatchNode, tonumber(car.point), icon,ccp(0,10))
            local color = self:getColorByCampId(car.campId)
            icon:setColor(color)

            self.arry_escort_cars[tostring(car.point)]  = {}
            self.arry_escort_cars[tostring(car.point)].campId = car.campId 
            self.arry_escort_cars[tostring(car.point)].sprite = icon

        end 
    end 
     
end




function SkyWarMiniMapView:addCar() --动态

    self.arry_cars = {}
    for _,car in pairs(SBFMController.getInstance().marchInfos or {}) do 

        if car:isDarts() then 
            local marchInfo  = {}
            local pic =  ""
            if tonumber(car.type)  == 3 then 
                pic = "sky_build_sign_godds.png" 
            else 
                pic = "sky_build_sign_car.png" 
            end 
        
        
            local x,y = car:getLocation()
            if   x and y then 
                local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
                 
                local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                local curPIndex = WorldController:call("getIndexByPoint", point)
                local mapPos = self:getMapPosByPointId(curPIndex)

                if frame then 
                    local icon = cc.Sprite:createWithSpriteFrame(frame)
                    marchInfo.signNode = icon
                   -- lbs_icon1
                    if  tostring(car.campId)  == tonumber(SkyBattlefieldController.myCampId) and tonumber(car.type)  == 3  then 
                        local frame1 = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbs_icon1.png")
                        local mySign = cc.Sprite:createWithSpriteFrame(frame1)
                        mySign:setAnchorPoint(ccp(0.5,0))
                        mySign:setPositionY(50)
                        marchInfo.signNode:addChild(mySign)
                    end 
                    marchInfo.signNode:setAnchorPoint(ccp(0.5,1))
                    marchInfo.signNode:setColor(cc.c3b(63,123,88))
                    marchInfo.signNode:setScale(0.3)
                    
                   
                    marchInfo.signNode:setPosition(mapPos.x, mapPos.y -5 )
                    marchInfo.signNode:setZOrder(999999)
                    marchInfo.signNode:setName(car.uuid)

                    self.m_carBatchNode:addChild(marchInfo.signNode)
                end 
                
                if tonumber(car.type)  == 3 and car:isBuild() then 
                else 
                    local line = self:createMarchLine(car)
                    marchInfo.line = line
                    marchInfo.line:setName("line_"..car.uuid)
                  --  marchInfo.line:setPosition(mapPos.x, mapPos.y -5 )
                  --   marchInfo.signNode:setPosition(mapPos.x, mapPos.y -5 )
                    self.m_lineBatchNode:addChild(marchInfo.line)
                end 
                 
                marchInfo.uuid = car.uuid
                self.arry_cars[car.uuid] = marchInfo


                -- if self:isUpdateCarColor(car) then  --马车

                --     local timeNode = self:createCountdownNode()
                --     if pos then 
                --         mapPos.y =  mapPos.y + posOffset.y
                --         mapPos.x =  mapPos.x + posOffset.x
                --     end 
                --     mapPos.y = mapPos.y + margin + 20
                --     timeNode:setPosition(mapPos.x, mapPos.y -5 )
                --     timeNode:setZOrder(999999)
                --     timeNode:setName(car.uuid)
                --     self.m_timeBatchNode:addChild(timeNode)
                -- end
            end 
        end 
    end 
end 
--ccp(self.startPoint.x, self.startPoint.y)
function SkyWarMiniMapView:getMinMapPos(x,y)
    local curPIndex = WorldController:call("getIndexByPoint", ccp(x,y))
    local mapPos = self:getMapPosByPointId(curPIndex)
    return mapPos
end 

function SkyWarMiniMapView:getAngleByPos(p1,p2)
    local x = p2.x - p1.x
    local y = p2.y - p1.y
    return math.atan2(y, x) * AngleConst
end

function SkyWarMiniMapView:getCarAngleByPos(p1,p2)
    local angle = self:getAngleByPos(p1, p2)
    angle = angle + 360
    angle = angle % 360

    return angle
end

function SkyWarMiniMapView:getDirection(startPos,endPos)
    local angle = self:getAngleByPos(startPos, endPos)
    angle = angle + 360
    angle = angle % 360

    local direction = 0
    if (angle >= 360 - AniAngle and angle <= 360)
        or (angle >= 0 and angle <= AniAngle) then
        direction = 0
    elseif angle > AniAngle and angle <= 90 - AniAngle then
        direction = 1
    elseif angle > 90 - AniAngle and angle <= 90 + AniAngle then
        direction = 2
    elseif angle > 90 + AniAngle and angle <= 180 - AniAngle then
        direction = 3
    elseif angle > 180 - AniAngle and angle <= 180 + AniAngle then
        direction = 4
    elseif angle > 180 + AniAngle and angle <= 270 - AniAngle then
        direction = 5
    elseif angle > 270 - AniAngle and angle <= 270 + AniAngle then
        direction = 6
    elseif angle > 270 + AniAngle and angle <= 360 - AniAngle then
        direction = 7
    end

    return direction
end


function SkyWarMiniMapView:createMarchLine(car)


    local startPoint = self:getMinMapPos(car.startPoint.x,car.startPoint.y)
    local endPoint = self:getMinMapPos(car.endPoint.x,car.endPoint.y)
  

    local distance = ccpDistance(startPoint, endPoint)
    local totalTime = (car.endTime - car.startTime) / 1000
    local speed = (distance / totalTime ) * 40

    local src = ccp(startPoint.x,startPoint.y - margin1) 
    local dst = ccp(endPoint.x,endPoint.y -  margin1)  

    local marchLine = CCLineBatchedSprite:call("createForLua", "foot64.png", src, dst, 20, speed)
    if car.ownerType == PlayerType.PlayerOther then
        marchLine:setColor(cc.c3b(255, 255, 255))
    else
        marchLine:setColor(cc.c3b(0, 255, 0))
    end

    return marchLine
end


function SkyWarMiniMapView:getPicName(type,id,dir)
    
    local  scale = 0.5
    if type == WorldCityType.SKYBATTLEFIELD_GODDESS or type == WorldCityType.SKY_GODDESS_OCCUPT then 
        return "sky_build_sign_godds",scale
    elseif type == WorldCityType.SKY_NPC then 
        scale = 0.3
        return "sky_build_sign_437_"..1,scale
    elseif type == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE then 
        return "sky_build_sign_"..type,scale
    --  return  "sky_build_sign_car",0.3
    elseif type == WorldCityType.SKYBATTLEFIELD_INNER_GATE or  type == WorldCityType.SKYBATTLEFIELD_OUTER_GATE then 

        if dir == "1" or dir == "3" then 
            return "sky_build_sign_gate2",0.4,ccp(-10,-5)
        end 

        return "sky_build_sign_gate1",0.4,ccp(-5,-3)

    elseif type == WorldCityType.SKY_MECHANICAL_CAMP or  type == WorldCityType.SKY_ASSEMBLY_HALL or  type == WorldCityType.SKY_BUILDING_LOCATION then 
       
           return "sky_build_sign_428",0.2
        
    else
        return "sky_build_sign_"..type,0.4
    end 
    return "",1
end 
function SkyWarMiniMapView:addSelfCasle()
    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local pointStr = string.format("%d;%d", selfPoint.x, selfPoint.y)
    self:addBuild(pointStr, "position_city.png", nil, 0.5)
end


function SkyWarMiniMapView:addBuild(pointStr, icon, sid, scale, sprColor, extNode)
    local pointTbl = string.split(pointStr, ";")
    local point = ccp(atoi(pointTbl[1]), atoi(pointTbl[2]))
    local pointId = WorldController:call("getIndexByPoint", point)
    local buildSp = CCLoadSprite:createSprite(icon)
    if sid then
        local des = cc.Label:create()
        des:setPosition(ccp(25, -10))
        des:setSystemFontSize(20)
        des:setColor(cc.c3b(255, 255, 255))
        des:setString(string.format("#%s", sid))
        buildSp:addChild(des)
    end
    buildSp:setScale(scale)
    if sprColor then
        buildSp:setColor(sprColor)
    end
    if extNode then
        local width = buildSp:getContentSize().width
        extNode:setPosition(ccp(width/2, 0))
        extNode:setScale(0.2/scale)
        buildSp:addChild(extNode)
    end
    self:addThing2Map(self.m_buildBatchNode, pointId, buildSp)
end


function SkyWarMiniMapView:addThing2MapAndZoder(batchNode, pointId, icon,zoder)
    pointId = atoi(pointId)
    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
       
        icon:setTag(pointId)
       
       -- mapPos.y = mapPos.y + margin
        icon:setPosition(mapPos.x + 10, mapPos.y -10)
        icon:setZOrder(zoder)
        batchNode:addChild(icon)
    end
end

function SkyWarMiniMapView:addThing2Map(batchNode, pointId, icon,posOffset)
    pointId = atoi(pointId)
    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
       
        icon:setTag(pointId)
       

        if posOffset then 
            mapPos.y =  mapPos.y + posOffset.y
            mapPos.x =  mapPos.x + posOffset.x
        end 
        mapPos.y = mapPos.y + margin
        icon:setPosition(mapPos.x, mapPos.y)
        icon:setZOrder(pointId)
        batchNode:addChild(icon)
    end
end

function SkyWarMiniMapView:getMapPosByPointId(pointId)
    local pt = WorldController:call("getPointByIndex", pointId)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self._current_tile_count_x / 2
    disPoint.y = pt.y - self._current_tile_count_y / 2

    local worldPt = ccp(0, 0)
    worldPt.x = self._current_map_width / 2 + (disPoint.x - disPoint.y) * _tile_width / 2 
    worldPt.y = self._current_map_height / 2 - (disPoint.x + disPoint.y) * _tile_height / 2
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function SkyWarMiniMapView:isOccupying(time) --是否再占领中
   
    return true 
end


function SkyWarMiniMapView:isTimeOver(time) --时间是否过期 时间戳 秒

    if not time  then 
        return false 
    end 

    if time <= 0  then 
        return false 
    end 

    local nowTime  = getTimeStamp()
    return time  >= nowTime
end 

function SkyWarMiniMapView:isUpdateColor(config)
    local skyoet =  tonumber(config.skyoet)
    return self:isTimeOver(skyoet) and  (tonumber(config.sky_temporary_camp_id) ~= -1) 
end 
function SkyWarMiniMapView:updateBuild() --小地图闪标记
    for k,v in pairs(self.buildSignArr or {}) do 
        
        if v.signNode and (
               tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_STRONGPOINT 
            or tonumber(v.pointType)  == WorldCityType.SKY_STRONGPOINT2 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_TAX_STATION 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_GATE_WAY 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_BIG_RESOURCE 
            or tonumber(v.pointType)  == WorldCityType.SKY_NPC 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_GODDESS 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_OUTER_GATE 
            or tonumber(v.pointType)  == WorldCityType.SKYBATTLEFIELD_INNER_GATE 
             or tonumber(v.pointType)  == WorldCityType.SKY_MECHANICAL_CAMP 
              or tonumber(v.pointType)  == WorldCityType.SKY_ASSEMBLY_HALL 
               or tonumber(v.pointType)  == WorldCityType.SKY_BUILDING_LOCATION 
         ) 
        then 
            local sky_camp_id =  tonumber(v.sky_camp_id) --初始阵营
            local sky_occupy_camp_id =  tonumber(v.sky_occupy_camp_id) --占领占领阵营
            local sky_temporary_camp_id =  tonumber(v.sky_temporary_camp_id) -- 临时阵营 
            if self:isUpdateColor(v) then  --闪烁
                local color1 = self:getColorByCampId(sky_temporary_camp_id) 
                local tmpCamp = (sky_occupy_camp_id ~= -1 ) and sky_occupy_camp_id or sky_camp_id
                local color2 =  self:getColorByCampId(tmpCamp) 
                v.signNode:setColor( (self.m_fream%2 == 0) and color1 or color2)


                -- local timeNode = self.m_timeBatchNode:getChildByName(pointType)

                -- if timeNode then 
                  
                --    local time = self:getFinishTime(tonumber(v.skyoet))
                --    local node = timeNode:getChildByTag(666)
                --    if node then
                --      node:setString(time)
                --    end 
                -- end 
            else  
                local tmpCamp = (sky_occupy_camp_id ~= -1 ) and sky_occupy_camp_id or sky_camp_id
                local color1 = self:getColorByCampId(tmpCamp) 
                v.signNode:setColor(color1)

                -- local timeNode = self.m_timeBatchNode:getChildByName(pointType)
                -- if timeNode then 
                --     timeNode:removeFromParent()
                -- end 
               
            end 
        end 
    end 
end 

 
function SkyWarMiniMapView:getFinishTime(time)

    if not time  then 
        return 0 
    end 

    if time <= 0  then 
        return 0 
    end 

    local nowTime  =   WorldController:call("getTime")
    return math.ceil((time  -  nowTime)/1000) 

end

function SkyWarMiniMapView:isUpdateCarColor(config)
    local skyoet =  tonumber(config.obtainEndTime)
    return self:isCarTimeOver(skyoet) and  (tonumber(config.sky_temporary_camp_id) ~= -1) 
end 

function SkyWarMiniMapView:isCarTimeOver(time) --时间是否过期 时间戳 秒

    if not time  then 
        return false 
    end 

    if time <= 0  then 
        return false 
    end 

    local nowTime  =   WorldController:call("getTime")
    return time  >= nowTime
end 

function SkyWarMiniMapView:getCampId(campId) --获得建筑初始阵营

    if not campId then 
        return -1
    end 

    if campId == "" then 
        return -1
    end 

    return tonumber(campId)
end 

function SkyWarMiniMapView:updateBigCar() --大矿车
    for   _,v  in pairs(self.arry_cars) do  

        local marchInfo =  SBFMController.getInstance():getMarchInfo(v.uuid)
 
        if marchInfo then 

        
         local x,y = marchInfo:getLocation()
         if   x and y then 
            local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
            local curPIndex = WorldController:call("getIndexByPoint", point)
            local mapPos = self:getMapPosByPointId(curPIndex)
            v.signNode:setPosition(mapPos.x, mapPos.y -5)
            
            -- local timeNode = self.m_timeBatchNode:getChildByName(v.uuid)

            -- if timeNode then 
            --     timeNode:setPosition(mapPos.x, mapPos.y -5)
            -- end 
         end 
         
         local skyoet =  tonumber(marchInfo.obtainEndTime or 0) /1000--占领倒计时 
         local sky_camp_id =  self:getCampId(marchInfo.campId) --初始阵营
         local sky_occupy_camp_id =  self:getCampId(marchInfo.obtainCampId) --占领占领阵营
         local sky_temporary_camp_id =   self:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营 

          if self:isUpdateCarColor(marchInfo) then 
            local color1 = self:getColorByCampId(sky_temporary_camp_id) 
            local tmpCamp = (sky_occupy_camp_id ~= -1 ) and sky_occupy_camp_id or sky_camp_id
            local color2 =  self:getColorByCampId(tmpCamp) 
            v.signNode:setColor( (self.m_fream%2 == 0) and color1 or color2)

            
            
            -- local timeNode = self.m_timeBatchNode:getChildByName(v.uuid)

            -- if timeNode then 
              
            --    local time = self:getFinishTime( tonumber(marchInfo.obtainEndTime))
            --    local node = timeNode:getChildByTag(666)
            --    if node then
            --      node:setString(time)
            --    end 
            -- end 
          else 

            -- local timeNode = self.m_timeBatchNode:getChildByName(v.uuid)
            -- if timeNode then 
            --     timeNode:removeFromParent()
            -- end 

            local tmpCamp = (sky_occupy_camp_id ~= -1 ) and sky_occupy_camp_id or sky_camp_id
            local color1 = self:getColorByCampId(tmpCamp) 
            v.signNode:setColor(color1)
          end 

        end 
     end 
end 

function SkyWarMiniMapView:onEnterFrame()
      self.m_fream = self.m_fream + 1
      registerScriptObserver(self, self.refreshCampData, "skyFightHandler.battleFieldRank")
      self:updateBuild()
      self:updateBigCar()
end
function SkyWarMiniMapView:updateMember(tbl)

    local myUid = GlobalDataCtr.getUuid()
    for _,v in pairs(tbl.campMember or {} ) do 
     
        local icon = ""

        if v.uid == tostring(myUid) then
            icon = "position_city.png"
        else 
            if tonumber(v.position ) == 1 then 
                icon = "position_lord.png"
            elseif  tonumber(v.position) ==2 then 
                icon = "position_civFort.png"
            else 
                icon = "position_alli.png"
                
            end  
           
        end 
        local player = CCLoadSprite:createSprite(icon)
        player:setScale(0.5)
      --  player:setZOrder(9999)
        local pointId = tonumber(v.pointId)

        
        self:addThing2MapAndZoder(self.m_buildBatchNode, pointId, player,99999999)
    end 
end 
function SkyWarMiniMapView:onEnter()
    UIComponent:call("showPopupView", 5)
    
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
  --  registerScriptObserver(self, self.updateAll, "MsgUpdateSW_MainView")
    
    gNotifierCenter:listen("sky_mini_map_member", self.updateMember, self) 
    SkyBattlefieldController:requestCampMember()

    self:initMapBuild()
    self:addCar()
    self:initEscortLine()
    self:initCentre()
   -- self:addEscortCar()
    self:onEnterFrame()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    
    registerScriptObserver(self, self.onMoveMap, "Msg_skybattle_map_movecamera")
    registerScriptObserver(self, self.addEscortCar,"SKY_COMMERCIAL_MINIMAPDATA")
    

    if  SkyBattlefieldController.currentStage ~=  SkyStageType.SKY_WAR then --大战没有
        SBFEController.getInstance():miniMap()
    end
   
    -- local TAG_WIDTH = 1788 
    -- local TAG_HEIGHT = 1771
--    local Utils = Drequire('game.formationTrain.utils.Utils')
--     local pNode = utils.createSpine("sk_skyGuide_sp1","out_side","sk_skyGuide_sp1")
--     self:addChild(pNode)
--     pNode:setPosition(ccp(0,self.winSize.height/2))
    --Msg_skybattle_map_movecamera
   -- gNotifierCenter:listen("MsgUpdateFightKingMapOccupyInfo", self.refreshFightKingView, self)
end

function SkyWarMiniMapView:onExit()
    unregisterScriptObserver(self, "skyFightHandler.battleFieldRank")
    self:getScheduler():unscheduleScriptEntry(self.entryId)
   -- unregisterScriptObserver(self, "MsgUpdateSW_MainView")

    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
	gNotifierCenter:ignore("sky_mini_map_member", self.updateMember, self) 
   
    unregisterScriptObserver(self, "Msg_skybattle_map_movecamera")
    unregisterScriptObserver(self, "SKY_COMMERCIAL_MINIMAPDATA")
    gNotifierCenter:ignoreScope(self)
end

function SkyWarMiniMapView:onMoveMap(x, y)

  --  self.scrollView:setContentOffset(x,y)

    local function callback()  end
    local func = cc.CallFunc:create(callback)
    local dst = ccp(- 1180+ self.winSize.width / 2, self.winSize.height / 2 + 50 )

    self.m_viewPort:call("scrollTo", dst, func, true)
end


function SkyWarMiniMapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)

    return true
end

function SkyWarMiniMapView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function SkyWarMiniMapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if self.m_openBtns then return end

    SoundController:call("playEffects", Music_Sfx_click_button)

   
    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:doClickBackBtn() 
    elseif isTouchInsideVis(self.colroBtn, x, y) then
            self:doClickColorBtn() 
    elseif isTouchInsideVis(self.m_signBtn, x, y) then
        self:doClickSignBtn()
    elseif isTouchInsideVis(self.m_areaBtn, x, y) then
        self:doClickAreaBtn()
        
    else 
        local touchIndex = -1
        local carChild = self.m_carBatchNode:getChildren()
        for i = 1,#carChild do
            if isTouchInsideVis(carChild[i], x, y) then

                local uuid =  carChild[i]:getName()
                if uuid and uuid ~= "" then 
                  march  =    SBFMController.getInstance():getMarchInfo(uuid)
                  if march then
                    local x , y  = march:getLocation()
                    local point  = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                    touchIndex = WorldController:call("getIndexByPoint", point)
                  end 
                end 
              
                break
            end
        end
        
        local bChildren = self.m_escCarBatchNode:getChildren()
        for i = 1,#bChildren do
            if isTouchInsideVis(bChildren[i], x, y) then
                touchIndex = bChildren[i]:getTag()
                break
            end
        end

        local bChildren = self.m_buildBatchNode:getChildren()
        for i = 1,#bChildren do
            if isTouchInsideVis(bChildren[i], x, y) then
                touchIndex = bChildren[i]:getTag()
                break
            end
        end
        

        
        local pt = ccp(0, 0)
        local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
        if touchIndex ~= - 1 then
            pt = WorldController:call("getPointByIndex", touchIndex)
        else
            pt = self:getWorldPointByPoint(nodeSpace)
        end

        if WorldController:call("isInMap", pt.x, pt.y) then
            local instance = WorldMapView:call("instance")
            if instance then
                instance:call("removeCover")
                instance:call("gotoTilePoint", pt, self.currentServerId)

                local function callback() self:moveBack() end
                local func = cc.CallFunc:create(callback)
                local dst = ccp(-nodeSpace.x + self.winSize.width / 2, -nodeSpace.y + self.winSize.height / 2)

                self.m_viewPort:call("scrollTo", dst, func, true)
            end
        end     
    end
end

function SkyWarMiniMapView:getWorldPointByPoint(pt)
    local rp = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / TAG_WIDTH * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / TAG_WIDTH * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2
    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

function SkyWarMiniMapView:getPointByWorldPoint2(pt)
    local rp = ccp(0, 0)
    rp.x = pt.x - self._current_map_width / 2
    rp.y = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale = self.ipadLike and MINIMAP_HD_SCALE or MINIMAP_SCALE
    
    miniPtSub.x = rp.x * TAG_WIDTH * scale / self._current_map_width 
    miniPtSub.y = rp.y * TAG_WIDTH * scale / self._current_map_width  
    
    local minPt = ccp(0, 0)
    local rpp = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x = miniPtSub.x + rpp.x
    minPt.y = miniPtSub.y + rpp.y

    return minPt
end

function SkyWarMiniMapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self.viewCenterPoint.x
    disPoint.y = pt.y - self.viewCenterPoint.y

    local rp = ccp(0, 0)
    rp.x = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    return rp
end

function SkyWarMiniMapView:getTileMapPointByViewPoint(viewPoint)
    local disPoint = ccp(0, 0)
    disPoint.x = viewPoint.x - self._current_map_width / 2
    disPoint.y = viewPoint.y - self._current_map_height / 2
    local x = disPoint.x / _tile_width * 2
    local y = disPoint.y / _tile_height * 2
    local a = x - y
    local b = -x - y

    if a > 0 then
        a = (a + 1) / 2
    elseif a < 0 then
        a = (a - 1) / 2
    end

    if b > 0 then
        b = (b + 1) / 2
    elseif b < 0 then
        b = (b - 1) / 2
    end

    a = math.floor(a)
    b = math.floor(b)
    return ccp(math.floor(self._current_tile_count_x / 2) + a, math.floor(self._current_tile_count_y / 2) + b)
end

function SkyWarMiniMapView:moveBack()
    local s = 6.0
    local time = 0.4

    local x, y = self.m_container:getPosition()
    local pt = ccp(x - self.winSize.width / 2, y - self.winSize.height / 2)
    pt.x = pt.x * s + self.winSize.width / 2
    pt.y = pt.y * s + self.winSize.height / 2
    
    local moveTo = cc.MoveTo:create(time, pt)
    local scaleTo = cc.ScaleTo:create(time, s)
    local spawn = cc.Spawn:create(moveTo, scaleTo)
    local function close() self:call("closeSelf") end
    local func = cc.CallFunc:create(close)
    local seq = cc.Sequence:create(spawn, func)

    self.m_container:stopAllActions()
    self.m_container:runAction(seq)
end



function SkyWarMiniMapView:doClickAreaBtn()

    local isVisible = self.m_areaNode:isVisible()
    isVisible = not isVisible
    self.m_areaNode:setVisible(isVisible)
    self.m_areaNameNode:setVisible(isVisible)
    
    self:stopAllActions()

    if isVisible then 
        self:playActionByName()
    end 
    
end 

function SkyWarMiniMapView:doClickSignBtn()

    local isVisible = self.legendNode:isVisible()

    isVisible = not isVisible
    self.legendNode:setVisible(isVisible)
end 
function SkyWarMiniMapView:doClickColorBtn()
   
    --self:onMoveMap()
    self.mult_camp_colors = not self.mult_camp_colors
    
    local key =  myUUid.."_"..mult_camp_colors_key
    local isMult = ccud:setBoolForKey(key,self.mult_camp_colors)
    ccud:flush()
    
    
    if self.mult_camp_colors then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661200"))
    else 
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("52661201"))
    end 

    self:updateCampTitleBg()
    self:updateEscortCarColor()
    


    local btnSize = self.colroBtn:getContentSize()
    local btnSize1 = self.colroBtnSign:getContentSize()
    local width = self.mult_camp_colors and (-btnSize.width/2 + 10)   or  (btnSize.width/2  - 10) 
    self.colroBtnSign:setPosition(width , 0)
    
    local playerInfo = GlobalData:call("getPlayerInfo")
    local battlefieldIdentificationId = playerInfo:getProperty("battlefieldIdentificationId")
    local battlefieldCampId = playerInfo:getProperty("battlefieldCampId")
    LogController:postEventLog("BI_SKY_BATTLE_CAMP_COLOR", {uid=PlayerInfoController:getUid(),battleId = battlefieldIdentificationId ,campId = battlefieldCampId ,color = self.mult_camp_colors and  "1" or "2",})
end

function SkyWarMiniMapView:doClickBackBtn()
    -- self:call("closeSelf")
    PopupViewController:call("removeLastPopupView")
end
                        
return SkyWarMiniMapView