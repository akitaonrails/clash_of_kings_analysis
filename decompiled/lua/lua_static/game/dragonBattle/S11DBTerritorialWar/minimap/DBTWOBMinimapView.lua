--[[********************************************************************************************
 ***                                        COK - 巨龙领土战OB                                 ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          缩略地图                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTWOBMinimapView = class("DBTWOBMinimapView", PopupBaseView)
local MINIMAP_SCALE = 1
local TroopCountTag = 201
local margin = 0

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:create()
    local view = DBTWOBMinimapView.new()
    if view:initView() then return view end
end

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:ctor()
    self.m_mapW                = 0
    self.m_mapH                = 0
    self.buildMap              = {}
    self.buildPointMap         = {} --存储建筑的在小地图的坐标，给马车线使用
    self.m_openBuildRecordFlag = false

    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
    -- Dprint("markjyp-blueAID:", self.blueAID, "redAID:", self.redAID)
    self.ctl = require("game.dragonBattle.DragonBattleOBController").getInstance()
    
    self.currentServerId       = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    self._current_map_width    = WorldController:call("getInstance"):getProperty("_current_map_width")
    self._current_map_height   = WorldController:call("getInstance"):getProperty("_current_map_height")
    self._current_tile_count_x = WorldController:call("getInstance"):getProperty("_current_tile_count_x")
    self._current_tile_count_y = WorldController:call("getInstance"):getProperty("_current_tile_count_y")
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:initView()
    if self:init(true, 5) == false then 
        return false 
    end

    self.ctl:setMiniMapShowState(true)

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face3")
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")

    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    local bgLayer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255), self.winSize.width, self.winSize.height)
	self:addChild(bgLayer)--markd

    self.m_container         = cc.Node:create()

    self.m_mapBatchNode      = cc.Node:create()
    self.m_buildBatchNode    = cc.Node:create()
    self.m_nameBatchNode     = cc.Node:create()--name/time/rate
    self.m_carrLineBatchNode = cc.Node:create()
    self.m_carrBatchNode     = cc.Node:create()
    self.m_marchBatchNode = cc.SpriteBatchNode:create("foot64_ob.png")
    self.m_playerBatchNode = cc.Node:create()
    self.m_troopBatchNode = cc.Node:create()
    self.m_buildTipBatchNode = cc.Node:create()
    self.m_crystalBatchNode  = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode         )
    self.m_container:addChild(self.m_buildBatchNode,    1 )
    self.m_container:addChild(self.m_crystalBatchNode,  2 )
    self.m_container:addChild(self.m_nameBatchNode,     3 )
    self.m_container:addChild(self.m_carrLineBatchNode, 4 )
    self.m_container:addChild(self.m_carrBatchNode,     5 )
    self.m_container:addChild(self.m_marchBatchNode,    6 )
    self.m_container:addChild(self.m_playerBatchNode,   7 )
    self.m_container:addChild(self.m_troopBatchNode,    8 )
    self.m_container:addChild(self.m_buildTipBatchNode, 9 )

    self.marchLines = {}
    self.marchTroops = {}
    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.m_mapW = 1920
    self.m_mapH = self.winSize.height

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))

    --居中
    local centerX = self.winSize.width  / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    self:addDBStatusBtn()
    self:addBackBtn()
    self:initMap()

    self:setTag(HFVIEWPORT_VIEW_TAG)

    -- 顶栏&底栏
    self.upNode = Drequire("game.dragonBattle.DragonBattleOBUpNode"):create()
    self.upNode:showMarchSelect(true)
    self:addChild(self.upNode)
    
    self.downNode = Drequire("game.dragonBattle.DragonBattleOBDownNode"):create()
    self:addChild(self.downNode)

    return true
end
--[[********************************************************************************************
 * addDBStatusBtn -- 添加侧边按钮                                                                *
 *                                                                                             *
 *=============================================================================================]]
 function DBTWOBMinimapView:addDBStatusBtn()
    -- 战斗记录
    local recordNode = cc.Node:create()
    self:addChild(recordNode)

    if self.ipadLike then
        recordNode:setScale(2)
        recordNode:setPosition(self.winSize.width - 100, self.winSize.height - 500)
    else
        recordNode:setPosition(self.winSize.width - 50, self.winSize.height - 300)
    end
    
    self.m_dbRecordBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_dbRecordBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "icon_junshixiangqing.png")
    icon:setPosition(0, 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("5200277"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    recordNode:addChild(self.m_dbRecordBtn)
    recordNode:addChild(icon)
    recordNode:addChild(label)

    if CCCommonUtilsForLua:isFunOpenByKey("dragon_record_on") then
        self.m_dbRecordBtn:setVisible(true)
        recordNode:setVisible(true)
    else
        self.m_dbRecordBtn:setVisible(true)
        recordNode:setVisible(true)
    end

    -- 指挥
    local dataNode = cc.Node:create()
    self:addChild(dataNode)

    if self.ipadLike then
        dataNode:setScale(2)
        dataNode:setPosition(self.winSize.width - 100, self.winSize.height - 700)
    else
        dataNode:setPosition(self.winSize.width - 50, self.winSize.height - 400)
    end
    
    self.m_dbDataBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_dbDataBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "dragonDataBtn.png")
    icon:setPosition(0, 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("52525385"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    dataNode:addChild(self.m_dbDataBtn)
    dataNode:addChild(icon)
    dataNode:addChild(label)

    if CCCommonUtilsForLua:isFunOpenByKey("wa_data_on") then
        self.m_dbDataBtn:setVisible(true)
        dataNode:setVisible(true)
    else
        self.m_dbDataBtn:setVisible(true)
        dataNode:setVisible(true)
    end

    -- 战场mvp
    local mvpNode = cc.Node:create()
    self:addChild(mvpNode)

    if self.ipadLike then
        mvpNode:setScale(2)
        mvpNode:setPosition(self.winSize.width - 100, self.winSize.height - 900)
    else
        mvpNode:setPosition(self.winSize.width - 50, self.winSize.height - 500)
    end
    
    self.m_obMvpBtn = CCLoadSprite:call("createSprite", "new_iconBg.png")
    self.m_obMvpBtn:setScale(0.8)

    local icon = CCLoadSprite:call("createSprite", "dragonObMvpEntryIcon.png")
    icon:setPosition(0, 0)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("9711067"), "Helvetica", 18, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 204, 119))
    label:setPosition(0, -30)
    
    mvpNode:addChild(self.m_obMvpBtn)
    mvpNode:addChild(icon)
    mvpNode:addChild(label)
    -- local a = CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
    -- local b = GlobalData:call("shared"):getProperty("obing")
    if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
        and CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
        and GlobalData:call("shared"):getProperty("obing") then
        self.m_obMvpBtn:setVisible(true)
        mvpNode:setVisible(true)
    else
        self.m_obMvpBtn:setVisible(false)
        mvpNode:setVisible(false)
    end
end

 --[[********************************************************************************************
 * addBackBtn -- 添加返回按钮                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:addBackBtn()
    self.m_returnBtn = CCLoadSprite:createSprite("icon_01.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    self.m_returnBtn:setPosition(btnSize.width / 2, 168)
end

 --[[********************************************************************************************
 * initMap -- 初始化地图                                                                         *
 *            地图的缩略图是由4张图拼接而成                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:initMap()
    local arrAnchor = {ccp(1, 0), ccp(0, 0), ccp(1, 1), ccp(0, 1)}
    for i = 1, 4 do
        local picStr = string.format( "twminimap_%d.png", i)
        local spr    = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(self.viewCenterPoint)
        self.m_mapBatchNode:addChild(spr)
    end
end

function DBTWOBMinimapView:onEnterFrame()
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, march in ipairs(self.marchData or {}) do
        if math.floor(atoi(march.arriveTime) / 1000) == nowSec 
            or math.floor(atoi(march.marchStartTime) / 1000) == nowSec then
                self.ctl:requestOBMarchData(march.uuid)
            break
        end
    end

    self:updateBuildDetail()
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:onEnter()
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

    registerScriptObserver(self, self.drawCarrLine, "DBTerritorialWarInfoWithRouteChange")
    registerScriptObserver(self, self.updateAll, "DRAGON_OB_REFRESH")
    registerScriptObserver(self, self.updateMember, "DRAGON_OB_REFRESH_POINT")
    registerScriptObserver(self, self.updateBuild, "DRAGON_OB_REFRESH_BUILD")
    registerScriptObserver(self, self.updateMarch, "DRAGON_OB_REFRESH_MARCH")
    registerScriptObserver(self, self.updateOneBuild, "DRAGON_OB_REFRESH_ONE_BUILD")

    self:updateAll()
    registerScriptObserver(self, self.drawCarrLine, "MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
    self:onEnterFrame()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)
    self.entryId = nil
    unregisterScriptObserver(self, "MSG_DBTERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
	unregisterScriptObserver(self, "DBTerritorialWarInfoWithRouteChange")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_POINT")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_BUILD")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_MARCH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_ONE_BUILD")

    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end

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
end

 --[[********************************************************************************************
 * onTouchBegan --                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

 --[[********************************************************************************************
 * onTouchMoved -- 不做任何操作                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:onTouchMoved(x, y)

end

 --[[********************************************************************************************
 * onTouchEnded -- 点击结束                                                                      *
 *                 这里要做多个判断                                                               *
 *                 如果点到 返回按钮，则调用 closeSelf，关闭界面                                     *
 *                 如果点击到地图,则做坐标转换，跳转到大地图                                          *
 *                 如果点击到地图上的建筑，则直接搜索大地图中的建筑位置，并跳转                          *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:closeSelf() -- 左下角 关闭小地图 按钮  
        return
    end
    if isTouchInsideVis(self.m_dbRecordBtn, x, y) then
        self:doClickDBRecordBtn()
        return
    elseif isTouchInsideVis(self.m_dbDataBtn, x, y) then
        self:doClickDBDataBtn()
        return
    elseif isTouchInsideVis(self.m_obMvpBtn, x, y) then
        self:doClickObMvpBtn()  
        return
    end

    local touchIndex = -1
    local bChildren = self.m_buildBatchNode:getChildren()
    for i = 1,#bChildren do
        if isTouchInsideVis(bChildren[i], x, y) then
            touchIndex = bChildren[i]:getTag()
            break
        end
    end

    if touchIndex == -1 then
        local pChildren = self.m_playerBatchNode:getChildren()
        for i = 1,#pChildren do
            if isTouchInsideVis(pChildren[i], x, y) then
                touchIndex = pChildren[i]:getTag()
                break
            end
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

 --[[********************************************************************************************
 * drawCarrLine -- 绘制 马车行军线 和 实时马车位置数据                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:drawCarrLine()
    local tagNum       = 0
    if not self.carrIcons then
        self.carrIcons = {}
    end
    local carrInfo     = DBTerritorialWarController.getInstance().carrCtl:getAllStationLists()
    self.carrInfoCache = carrInfo
    self.m_carrLineBatchNode:removeAllChildren()
    for _uuid, v in pairs(self.carrIcons) do 
        if not carrInfo[_uuid] then
            self.m_carrBatchNode:removeChild(v)
            self.carrIcons[_uuid] = nil
        end
    end

    for _, v in pairs(carrInfo) do
        local stationList       = v.allStationList
        local stationBuildIds   = string.split(stationList, ";")
        local curStationBuildId = stationBuildIds[1]
        v.curStationBuildId     = curStationBuildId

        for i, sl in pairs(stationBuildIds) do 
            if sl == v.nextBuildingId then 
                v.curStationBuildId = curStationBuildId
            end
            curStationBuildId = sl
        end

        for i, sl in pairs(stationBuildIds) do 
            if stationBuildIds[i+1] == nil then break end
            local tag = tagNum
            tagNum    = tagNum+1
            local src = self.buildPointMap[sl]
            local dst = self.buildPointMap[stationBuildIds[i+1]]
            if src == nil or dst == nil then 
                break 
            end
            local marchLine = self.m_carrLineBatchNode:getChildByTag(tag)
            if not marchLine then 
                marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 40, 10)
                marchLine:setColor(cc.c3b(252, 127, 2))
                marchLine:setTag(tag)
                self.m_carrLineBatchNode:addChild(marchLine)
            else
                marchLine:call("updateStartAndEnd", src, dst)
            end
        end

        -- dump(self.carrInfoCache)
        --根据马车数据，创建实时马车标识
        local iconName = "julong_icon_machexiao.png"
        if v.isBig then 
            iconName = "julong_icon_macheda.png"
        end
        local srcP = self.buildPointMap[v.curStationBuildId]
        local dstP = self.buildPointMap[v.nextBuildingId]
        if srcP == nil or dstP == nil then
            break
        end
        local dir  = DBTerritorialWarController.getInstance().carrCtl:getAngle(srcP.x, srcP.y, dstP.x, dstP.y)
        local scaX = 1
        local rota = 0

        if dir == 7 or dir == 1 then 
            scaX = -1
        end

        if dir == 2 then 
            rota = 90
        end

        local carrTag = atoi(v.index)
        local carrIconNode = self.m_carrBatchNode:getChildByTag(carrTag)
        if not carrIconNode then
            carrIconNode = cc.Node:create()
            local carrIconSpr = CCLoadSprite:call("createSprite", iconName)
            carrIconSpr:setTag(1)
            carrIconNode:addChild(carrIconSpr)
            carrIconNode:setTag(carrTag)
            self.carrIcons[v.uuid] = carrIconNode
            self.m_carrBatchNode:addChild( carrIconNode )
        end
        local carrIconSpr = carrIconNode:getChildByTag(1)
        if carrIconSpr then
            carrIconSpr:setScaleX(   scaX )
            carrIconSpr:setRotation( rota )
            local campColor =  DBTerritorialWarController.getInstance():getCampColor(tostring(v.campId))
            carrIconSpr:setColor(campColor)
        end
        self:updCarriageTitle(v, true, dir)
    end

    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end
    local function update(dt) self:update(dt) end 
    self.entryC = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

function DBTWOBMinimapView:update(dt)
    self:updateCarrIconAnim(dt) 
    self:updateCarrLine(dt)
end

function DBTWOBMinimapView:updateCarrLine(dt)
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, march in ipairs(self.marchCarrData) do
        local sourceId = atoi(march.sourceId)
        local targetId = atoi(march.targetId)

        local show = false
        local marchStartTime = math.floor(atoi(march.marchStartTime) / 1000)
        local arriveTime = math.floor(atoi(march.arriveTime) / 1000)
        local isBackMarch = false
        if atoi(march.joinCount) == 0 and atoi(march.soldiers) == 0 then
            isBackMarch = true
        end
        if nowSec >= marchStartTime and nowSec < arriveTime and isBackMarch == false then show = true end
        if march.marchType == "0" and self.ctl.showPersonMarch == false then --个人行军
            show = false
        end

        if show and sourceId > 0 and targetId > 0 then
            local src = self:getMapPosByPointId(sourceId, march)
            src.y = src.y + margin
            local dst = self:getMapPosByPointId(targetId, march)
            dst.y = dst.y + margin
            local marchLine = self.marchLines[march.uuid]
            if marchLine then
                marchLine:call("updateStartAndEnd", src, dst)
            end
            local total = arriveTime - marchStartTime
            local left = arriveTime - nowSec
            local percent = 1 - left / total

            local subx = dst.x - src.x
            local suby = dst.y - src.y
            local ps = src.x + subx * percent
            local py = src.y + suby * percent

            local troopNode = self.marchTroops[march.uuid]
            if troopNode then
                troopNode:stopAllActions()
                troopNode:setPosition(ps, py - 5)
                local moveTo = cc.MoveTo:create(left, dst)
                troopNode:runAction(moveTo)
            end
        end
    end
end

 --[[********************************************************************************************
 * updateCarrIconAnim -- 更新马车 标识 位置 移动                                                   *
 *                       这个函数单独走一个定时器刷新, 查 entryC 即可                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:updateCarrIconAnim()
    if self.carrInfoCache == nil then 
        return 
    end

    for _, v in pairs(self.carrInfoCache) do
        if self.carrIcons[v.uuid] == nil then
            return 
        end
        local now  = getTimeStamp()
        local curT = now - v.startTime/1000
        local totT = (v.arrivalTime - v.startTime)/1000
        local sclT = curT / totT

        if sclT > 1 then 
            sclT = 1
        end

        local srcP = self.buildPointMap[v.curStationBuildId]
        local dstP = self.buildPointMap[v.nextBuildingId] 
        if srcP == nil or dstP == nil then 
            break 
        end
        local nowX = (dstP.x - srcP.x) * sclT + srcP.x
        local nowY = (dstP.y - srcP.y) * sclT + srcP.y
        self.carrIcons[v.uuid]:setPosition( ccp(nowX, nowY) )
    end
end

 --[[********************************************************************************************
 * getWorldPointByPoint -- 根据 小地图上的点位置，转换为大地图点位置                                  *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:getWorldPointByPoint(pt)
    local rp        = self:getRealPosByPoint(self.viewCenterPoint)
    local miniPtSub = ccp(pt.x - rp.x, pt.y - rp.y)
    local scale     = MINIMAP_SCALE
    
    miniPtSub.x = miniPtSub.x * self._current_map_width / 1920 * scale
    miniPtSub.y = miniPtSub.y * self._current_map_width / 1920 * scale
    
    miniPtSub.x = miniPtSub.x + self._current_map_width / 2
    miniPtSub.y = miniPtSub.y + self._current_map_height / 2

    local fp = self:getTileMapPointByViewPoint(miniPtSub)
    return fp
end

 --[[********************************************************************************************
 * getPointByWorldPoint2 -- 根据 大地图上的位置，转换为小地图坐标                                    *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:getPointByWorldPoint2(pt)
    local rp        = ccp(0, 0)
    rp.x            = pt.x - self._current_map_width / 2
    rp.y            = pt.y - self._current_map_height / 2
    
    local miniPtSub = ccp(0, 0)
    local scale     = MINIMAP_SCALE
    
    miniPtSub.x     = rp.x * 1920 * scale / self._current_map_width 
    miniPtSub.y     = rp.y * 1136 * scale / self._current_map_height  
        
    local minPt     = ccp(0, 0)
    local rpp       = self:getRealPosByPoint(self.viewCenterPoint)
    minPt.x         = miniPtSub.x + rpp.x
    minPt.y         = miniPtSub.y + rpp.y

    return minPt
end

 --[[********************************************************************************************
 * getRealPosByPoint -- 获取真实坐标                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:getRealPosByPoint(pt)
    local disPoint = ccp(0, 0)
    disPoint.x     = pt.x - self.viewCenterPoint.x
    disPoint.y     = pt.y - self.viewCenterPoint.y

    local rp       = ccp(0, 0)
    rp.x           = self.viewCenterPoint.x + (disPoint.x - disPoint.y) * _tile_width / 2
    rp.y           = self.viewCenterPoint.y + (disPoint.x + disPoint.y) * _tile_height / 2
    return rp
end

 --[[********************************************************************************************
 * getTileMapPointByViewPoint --                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:getTileMapPointByViewPoint(viewPoint)
    local disPoint = ccp(0, 0)
    disPoint.x     = viewPoint.x - self._current_map_width / 2
    disPoint.y     = viewPoint.y - self._current_map_height / 2
    local x        = disPoint.x / _tile_width * 2
    local y        = disPoint.y / _tile_height * 2
    local a        = x - y
    local b        = -x - y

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

 --[[********************************************************************************************
 * moveBack -- 当在小地图上 点击了某一个位置，对地图播放一个放大动画，然后关闭窗口，跳转到大地图对应位置      *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:moveBack()
    local function close() self:closeSelf() end

    local s       = 6.0
    local time    = 0.4

    local x, y    = self.m_container:getPosition()
    local pt      = ccp(x - self.winSize.width / 2, y - self.winSize.height / 2)
    pt.x          = pt.x * s + self.winSize.width / 2
    pt.y          = pt.y * s + self.winSize.height / 2
    
    local moveTo  = cc.MoveTo:create(time, pt)
    local scaleTo = cc.ScaleTo:create(time, s)
    local spawn   = cc.Spawn:create(moveTo, scaleTo)
    local func    = cc.CallFunc:create(close)
    local seq     = cc.Sequence:create(spawn, func)

    self.m_container:stopAllActions()
    self.m_container:runAction(seq)
end

-- 战斗记录
function DBTWOBMinimapView:doClickDBRecordBtn(params)
	local view = Drequire("game.dragonBattle.DragonBattleRecordView"):create(params)
    if view then
        view:setInOtherView()
        self:addChild(view)
    end
end

-- 指挥
function DBTWOBMinimapView:doClickDBDataBtn()
    local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView"):create()
    PopupViewController:addPopupView(view)
end

-- 战场mvp
function DBTWOBMinimapView:doClickObMvpBtn()
    local view = Drequire("game.dragonBattle.DragonBattleObMvpCmpView"):create()
	if view then PopupViewController:addPopupView(view) end
end

-- 关闭
function DBTWOBMinimapView:closeSelf()
    self.ctl:setMiniMapShowState(false)
	PopupViewController:call("removePopupView", self)
end

 --[[********************************************************************************************
 * getPlayerSpr -- 获取玩家标记 图片                                                              *
 *                                                                                             *
 *=============================================================================================]]
function DBTWOBMinimapView:getPlayerSpr(uid, isLeader)
    local picName    = "position_alli.png"
    local scaleValue = 1
    if isLeader == "1" then 
        picName = "position_lord.png"
        scaleValue = 0.4
    end
    if uid == PlayerInfoController:getUid() then 
        picName = "position_city.png"
        scaleValue = 0.4
    end
    local spr = CCLoadSprite:createSprite(picName)
    spr:setAnchorPoint(0.5, 0)
    spr:setScale(scaleValue)
    return spr
end

--[[********************************************************************************************
* getBuildingCfg -- 获取建筑配置                                                                *
*                                                                                             *
*=============================================================================================]]
function DBTWOBMinimapView:getBuildingCfg(buildId)
    local config = DBTerritorialWarController.getInstance():getBuildingConfig( buildId )
    return config
end

function DBTWOBMinimapView:updateAll()
    self:updateBuild()
    self:updateMember()
    self:drawCarrLine()
    self:updateMarch()
end

function DBTWOBMinimapView:updateBuild()
    self.buildData = self.ctl:getBuildData()
    -- dump(self.buildData, "DBTWOBMinimapView.buildData")
    if sizen(self.buildMap) == 0 then
        for _,  build in pairs(self.buildData) do
            local pointId = atoi(build.pointId)
            local allianceId = build.allianceId
            local buildCfg = self:getBuildingCfg(build.buildId)
            if pointId > 0 and buildCfg then
                local icon = buildCfg.miniSkinName
                local buildSp = CCLoadSprite:createSprite(icon .. ".png")
                buildSp:setScale(0.5)
                self:addThing2Map(self.m_buildBatchNode, pointId, buildSp)

                local rateNode = cc.Node:create()
                local obtain = buildCfg.obtain
                local cityType = buildCfg.pointType

                local showObtain = obtain == "1"
                if showObtain then
                    local rateBg = CCLoadSprite:createSprite("frame_02png.png")
                    rateBg:setScaleX(1.3)
                    rateBg:setPositionY(-60)
                    
                    local rateTxt = cc.Label:createWithSystemFont("", "Helvetica", 34, cc.size(0.0,0))
                    rateTxt:setTag(666)
                    rateTxt:setPositionY(-60)

                    local rate = buildCfg.point
                    rateTxt:setString(getLang("9711001", rate))

                    rateNode:addChild(rateBg)
                    rateNode:addChild(rateTxt)
                    rateNode:setScale(0.55)
                    rateNode:setVisible(false)
                end

                local nameNode = cc.Node:create()
                local nameBg = CCLoadSprite:createSprite("frame_02png.png")
                nameBg:setScaleX(1.3)
                nameBg:setPositionY(55)

                local name = buildCfg.name
                local nameTxt = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 34, cc.size(0.0,0))
                nameTxt:setTag(666)
                nameTxt:setPositionY(55)
                nameNode:addChild(nameBg)
                nameNode:addChild(nameTxt)
                nameNode:setScale(0.55)

                -- 士兵数量
                if build.totalSoldiers 
                    and tonumber(build.totalSoldiers) > 0 then
                    local pos = cc.p(nameTxt:getContentSize().width/2-5,55)
                    nameTxt:setPositionX(-5)
                    local num = CC_ITOA_K(tonumber(build.totalSoldiers))
                    self:createExtraLable(nameNode, num , pos, 0.6)
                end
                
                local timeNode = cc.Node:create()
                local timeBg = CCLoadSprite:createSprite("building_time_bg.png")
                local timeBm = cc.Label:createWithSystemFont("", "Helvetica", 34, cc.size(0.0,0))
                timeBm:setTag(666)
                timeBm:setPositionY(-30)
                timeBg:setScale(1.4)
                timeBg:setPosition(-3, -38)
                timeNode:addChild(timeBg)
                timeNode:addChild(timeBm)
                timeNode:setScale(0.55)
                timeNode:setVisible(false)

                if showObtain then self:addThing2Map(self.m_nameBatchNode, pointId, rateNode) end
                self:addThing2Map(self.m_nameBatchNode, pointId, nameNode)
                self:addThing2Map(self.m_nameBatchNode, pointId, timeNode)

                self.buildMap[build.pointId] = {}
                self.buildMap[build.pointId].build = buildSp
                self.buildMap[build.pointId].cityType = cityType
                self.buildMap[build.pointId].nameNode = nameNode 
                if showObtain then self.buildMap[build.pointId].rateNode = rateNode end
                self.buildMap[build.pointId].timeNode = timeNode

                local mapPos = self:getMapPosByPointId(pointId)
                self.buildPointMap[build.buildId] = mapPos
            end
        end
        self:updateBuildCrystalSpr(true)
    end

    self:updateBuildDetail()
end

local tipmini_tag = 7337
function DBTWOBMinimapView:updateOneBuild(dict)
    local build = dictToLuaTable(dict)
    -- dump(build, "DBTWOBMinimapView:updateOneBuild")
    if build and build.pointId and self.buildMap[build.pointId] then
        self.buildData = self.ctl:getBuildData()
        
        local buildData = self.buildData[build.pointId]
        local buildSp = self.buildMap[build.pointId].build
        local nameNode = self.buildMap[build.pointId].nameNode 
        local lblCount = nameNode:getChildByTag(TroopCountTag)
        local campColor = self:getCampColor(buildData.allianceId)
        buildSp:setColor(campColor)

        local function setTotalSoldiers()
            if lblCount then
                if atoi(buildData.totalSoldiers) > 0 then
                    lblCount:setString(CC_ITOA_K(atoi(buildData.totalSoldiers)))
                else
                    lblCount:setString("")
                end
            else
                local nameTxt = nameNode:getChildByTag(666)
                if nameTxt then
                    local pos = cc.p(nameTxt:getContentSize().width/2-5,55)
                    nameTxt:setPositionX(-5)
                    local num = CC_ITOA_K(tonumber(buildData.totalSoldiers))
                    self:createExtraLable(nameNode, num , pos, 0.6)
                    nameTxt:setColor(campColor)
                end
            end
        end
        setTotalSoldiers()

        -- 更新小地图提示[水晶/建筑提示]
        local p =  self.buildPointMap[buildData.buildId]
        Drequire("game.dragonBattle.S11DBTerritorialWar.view.DBTerritorialWarFlyTipsNode"):create(buildData.buildId, build, self.m_buildTipBatchNode, tipmini_tag, p)
    end
end

-- 更新马车标题
function DBTWOBMinimapView:updCarriageTitle(v, isDraw, dir)
    local marchInfo = DBTerritorialWarController.getInstance().carrCtl:getMarchInfo(v.uuid)
    if not marchInfo then return end
    local carrIconNode = self.carrIcons[marchInfo.uuid]
    if not carrIconNode then return end
    local campColor =  DBTerritorialWarController.getInstance():getCampColor(tostring(v.campId))
    local isBig = marchInfo.m_data.isBig
    local nameNode = cc.Node:create()
    local nameBg = CCLoadSprite:createSprite("frame_02png.png")
    nameBg:setScaleX(1.3)

    local name = getLang( DBTerritorialWarController:getInstance():getCarriageNameAndDesc(isBig) )
    local nameTxt = cc.Label:createWithSystemFont(name, "Helvetica", 34, cc.size(0.0,0))
    nameTxt:setTag(666)
    nameTxt:setColor(campColor)
    nameNode:addChild(nameBg)
    nameNode:addChild(nameTxt)
    nameNode:setScale(0.55)
    nameNode:setPositionY(25)
    carrIconNode:addChild(nameNode)
    local rateNode = cc.Node:create()
    local showObtain = true
    if showObtain then
        local scorePer = DBTerritorialWarController:getInstance().carrCtl:getCarriageScorePer(isBig)
        local rateBg = CCLoadSprite:createSprite("frame_02png.png")
        rateBg:setScaleX(1.3)
        local rateTxt = cc.Label:createWithSystemFont("", "Helvetica", 34, cc.size(0.0,0))
        rateTxt:setTag(666)
        rateTxt:setString(getLang("9711001", scorePer))
        rateTxt:setColor(campColor) 
        rateNode:addChild(rateBg)
        rateNode:addChild(rateTxt)
        local posY = dir == 2 and -35 or -25
        rateNode:setPositionY(posY)
        rateNode:setScale(0.55)
        rateNode:setVisible(not string.isNilOrEmpty(v.allianceId))
    end
    carrIconNode:addChild(rateNode)
end

function DBTWOBMinimapView:updateBuildDetail()
    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000

    for _, build in pairs(self.buildData) do
        local buildMapData = self.buildMap[build.pointId]
        if buildMapData then
            local campColor = self:getCampColor(build.allianceId)

            local remain = 0
            local showOccupy = false
            local showRate = false
            
            if build.occupyTime and atoi(build.occupyTime) - nowMillis > 0 then
                showOccupy = true
                remain = atoi(build.occupyTime) - nowMillis
            end

            -- if build.occupyTime and nowMillis - atoi(build.occupyTime) > 0 then
            --     showRate = true
            -- end
            showRate = not string.isNilOrEmpty(build.allianceId)

            buildMapData.timeNode:setVisible(showOccupy)

            local nameTxt = buildMapData.nameNode:getChildByTag(666)
            if showRate then
                nameTxt:setColor(campColor)
                buildMapData.build:setColor(campColor)
            else
                nameTxt:setColor(self:getCampColor())
                buildMapData.build:setColor(self:getCampColor())
            end
            
            local timeTxt = buildMapData.timeNode:getChildByTag(666)
            if timeTxt then 
                timeTxt:setString(tostring(math.floor(remain / 1000)))
                timeTxt:setColor(campColor) 
            end

            if buildMapData.rateNode then
                buildMapData.rateNode:setVisible(showRate)                

                local rateTxt = buildMapData.rateNode:getChildByTag(666)
                if rateTxt then rateTxt:setColor(campColor) end
            end
        end
    end
end

function DBTWOBMinimapView:updateMember()
    local redMembers = self.ctl:getCampMembers(self.redAID)
    local blueMembers = self.ctl:getCampMembers(self.blueAID)

    self.m_playerBatchNode:removeAllChildren()

    for _, member in ipairs(redMembers) do
        local pointId = member.pointId
        local icon = CCLoadSprite:createSprite("ob_castle_red.png")
        icon:setScale(0.55)
        self:addThing2Map(self.m_playerBatchNode, pointId, icon)
    end

    for _, member in ipairs(blueMembers) do
        local pointId = member.pointId
        local icon = CCLoadSprite:createSprite("ob_castle_blue.png")
        icon:setScale(0.55)
        self:addThing2Map(self.m_playerBatchNode, pointId, icon)
    end 
end

function DBTWOBMinimapView:updateMarch()
    self.marchData = self.ctl:getRallyMarchData()
    self.marchCarrData = {}
    for _, march in ipairs(self.marchData) do
        if not string.isNilOrEmpty(march.carriageUuid) then
            table.insert(self.marchCarrData, march)
        end
    end 
    -- dump(self.marchData, "self.marchData", 10)
    self.m_marchBatchNode:removeAllChildren()
    self.m_troopBatchNode:removeAllChildren()
    self.marchLines = {}
    self.marchTroops = {}

    for _, build in pairs(self.buildData) do
        local buildMapData = self.buildMap[build.pointId]
        if buildMapData then
            buildMapData.build:stopAllActions()
            buildMapData.build:setOpacity(255)
        end
    end

    local function shineSpr(spr)
        local fadeout = cc.FadeOut:create(0.4)
        local fadein = cc.FadeIn:create(0.4)
        local seq = cc.Sequence:create(fadeout, fadein)
        local forever = cc.RepeatForever:create(seq)
        spr:stopAllActions()
        spr:runAction(forever)
    end

    local nowSec = GlobalData:call("getTimeStamp")
    local nowMillis = nowSec * 1000
    for _, march in ipairs(self.marchData) do
        local sourceId = atoi(march.sourceId)
        local targetId = atoi(march.targetId)

        local show = false
        local marchStartTime = math.floor(atoi(march.marchStartTime) / 1000)
        local arriveTime = math.floor(atoi(march.arriveTime) / 1000)
        local isBackMarch = false
        if atoi(march.joinCount) == 0 and atoi(march.soldiers) == 0 then
            isBackMarch = true
        end
        if nowSec >= marchStartTime and nowSec < arriveTime and isBackMarch == false then show = true end
        if march.marchType == "0" and self.ctl.showPersonMarch == false then --个人行军
            show = false
        end

        if show and sourceId > 0 and targetId > 0 then
            local src = self:getMapPosByPointId(sourceId, march)
            src.y = src.y + margin
            local dst = self:getMapPosByPointId(targetId, march)
            dst.y = dst.y + margin
            local marchLine = self.marchLines[march.uuid]
            if not marchLine then
                marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 20, 10)
                local campColor = self:getCampColor(march.allianceId)
                marchLine:setColor(campColor)
                -- marchLine:SetClipVisible(1)
                self.m_marchBatchNode:addChild(marchLine)
                self.marchLines[march.uuid] = marchLine
            else
                marchLine:call("updateStartAndEnd", src, dst)
            end

            local total = arriveTime - marchStartTime
            local left = arriveTime - nowSec
            local percent = 1 - left / total

            local subx = dst.x - src.x
            local suby = dst.y - src.y
            local ps = src.x + subx * percent
            local py = src.y + suby * percent

            local troopNode = self.marchTroops[march.uuid]
            if not troopNode then
                troopNode = cc.Node:create()
                local troop = CCLoadSprite:createSprite("icon_qibing.png")
                troop:setAnchorPoint(ccp(0.5, 0))
                troop:setScale(0.7)
                troopNode:addChild(troop)

                -- 出征人数和出征士兵数
                if march.marchType == "0" then --个人行军
                    if march.soldiers then
                        self:createExtraLable(troopNode, CC_ITOA_K(tonumber(march.soldiers)), cc.p(-25,-5), 0.3)
                    end
                    marchLine:setColor(cc.c3b(213,213,213))
                    marchLine:setScaleX(0.3)
                else -- 联盟集结
                    if march.joinCount and march.soldiers then
                        self:createExtraLable(troopNode, march.joinCount, cc.p(12,25), 0.3)
                        self:createExtraLable(troopNode, CC_ITOA_K(tonumber(march.soldiers)), cc.p(-25,-5), 0.3)
                    end
                end
                
                if subx > 0 then troop:setFlipX(true) end
                self.m_troopBatchNode:addChild(troopNode)
                self.marchTroops[march.uuid] = troopNode
            end
            troopNode:stopAllActions()
            troopNode:setPosition(ps, py - 5)
            local moveTo = cc.MoveTo:create(left, dst)
            troopNode:runAction(moveTo)

            if not string.isNilOrEmpty(march.carriageUuid) then
                local carrIconNode = self.carrIcons and self.carrIcons[march.carriageUuid] or nil
                if carrIconNode and carrIconNode:getChildByTag(1) then
                    local carrIconSpr = carrIconNode:getChildByTag(1)
                    shineSpr(carrIconSpr)
                end
            else
                local buildMapData = self.buildMap[march.targetId]
                if buildMapData then
                    shineSpr(buildMapData.build)
                end
            end
        end
    end
end

function DBTWOBMinimapView:addThing2Map(batchNode, pointId, icon)
    pointId = atoi(pointId)
    if pointId > 0 then
        local mapPos = self:getMapPosByPointId(pointId)
        mapPos.y = mapPos.y + margin
        icon:setTag(pointId)
        icon:setPosition(mapPos.x, mapPos.y)
        -- batchNode:setZOrder(pointId)
        batchNode:addChild(icon)
    end
end

function DBTWOBMinimapView:getMapPosByPointId(pointId, march)
    local pt = WorldController:call("getPointByIndex", pointId)--mark pt or xy
    if march and not string.isNilOrEmpty(march.carriageUuid) then
        if march.marchType == "0" and  atoi(march.targetId) == pointId then
            local marchInfo = DBTerritorialWarController.getInstance().carrCtl:getMarchInfo(march.carriageUuid)
            if marchInfo then
                pt = DBTerritorialWarController.getInstance().carrCtl:getDBTWCarriagePos(nil,march)
            end
        end
    end
    local disPoint = ccp(0, 0)
    disPoint.x = pt.x - self._current_tile_count_x / 2
    disPoint.y = pt.y - self._current_tile_count_y / 2

    local worldPt = ccp(0, 0)
    worldPt.x = self._current_map_width / 2 + (disPoint.x - disPoint.y) * 250 / 2 --_tile_width
    worldPt.y = self._current_map_height / 2 - (disPoint.x + disPoint.y) * 140 / 2 --_tile_height
    local mapPos = self:getPointByWorldPoint2(worldPt)
    return mapPos
end

function DBTWOBMinimapView:createExtraLable(parent, str, pos, scale)
    local lbl = cc.LabelBMFont:create(str, "pve_fnt_title.fnt")
    lbl:setScale(scale)
    lbl:setAnchorPoint(cc.p(0, 0.5))
    parent:addChild(lbl)
    lbl:setPosition(pos)
    lbl:setTag(TroopCountTag)
end


function DBTWOBMinimapView:getCampColor(allianceId)
    if self.redAID == allianceId then
        return cc.c3b(255, 87, 94)
    elseif self.blueAID == allianceId then
        return cc.c3b(0, 230, 255)
    else
        return cc.c3b(255, 255, 255)
    end
end

function DBTWOBMinimapView:updateBuildCrystalSpr(isInit)
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
    self.buildData = self.ctl:getBuildData()
    for _,  build in pairs(self.buildData) do
        local bTag = tonumber(build.buildId)
        local p = self.buildPointMap[build.buildId]
        local have = self.m_dbCrystalCtrl:checkBuildIsCrystalCenter(build.buildId)
        local buildCfg = self:getBuildingCfg(build.buildId)
        if buildCfg and atoi(buildCfg.pointType) == WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE then
            self:addShandongAni(build.buildId, p, self.m_crystalBatchNode, have)
        end
    end
end

-- 添加动画
function DBTWOBMinimapView:addShandongAni(buildingId, p, node, have)
    node:removeChildByTag(tonumber(buildingId))
    if not p then return end
    if not have then return end
    local config = DBTerritorialWarController.getInstance():getBuildingConfig(buildingId)
    if not config then return end

    local atlasfile    = "sk_shandonglight.atlas"
    local jsonfile     = "shandonglight.json"
    buildingAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    local aniStr = "animation"
    if buildingAnim then
        local len = string.len(config.skinName)
        local aniIndex = string.sub(config.skinName, len, len)
        aniStr = aniStr..aniIndex
        buildingAnim:setScale(0.5)
        buildingAnim:setTag(tonumber(buildingId))
        buildingAnim:setAnimation( 0, aniStr, true )
        buildingAnim:setPosition(ccp(p.x, p.y-25))
        node:addChild(buildingAnim)
    end
end

return DBTWOBMinimapView