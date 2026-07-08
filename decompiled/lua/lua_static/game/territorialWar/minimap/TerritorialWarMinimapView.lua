--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          缩略地图                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarMinimapView = class("TerritorialWarMinimapView", PopupBaseView)
local MINIMAP_SCALE = 1

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:create()
    local view = TerritorialWarMinimapView.new()
    if view:initView() then return view end
end

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:ctor()
    self.m_mapW                = 0
    self.m_mapH                = 0
    self.buildMap              = {}
    self.blessData             = {}
    self.m_openBuildRecordFlag = false

    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")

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
function TerritorialWarMinimapView:initView()
    if self:init(true, 5) == false then 
        return false 
    end

    registerScriptObserver(self, self.updateTerritorialWarMiniMapData, "updateTerritorialWarMiniMapData")
    TerritorialWarController.getInstance():getMiniMapInfo()

    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
    CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face3")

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
	self:addChild(bgLayer)

    self.m_container         = cc.Node:create()

    self.m_mapBatchNode      = cc.Node:create()
    self.m_buildBatchNode    = cc.Node:create()
    self.m_nameBatchNode     = cc.Node:create()
    self.m_carrLineBatchNode = cc.Node:create()

    self.m_container:addChild(self.m_mapBatchNode         )
    self.m_container:addChild(self.m_buildBatchNode,    1 )
    self.m_container:addChild(self.m_nameBatchNode,     2 )
    self.m_container:addChild(self.m_carrLineBatchNode, 3 )

    self.m_viewPort = HFViewport:call("create")
	self.m_viewPort:call("setViewPortTarget", self.m_container)

    self.m_mapW = 1920
    self.m_mapH = self.winSize.height

    self.viewCenterPoint = ccp(self.m_mapW / 2, self.m_mapH / 2)
    self.m_viewPort:call("setAllowZoom", false)
    self.m_viewPort:call("setZoomLimitationMin", 1.0)
    self.m_viewPort:call("setZoomLimitationMax", 1.0)
    self.m_viewPort:call("setWorldBound", cc.rect(0, 0, self.m_mapW, self.m_mapH))
    -- self.m_viewPort:setPositionY(-1)

    --居中
    local centerX = self.winSize.width  / 2 - self.viewCenterPoint.x * self.m_container:getScale()
    local centerY = self.winSize.height / 2 - self.viewCenterPoint.y * self.m_container:getScale()
    self.m_container:setPosition(centerX, centerY)

    self:addChild(self.m_container)
    self:setAnchorPoint(ccp(0, 0))
    self:addChild(self.m_viewPort)

    self:addStatusBtn()
    self:addBackBtn()
    self:initMap()

    self:setTag(HFVIEWPORT_VIEW_TAG)
    return true
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onEnter()
    registerScriptObserver(self, self.drawCarrLine, "TerritorialWarInfoWithRouteChange")
    registerScriptObserver(self, self.TerritorialWarMiniMapGuideMovemap, "TerritorialWarMiniMapGuideAni")
    registerScriptObserver(self, self.TerritorialWarMiniMapGuideMovemap, "TerritorialWarMiniMapGuideMovemap")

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
end

 --[[********************************************************************************************
 * TerritorialWarMiniMapGuideAni -- 在对应建筑上播放引导动画                                       *
 *                                  para2                                                      *
 *                                  BigEvent;animation;4;11111,22222,33333,44444               *
 *                                  播放的动画文件名，动画名，动画时长，最后是用                       *
 *                                  逗号区分的，建筑id，配上的，会在建筑id的位置播放动画。可播放多个     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:TerritorialWarMiniMapGuideAni(dict)
    local guideId = dict:valueForKey("guideId"):getCString()
    if guideId == nil then 
        return
    end

    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","guide",guideId,"para2")
    para2 = string.split(para2,";")
    local buildIds = string.split(para2[4],",")
    for _, v in pairs(buildIds) do
        if self.buildPointMap[v] ~= nil then 
            local skinName = para2[1]
            local ani =  Utils.createSpine(skinName,para2[2])
            if ani then 
                ani:setPosition(self.buildPointMap[v])
                self.m_buildBatchNode:addChild(ani)
                local function playEnd()
                    if ani then
                        ani:removeFromParent()
                    end
                end
                local delaytime = not string.isNilOrEmpty(para2[3]) and tonumber(para2[3]) or 4
                runTimeDelayFunc(self.m_buildBatchNode, playEnd, delaytime)
            end
        end
    end
end

 --[[********************************************************************************************
 * TerritorialWarMiniMapGuideMovemap -- 引导移动小地图                                            *
 *                                      para2="0,0;1,0;4;"                                      *
 *                                      起始位置，目标位置，移动时间。起始位置和目标位置，均为百分比。    *
 *                                      para2="_;1,0;4;" 表示不重置当前起始位置                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:TerritorialWarMiniMapGuideMovemap(dict)
    local guideId = dict:valueForKey("guideId"):getCString()
    if guideId == nil then 
        return
    end

    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","guide",guideId,"para2")
    para2 = string.split(para2,";")
    if para2[1] ~= "_" then 
        local xy = string.split(para2[1],",")
        local startX = self.winSize.width  * tonumber(xy[1]) - self.viewCenterPoint.x * self.m_container:getScale()
        self.m_container:setPositionX( startX )
    end
    local targetXY = string.split(para2[2],",")
    local targetX  = self.winSize.width  * tonumber(targetXY[1]) - self.viewCenterPoint.x * self.m_container:getScale()
    local targetY  = self.m_container:getPositionY()
    local moveto = cc.MoveTo:create( tonumber(para2[3]), ccp(targetX, targetY))
	self.m_container:runAction(moveto)
end

 --[[********************************************************************************************
 * updateTerritorialWarMiniMapData -- 小地图数据变更，根据数据 刷新小地图界面                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:updateTerritorialWarMiniMapData()
    local data = TerritorialWarController.getInstance().miniMapInfo

    self.buildPointMap = {} --存储建筑的在小地图的坐标，给马车线使用

    -- campId 阵营1 红 2 蓝
    -- ui 左侧（1）蓝色，右侧（2）红
    -- ui命名和数据命名相反
    if data.teamInfo[1].campId == "1" then 
        team1data = data.teamInfo[1]
        team2data = data.teamInfo[2]
    else
        team1data = data.teamInfo[2]
        team2data = data.teamInfo[1]
    end

    self.m_scoreTeam2:setString(team1data.teamScore)
    self.m_superArmyTimes2:setString(team1data.superArmyTimes)
    self.m_userNum2:setString(team1data.userNum)
    self.m_team2Name:setString(team1data.abbr..'#'..team1data.serverId)

    self.m_scoreTeam1:setString(team2data.teamScore)
    self.m_superArmyTimes1:setString(team2data.superArmyTimes)
    self.m_userNum1:setString(team2data.userNum)
    self.m_team1Name:setString(team2data.abbr..'#'..team2data.serverId)

    --处理小地图上的建筑
    local s = self.m_mapBatchNode:getContentSize()
    -- dump(data.ownerTeamInfo)
    local campId_1_BuildNum = 0
    local campId_2_BuildNum = 0
    for _, b in pairs(data.buildingInfo) do
        local spr = CCLoadSprite:createSprite(self:getBuildingPic(b.type, b.buildingId))
        spr:setScale(0.6)

        local disPoint = ccp(0, 0)
        disPoint.x     = tonumber(b.x) - self._current_tile_count_x / 2
        disPoint.y     = tonumber(b.y) - self._current_tile_count_y / 2

        local worldPt = ccp(0, 0)
        worldPt.x     = self._current_map_width / 2 + (disPoint.x - disPoint.y) * 256 / 2 
        worldPt.y     = self._current_map_height / 2 - (disPoint.x + disPoint.y) * 140 / 2

        local p = self:getPointByWorldPoint2(worldPt)
        spr:setAnchorPoint(cc.p(0.5, 0.5 ))
        spr:setScale( 0.5 )
        spr:setPosition( p )
        self.buildPointMap[b.buildingId] = p
        spr.mapPoint = ccp( tonumber(b.x), tonumber(b.y) )
        if b.occupyCampId == "1" then --红方
            spr:setColor(cc.c3b(255, 87, 94))
            campId_1_BuildNum = campId_1_BuildNum + 1
        elseif b.occupyCampId == "2" then --蓝方
            spr:setColor(cc.c3b(0, 230, 255))
            campId_2_BuildNum = campId_2_BuildNum + 1
        end
        self.m_buildBatchNode:addChild(spr)

        --处理建筑上的文本
        local labelSpr = self:getBuildingTitle( b.type, b.buildingId, team1data, team2data )
        labelSpr:setPositionX(p.x)
        labelSpr:setPositionY(p.y + 60)
        self.m_nameBatchNode:addChild( labelSpr )
    end

    self.m_building2:setString(campId_1_BuildNum)
    self.m_building1:setString(campId_2_BuildNum)

    dump(data.ownerTeamInfo)
    for _,v in pairs(data.ownerTeamInfo) do 
        local spr = self:getPlayerSpr(v.uid, v.isLeader)

        local disPoint = ccp(0, 0)
        disPoint.x     = tonumber(v.x) - self._current_tile_count_x / 2
        disPoint.y     = tonumber(v.y) - self._current_tile_count_y / 2

        local worldPt  = ccp(0, 0)
        worldPt.x      = self._current_map_width / 2 + (disPoint.x - disPoint.y) * 256 / 2 
        worldPt.y      = self._current_map_height / 2 - (disPoint.x + disPoint.y) * 140 / 2

        local p = self:getPointByWorldPoint2(worldPt)
        spr:setPosition( p )
        spr.mapPoint = ccp( tonumber(v.x), tonumber(v.y) )
        self.m_buildBatchNode:addChild(spr)
    end
    
    --处理倒计时
    self.leftTime = tonumber(data.endTime)/1000 - getTimeStamp()
    self.m_time:setString(CC_SECTOA(self.leftTime))
    if self.leftTime > 0 then 
        self.m_entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    end

    self:drawCarrLine()
    registerScriptObserver(self, self.drawCarrLine, "MSG_TERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

 --[[********************************************************************************************
 * drawCarrLine -- 绘制 马车行军线 和 实时马车位置数据                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:drawCarrLine()
    local tagNum       = 0
    self.carrIcons     = {}
    local carrInfo     = TerritorialWarController.getInstance().carrCtl:getAllStationLists()
    self.carrInfoCache = carrInfo
    self.m_carrLineBatchNode:removeAllChildren()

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
        local iconName = "mache_icon_1.png"
        if v.isBig then 
            iconName = "mache_icon_2.png"
        end

        local srcP = self.buildPointMap[ v.curStationBuildId ]
        local dstP = self.buildPointMap[ v.nextBuildingId    ]
        local dir  = TerritorialWarController.getInstance().carrCtl:getAngle(srcP.x, srcP.y, dstP.x, dstP.y)
        local scaX = 1
        local rota = 0

        if dir == 7 or dir == 1 then 
            scaX = -1
        end

        if dir == 2 then 
            rota = 90
        end

        local carrIconSpr = CCLoadSprite:call("createSprite", iconName)
        carrIconSpr:setScaleX(   scaX )
        carrIconSpr:setRotation( rota )
        self.carrIcons[v.uuid] = carrIconSpr
        self.m_carrLineBatchNode:addChild( carrIconSpr )
    end

    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end
    local function update(dt) self:updateCarrIconAnim(dt) end 
    self.entryC = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

 --[[********************************************************************************************
 * updateCarrIconAnim -- 更新马车 标识 位置 移动                                                   *
 *                       这个函数单独走一个定时器刷新, 查 entryC 即可                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:updateCarrIconAnim()
    if self.carrInfoCache == nil then 
        return 
    end

    for _, v in pairs(self.carrInfoCache) do
        if self.carrIcons[v.uuid] == nil then
            return 
        end
        local now  = getTimeStamp()
        local curT = now - v.startTime
        local totT = v.arrivalTime - v.startTime
        local sclT = curT / totT

        if sclT > 1 then 
            sclT = 1
        end

        local srcP = self.buildPointMap[ v.curStationBuildId ]
        local dstP = self.buildPointMap[ v.nextBuildingId    ]
        local nowX = (dstP.x - srcP.x) * sclT + srcP.x
        local nowY = (dstP.y - srcP.y) * sclT + srcP.y
        self.carrIcons[v.uuid]:setPosition( ccp(nowX, nowY) )
    end
end

 --[[********************************************************************************************
 * updateLeftTime -- 更新倒计时                                                                  *
 *                   小地图正上方的战场倒计时                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:updateLeftTime()
    self.m_time:setString(CC_SECTOA(self.leftTime))
    self.leftTime = self.leftTime - 1
    if self.leftTime < 0 then 
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

 --[[********************************************************************************************
 * getBuildingTitle -- 获取 建筑 标题                                                             *
 *                     如果有占领值，显示 x-x，如果没有占领值，显示建筑名称                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:getBuildingTitle(type, buildingId, teamInfo1, teamInfo2)
    local num1 = 0
    for _, t in pairs(teamInfo1.teamScoreInfo) do
        if t.buildingId == buildingId then 
            for _, so in pairs(t.scoreArr) do
                num1 = num1 + tonumber(so.score)
            end
        end
    end
    
    local num2 = 0
    for _, t in pairs(teamInfo2.teamScoreInfo) do
        if t.buildingId == buildingId then 
            for _, so in pairs(t.scoreArr) do
                num2 = num2 + tonumber(so.score)
            end
        end
    end

    local str = ""
    if num1 == 0 and num2 == 0 then 
        str = string.join("",   "<s 16><c E6B34Fff>", getLang( self:getBuildingName(type, buildingId) ))
    else
        str = string.join("", "<s 16><c 00E6FFff>",num2 , "<c ffffffff> vs <c ff0000ff>", num1)
    end

    local spr = cc.Node:create()
    local bg  = CCLoadSprite:createSprite("buildingtitle_bg.png")
    bg:setAnchorPoint(cc.p(0.5, 0.5))
    bg:setScaleX(0.5)
    spr:addChild(bg)

    spr:setAnchorPoint(cc.p(0.5, 0.5))
    local text = IFHyperlinkText:call("create", str, cc.size(100,0), true, false)
	text:setAnchorPoint(cc.p(0.5, 0.5))
	spr:addChild(text)

    if num1 ~= 0 or num2 ~= 0 then 
        local icon = CCLoadSprite:createSprite("eicon_01.png")
        icon:setAnchorPoint(cc.p(0.5, 0.5))
        icon:setPosition(cc.p(-50, 0))
        icon:setScale(0.4)
        spr:addChild(icon)
    end

    return spr
end

 --[[********************************************************************************************
 * initMap -- 初始化地图                                                                         *
 *            地图的缩略图是由4张图拼接而成                                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:initMap()
    local arrAnchor = {ccp(1, 0), ccp(0, 0), ccp(1, 1), ccp(0, 1)}
    for i = 1, 4 do
        local picStr = string.format( "twminimap_%d.png", i)
        local spr    = CCLoadSprite:createSprite(picStr)
        spr:setAnchorPoint(arrAnchor[i])
        spr:setPosition(self.viewCenterPoint)
        self.m_mapBatchNode:addChild(spr)
    end
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onExit()
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
	unregisterScriptObserver(self, "TerritorialWarInfoWithRouteChange")
    unregisterScriptObserver(self, "updateTerritorialWarMiniMapData")
    unregisterScriptObserver(self, "TerritorialWarMiniMapGuideAni")
    unregisterScriptObserver(self, "TerritorialWarMiniMapGuideMovemap")
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    if self.entryC ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entryC)
        self.entryC = nil
    end
	CCSafeNotificationCenter:postNotification("MSG_BATTLE_LOG_VIEW_RESUME")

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
 * addStatusBtn -- 添加顶部信息状态栏                                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:addStatusBtn()
    self.bottomSpr = CCLoadSprite:createSprite("bg_02.png")
    self.bottomSpr:setAnchorPoint(ccp(0,0))
    self.bottomSpr:setPosition(ccp(0,0))
    self:addChild(self.bottomSpr)

    local  proxy  = cc.CCBProxy:create()
    local ccbiURL = "ccbi/TerritorialWarMinimapBar.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        print("TerritorialWarMinimapBar loadccb error")
        return false
    end
    self:addChild(nodeccb)
    nodeccb.owner = self
    self.m_tipsNode:setVisible(false)

    local s = self:getContentSize()
    nodeccb:setPositionY(s.height - 112)

    self.m_time:setString("00:00:00")
    self.m_scoreTeam1:setString("0")
    self.m_superArmyTimes1:setString("0")
    self.m_building1:setString("0")
    self.m_userNum1:setString("0")

    self.m_scoreTeam2:setString("0")
    self.m_superArmyTimes2:setString("0")
    self.m_building2:setString("0")
    self.m_userNum2:setString("0")
end

 --[[********************************************************************************************
 * addBackBtn -- 添加返回按钮                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:addBackBtn()
    self.m_returnBtn = CCLoadSprite:createSprite("icon_01.png")
    self:addChild(self.m_returnBtn)

    local btnSize = self.m_returnBtn:getContentSize()
    self.m_returnBtn:setPosition(btnSize.width / 2, 50)
end

 --[[********************************************************************************************
 * onTouchBegan --                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

 --[[********************************************************************************************
 * onTouchMoved -- 不做任何操作                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onTouchMoved(x, y)

end

 --[[********************************************************************************************
 * onTouchEnded -- 点击结束                                                                      *
 *                 这里要做多个判断                                                               *
 *                 如果点到 返回按钮，则调用 doClickBackBtn，关闭界面                                *
 *                 如果点击到地图,则做坐标转换，跳转到大地图                                          *
 *                 如果点击到地图上的建筑，则直接搜索大地图中的建筑位置，并跳转                          *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInsideVis(self.m_returnBtn, x, y) then
        self:doClickBackBtn() 
        return
    end

    local nodeSpace = self.m_container:convertToNodeSpace(ccp(x, y))
    local pt        = self:getWorldPointByPoint(nodeSpace)

    --小地图和大地图不是等比例缩放，大地图周边有空白海域，东北、西南、西北方向50行，东南49行
    --256*50 = 12800 128*50 = 6400
    -- pt = ccp( 50 + pt.x, 50 + pt.y)

    local bChildren = self.m_buildBatchNode:getChildren()
    for i = 1, #bChildren do
        if isTouchInsideVis(bChildren[i], x, y) then
            pt = bChildren[i].mapPoint
            break
        end
    end

    if WorldController:call("isInMap", pt.x, pt.y) then
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
            instance:call("gotoTilePoint", pt, self.currentServerId)

            local function callback() self:moveBack() end
            local func = cc.CallFunc:create(callback)
            local dst  = ccp( -nodeSpace.x + self.winSize.width  / 2
                            , -nodeSpace.y + self.winSize.height / 2
                        )
            self.m_viewPort:call("scrollTo", dst, func, true)
        end
    end
end

 --[[********************************************************************************************
 * getWorldPointByPoint -- 根据 小地图上的点位置，转换为大地图点位置                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:getWorldPointByPoint(pt)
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
function TerritorialWarMinimapView:getPointByWorldPoint2(pt)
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
function TerritorialWarMinimapView:getRealPosByPoint(pt)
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
function TerritorialWarMinimapView:getTileMapPointByViewPoint(viewPoint)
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
function TerritorialWarMinimapView:moveBack()
    local function close() self:call("closeSelf") end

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

 --[[********************************************************************************************
 * doClickBackBtn -- 左下角 关闭小地图 按钮                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:doClickBackBtn()
    PopupViewController:call("removeLastPopupView")
end

 --[[********************************************************************************************
 * getPlayerSpr -- 获取玩家标记 图片                                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:getPlayerSpr(uid, isLeader)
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
* getBuildingPic -- 获取建筑的图标皮肤名                                                          *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarMinimapView:getBuildingPic(type, buildId)
   local config = TerritorialWarController.getInstance():getBuildingConfig( buildId )
   if config == nil then
       return nil
   end
   return config.miniSkinName..".png"
end

 --[[********************************************************************************************
 * getBuildingName -- 获取建筑 名称                                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:getBuildingName(type, buildId)
    local config = TerritorialWarController.getInstance():getBuildingConfig( buildId )
	if config == nil then
		return ""
	end
    return config.name
end

 --[[********************************************************************************************
 * showTipsHelp -- 顶部 显示帮助信息弹窗                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:showTipsHelp(p, lang)
    self.m_tipsNode:stopAllActions()
    self.m_tipsNode:setVisible(true)
    self.m_tipsDesContentTxt:setString(getLang(lang)) 
    self.m_tipsNode:setPosition(p)
    self.m_tipsNode:runAction(utils.getDelayAction(3, function()
        self.m_tipsNode:setVisible(false)
    end))
end

 --[[********************************************************************************************
 * onTipsHelpClick X                                                                           *
 *                上方状态栏中，各个数值点击后的弹窗内容                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMinimapView:onTipsHelpClick1()
    self:showTipsHelp(ccp(40, 93), "52525417") --52525417=超级集结次数
end

function TerritorialWarMinimapView:onTipsHelpClick2()
    self:showTipsHelp(ccp(90, 93), "52525418") --52525418=占领建筑数
end

function TerritorialWarMinimapView:onTipsHelpClick3()
    self:showTipsHelp(ccp(140, 93),"52525419") --52525419=进场人数
end

function TerritorialWarMinimapView:onTipsHelpClick11()
    self:showTipsHelp(ccp(500-200, 93), "52525417") --52525417=超级集结次数
end

function TerritorialWarMinimapView:onTipsHelpClick21()
    self:showTipsHelp(ccp(550-200, 93), "52525418") --52525418=占领建筑数
end

function TerritorialWarMinimapView:onTipsHelpClick31()
    self:showTipsHelp(ccp(600-200, 93),"52525419") --52525419=进场人数
end
return TerritorialWarMinimapView