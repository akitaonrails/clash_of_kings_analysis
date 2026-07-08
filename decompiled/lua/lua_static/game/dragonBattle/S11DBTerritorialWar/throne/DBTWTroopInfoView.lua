-- 马车-菜单
local DBTWTroopInfoView = class("DBTWTroopInfoView", PopupBaseView)

DBTWTroopInfoViewController = DBTWTroopInfoViewController or {}
ccb["DBTWTroopInfoViewController"] = DBTWTroopInfoViewController

local TOTAL_BUTTON_NUM = 5
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30

function DBTWTroopInfoView:create( uuid )
    local view = DBTWTroopInfoView.new(uuid)
    Drequire("game.dragonBattle.S11DBTerritorialWar.throne.DBTWTroopInfoView_ui"):create(view, 1)
    if view:initView(uuid) == false then
        view = nil
    end
    return view
end

function DBTWTroopInfoView:ctor(uuid)
    self.uuid = uuid
    self.btnCnt = 0
    -- self.saveMarchId = ""
    self.carrCtl = DBTerritorialWarController.getInstance().carrCtl
end

function DBTWTroopInfoView:initView( uuid )
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
    
    local carrInfo     = DBTerritorialWarController.getInstance().carrCtl:getAllStationLists()
    local carriageInfo = carrInfo[uuid]
    self.carriageInfo  = carriageInfo
    if not carriageInfo then return false end
    self.cityIndex = atoi(carriageInfo.index)
    self.cityType = WorldCityType.DB_TERRITORIAL_WAR_CARRIAGE_POINT
    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)
    self.aniManager = ccb["DBTWTroopInfoViewController"]["mAnimationManager"]

    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if not marchInfo then return false end
    local name = getLang(DBTerritorialWarController:getInstance():getCarriageNameAndDesc(carriageInfo.isBig))
    if marchInfo.m_dir then
        name = name .. "#" .. marchInfo.m_dir
    end
    if not string.isNilOrEmpty(marchInfo.ownerInfo.abbr) then
        name = "(" .. marchInfo.ownerInfo.abbr .. ")" .. name
    end
    self.ui.m_nameAndAlliance:setString(name)
    self.ui.m_addNode:setVisible(false)
    self:updateDragonBattleCommandMarkNode()

    if marchInfo:isDarts() then
        self.ui.m_tilePoint:setString(getLang("41576052"))
        self.ui.m_addNode:setVisible(true)
    elseif marchInfo:isBack() then
        self.ui.m_tilePoint:setString(getLang("108572"))
    else
        self.ui.m_tilePoint:setString(getLang("108562"))
    end

    self:refreshView()
    return true
end

function DBTWTroopInfoView:updateDragonBattleCommandMarkNode(count)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    local commandPermissions = AllianceManager:call("getInstance"):call("getCommandPermissions")
    if CCCommonUtilsForLua:isFunOpenByKey("dc_S10_command") and (rank == 5 or (rank == 4 and commandPermissions ~= 1)) then
        self.ui.m_commandMarkNode:setVisible(true)
    else
        self.ui.m_commandMarkNode:setVisible(false)
    end
end

function DBTWTroopInfoView:setButtonCount(count)
    self.btnCnt = count

    local index = 1
    while index <= TOTAL_BUTTON_NUM do
        local btnNode = self.ui["m_btnNode" .. index]
        if btnNode then
            btnNode:removeChildByTag(ICON_TAG)
            btnNode:removeChildByTag(BUTTON_TAG)
            btnNode:removeChildByTag(ICON_DEL_TAG)
            index = index + 1
        end
    end

    for index = 1, TOTAL_BUTTON_NUM do
        local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
        btn:setTag(BUTTON_TAG)
        btn:setTouchPriority(3) 

        local node = self.ui["m_node" .. index]
        node:setVisible(false)

        local btnNode = self.ui["m_btnNode" .. index]
        if btnNode then
            btnNode:addChild(btn)
        end
    end
end

function DBTWTroopInfoView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function DBTWTroopInfoView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function DBTWTroopInfoView:setButtonIcon(index, iconName)
    local node = self.ui["m_node" .. index]
    local btnNode = self.ui["m_btnNode" .. index]
    local btn = btnNode:getChildByTag(BUTTON_TAG)
    node:setVisible(true)
    CCCommonUtilsForLua:call("setButtonSprite", btn, "bnt_02.png")

    local sprite = CCLoadSprite:call("createScale9Sprite", "bnt_02.png")
    btn:setPreferredSize(cc.size(100, 100))
    sprite:setColor(cc.c3b(166, 166, 166))
    btn:setBackgroundSpriteForState(sprite, CCControlStateDisabled)

    local icon = CCLoadSprite:createSprite(iconName)
    icon:setTag(ICON_TAG)
    btnNode:addChild(icon)
end

function DBTWTroopInfoView:refreshView()
    local function setCallBack(name, index, func, icon)
        local function callback() func(self) end
        self:setButtonName(index, name)
        self:setButtonCallback(index, callback)
        self:setButtonIcon(index, icon)
    end

    if GlobalData:call("shared"):getProperty("obing") then 
        self:setButtonCount(3)
        setCallBack(getLang("102271"), 2, self.clickInfo, "tile_pop_icon11.png") --详情
        setCallBack(getLang("108724"), 1, self.onClickTroopOb, "tile_pop_icon5.png") --108724=部队详情
        setCallBack(getLang("140375"), 3, self.onClickObMail, "mail_obreport.png") --140375=战报
        return
    end

    local campId = self.carriageInfo.campId
    if campId == nil then 
        self:setButtonCount(3)
        setCallBack(getLang("108726"), 1, self.Rally, "tile_pop_icon7.png") --宣战
        setCallBack(getLang("108723"), 3, self.March, "tile_pop_icon4.png") --攻击
    elseif tonumber(campId) == DBTerritorialWarController.getInstance():getSelfCampId() then 
        self:setButtonCount(4)
        setCallBack(getLang("108724"), 1, self.onClickTroop, "tile_pop_icon5.png") --108724=部队详情
        setCallBack(getLang("108582"), 4, self.Rally, "tile_pop_icon7.png") --683861=集结
        setCallBack(getLang("102530"), 3, self.clickSurpport, "tile_pop_icon5.png") --102530=援助
    else
        self:setButtonCount(4)
        setCallBack(getLang("108726"), 4, self.Rally, "tile_pop_icon7.png") ----宣战--宣战
        -- setCallBack(getLang("108539"), 1, self.clickScout, "tile_pop_icon5.png") --108539=侦查
        setCallBack(getLang("108723"), 3, self.March, "tile_pop_icon4.png") --攻击
        setCallBack(getLang("108724"), 1, self.onClickTroop, "tile_pop_icon5.png") --108724=部队详情
    end

    setCallBack(getLang("102271"), 2, self.clickInfo, "tile_pop_icon11.png") --详情
end

function DBTWTroopInfoView:update(dt)
    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    local now = WorldController:call("getTime")
    local remainTime = marchInfo.endTime - now
    if remainTime <= 0 then 
        self:closeThis()
        return
    end
    if marchInfo.ownerType <= PlayerType.PlayerSelf  then
        local pointStr = getLang("108740", tostring(math.floor(marchInfo.endPoint.x)), tostring(math.floor(marchInfo.endPoint.y)))
        self.ui.m_pointLabel:setString(pointStr)
    else
        self.ui.m_pointLabel:setString(format_time_q(remainTime / 1000))
    end
end

function DBTWTroopInfoView:onEnter()
    self:update()
    self:playShowAni()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local tileServerId = self:getTileServerId()
    local cmd = WorldDetailCommand:create(self.cityIndex, tileServerId)
    cmd:send()

	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function DBTWTroopInfoView:getTileServerId()
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfServerId = playerInfo:getProperty("selfServerId")
    local tileServerId = self.m_cityInfo and self.m_cityInfo:getProperty("tileServerId") or 0
    if tileServerId == 0 then
        tileServerId = selfServerId
    end
    return tileServerId
end

function DBTWTroopInfoView:onExit()
    self.carrCtl.followMarchId = ""
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function DBTWTroopInfoView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    self.viewData                  = {}
    self.viewData.allianceId       = data.allianceId --占领者联盟id 没有占领不发
    self.viewData.campId           = tonumber(data.campId) --占领者阵营id 没有占领不发0 红 1 蓝
    self.viewData.occupyRewardNum  = tonumber(data.occupyRewardNum) --定时可获取的晶矿数
    self.viewData.occupyRewardTime = tonumber(data.occupyRewardTime) -- 定时获取晶矿的 时间间隔 毫秒
    -- self.viewData.calcScoreTime    = tonumber(data.calcScoreTime) --下次发晶矿的时间 毫秒 无人占领 设置0
    self.viewData.buildingId       = data.buildingId
    self.viewData.owner            = data.owner
    self.viewData.armyNum          = data.armyNum
    self.viewData.armyMaxNum       = data.armyMaxNum
    local carriageInfo  = data.carriageInfo
    self.viewData.crystalValue       = carriageInfo and atoi(carriageInfo.crystalValue) or 0 --马车剩余晶矿
    self.viewData.occupyAddCrystalValue       = carriageInfo and carriageInfo.occupyAddCrystalValue or {}
    self.viewData.realIndex         = carriageInfo and carriageInfo.realIndex or 0
    if carriageInfo and carriageInfo.realIndex then
        local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
        if marchInfo then
            marchInfo:setRealIndex(carriageInfo.realIndex)
        end
    end
    
    self:refreshView()
end

function DBTWTroopInfoView:playShowAni()
    local aniName = "FadeIn"
    if self.btnCnt == 3 or self.btnCnt == 5 then
        aniName = "FadeIn5"
    elseif self.btnCnt == 4 then
        aniName = "FadeIn4"
    elseif self.btnCnt == 2 then
        aniName = "FadeIn2"
    end

    self.aniManager:runAnimationsForSequenceNamed(aniName)
end

 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:clickInfo()
    if table.isNilOrEmpty(self.viewData) then
        return
    end
    DBTerritorialWarController.getInstance():openCarriageInfoPanel(self.viewData, self.carriageInfo)
    self:closeThis()
end

 --[[********************************************************************************************
 * Rally -- 集结，宣战                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:Rally()
	local playerInfo = GlobalData:call("getPlayerInfo")
	if playerInfo == nil then
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))
        self:closeThis()
        return
    end

    if not self.carrCtl:checkCarrCanSupport(self.uuid) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("360139"))
        self:closeThis()
        return
    end

    local params = {
        pointId = self.cityIndex,
        cityType = self.cityType,
        targetUuid = self.carriageInfo.uuid,
        specialMass = 0,
        carriageInfo = self.carriageInfo,
    }
    local function doRally()
        local view = Drequire("game.alliance.AllianceMassTeamViewLua"):create(params)
        PopupViewController:addPopupView(view)
        self:closeThis()
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doRally))
    else
        doRally()
    end
end

 --[[********************************************************************************************
 * March -- 攻击                                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:March()
    local uuid = self.carriageInfo.uuid
    local param = {
        uuid = uuid,
        type = -179,
        msgKey = "DBTW_CARRIAGE_ATTACK",
        targetIndex = atoi(self.carriageInfo.realIndex),
    }
    local function doMarch()
        local current = WorldController:call("getCurrentMarchCount")
        local max = WorldController:call("getMaxMarchCount")
        if current >= max then
            WorldController:call("showMarchAlert", max)
            return
        end
        DBTerritorialWarController.getInstance().carrCtl:openBattleView(param)
    end
    
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doMarch))
    else
        doMarch()
    end
    self:closeThis()
end

 --[[********************************************************************************************
 * clickSurpport -- 援助                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:clickSurpport()
    if not self.carrCtl:checkCarrCanSupport(self.uuid) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("360139"))
        self:closeThis()
        return
    end
    local function doSupport()
        local current = WorldController:call("getCurrentMarchCount")
        local max = WorldController:call("getMaxMarchCount")
        if current >= max then
            WorldController:call("showMarchAlert", max)
            return
        end

        local param = {
            pointId = self.cityIndex,
            cityType = self.cityType,
            haveOwner = 0,
            carriageInfo = self.carriageInfo,
        }
        local view = Drequire("game.CommonPopup.YuanJunTipViewLua"):create(param)
        PopupViewController:addPopupView(view)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doSupport))
    else
        doSupport()
    end
    self:closeThis()
end

 --[[********************************************************************************************
 * clickScout -- 侦查                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:clickScout()
	local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")
    if current >= max then
        WorldController:call("showMarchAlert", max)
    end

   local function doScout(  )
        local params = {
            cityIndex = self.cityIndex,
            cityType = self.cityType,
            targetUuid = self.carriageInfo.uuid,
        }
        local dict = luaTableToDict(params)
        local view = Drequire("game.dragonBattle.S11DBTerritorialWar.ui.DBTWScoutInfoLua"):create(params)
	    PopupViewController:addPopupView(view)
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
    else
        doScout()
    end
    self:closeThis()
end

 --[[********************************************************************************************
 * onClickTroop -- 部队详情                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTWTroopInfoView:onClickTroop( ... )
    SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)

    self:closeThis()
end

function DBTWTroopInfoView:getObParams()
    local params = {}
    params.isFromBuilding = false
    params.tileServerId = self:getTileServerId()
    params.index = self.cityIndex
    params.cityType = self.cityType
    params.targetUuid = self.carriageInfo.uuid
    return params
end

--[[********************************************************************************************
* onClickTroopOb -- ob部队详情                                                                         *
*                                                                                             *
*=============================================================================================]]
function DBTWTroopInfoView:onClickTroopOb( ... )
    local params = self:getObParams()
	local view = Drequire("game.dragonBattle.DragonBattleOBTroopArmyView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeThis()
end

--[[********************************************************************************************
* onClickObMail -- 战报                                                                        *
*                                                                                              *
*=============================================================================================]]
function DBTWTroopInfoView:onClickObMail( ... )
    local params = self:getObParams()
	local view = Drequire("game.dragonBattle.DragonOBReportView"):create(params)
	PopupViewController:addPopupInView(view)

    self:closeThis()
end

-- 分享
function DBTWTroopInfoView:onAddClick()
    if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        local point = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
        local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
        if marchInfo then
            local pos = marchInfo:getLocation()
            point = pos and WorldController:call("getTilePointByViewPoint", pos) or point
        end
        local str_info = "";
        local selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
        local currentSerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("currentServerId")
        local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
        local state = (CCCommonUtilsForLua:isFunOpenByKey("coordinates_share") and currentSerId~=selfServerId and cross == -1) or (CCCommonUtilsForLua:isFunOpenByKey("coordinates_share") and currentSerId~=cross and cross ~= -1)
        if state then
            str_info = "#"..CC_ITOA(currentSerId)..","
        end
        str_info = str_info..CC_ITOA(point.x)..":"..CC_ITOA(point.y)
        local msg = _lang_1("108808", str_info)
        if state then
            local dialog = "108808"
            local str_table = {
                "[{\"type\":0,",
                "\"text\":\"",
                str_info,
                "\",",
                "\"textColor\":\"0:0:255\"}]"
            }
            local dialogExtraStr = table.concat(str_table)
            local json = string.join("", "\"", "ChatFavorShare", "\",", "\"", str_info, "\"")
            local attachmentId = "{\"description\":{\"useDialog\":true,\"text\":\"" .. dialog .. "\",\"dialogExtra\":".. dialogExtraStr .. "},\"actionArgs\":[" .. json .. "]}"
            ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", ChannelMsgType.CHANNEL_TYPE_ALLIANCE, ChatType.CHAT_TYPE_ALLIANCE_SYSTEM, msg, dialog, dialogExtraStr, attachmentId)
        else
           if not CCCommonUtilsForLua:isFunOpenByKey("sys_standalone") then
                local msgArr = CCArray:create()
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(msg), "msg")
                dict:setObject(CCString:create(ChatType.CHAT_TYPE_FAVOR_SHARE), "post")
                dict:setObject(CCString:create(""), "sendLocalTime")
                dict:setObject(CCString:create(""), "dialog")
                dict:setObject(msgArr, "resArr")
                dict:setObject(CCString:create(""), "teamUuid")
                ChatController:call("getInstance"):call("sendAllianceMessageCommand", dict)
            else
                local attachmentId = "{\"attachmentId\":\"" .. str_info .. "\"}"
                ChatController:call("getInstance"):call("sendCountryOldChatFromStandalone", ChannelMsgType.CHANNEL_TYPE_ALLIANCE, ChatType.CHAT_TYPE_FAVOR_SHARE, msg, "", "", attachmentId)
            end
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115275"))--115275=分享成功
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
    end
    self:closeThis()
end

function DBTWTroopInfoView:onCommandMarkClick()
    local dic = CCDictionary:create()
	dic:setObject(CCInteger:create(self.cityIndex), "point")	
    dic:setObject(CCString:create(self.carriageInfo.uuid), "carriageUuid")
    onFireEvent("onOpenDragonBattleCommandAddMarkView", dic)	
end

function DBTWTroopInfoView:onTouchBegan(x, y)
    if isTouchInside(self.m_btn1, x, y) 
        or isTouchInside(self.m_btn2, x, y) 
        or isTouchInside(self.m_btn3, x, y) then
        return false
    end

    return true
end

function DBTWTroopInfoView:onTouchEnded(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_WORLD then return end
    if isTouchInside(self.ui.m_infoBG, x, y) then
        local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
        if marchInfo then
            self.carrCtl.followMarchId = ""
            WorldMapView:call("gotoTilePoint", ccp(marchInfo.endPoint.x, marchInfo.endPoint.y))
        end
    end
    self:closeThis()
end

function DBTWTroopInfoView:closeThis()
    if self.isClosing then return end
    self.isClosing = true

    local function compelte()
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId == SCENE_ID_WORLD then 
            local world = WorldMapView:call("instance")
            world:call("removeTouchEffect")
        end
        self:call("closeSelf")
    end
    self.aniManager:setAnimationCompletedCallback(compelte)

    local aniName = "FadeOut"
    if self.btnCnt == 3 or self.btnCnt == 5 then
        aniName = "FadeOut5"
    elseif self.btnCnt == 2 then
        aniName = "FadeOut2"
    elseif self.btnCnt == 4 then
        aniName = "FadeOut4"
    end
    
    self.aniManager:runAnimationsForSequenceNamed(aniName)
end

return DBTWTroopInfoView