-- 菜单
local DBTWTroopInfoOtherView = class("DBTWTroopInfoOtherView", PopupBaseView)

DBTWTroopInfoViewController = DBTWTroopInfoViewController or {}
ccb["DBTWTroopInfoViewController"] = DBTWTroopInfoViewController

local TOTAL_BUTTON_NUM = 5
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30

function DBTWTroopInfoOtherView:create( uuid )
    local view = DBTWTroopInfoOtherView.new(uuid)
    Drequire("game.dragonBattle.S11DBTerritorialWar.throne.DBTWTroopInfoView_ui"):create(view, 1)
    if view:initView(uuid) == false then
        view = nil
    end
    return view
end

function DBTWTroopInfoOtherView:ctor(uuid)
    self.uuid = uuid
    self.btnCnt = 0
    -- self.saveMarchId = ""
    self.carrCtl = DBTerritorialWarController.getInstance().carrCtl
end

function DBTWTroopInfoOtherView:initView( uuid )
    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if not marchInfo then return false end

    self.cityIndex = atoi(marchInfo.index)
    self.playerUuid = marchInfo.ouid
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)
    self.aniManager = ccb["DBTWTroopInfoViewController"]["mAnimationManager"]

    self.ui.m_addNode:setVisible(false)
    local name = marchInfo.playerName
    if not string.isNilOrEmpty(marchInfo.leagueAsn) then
        name = "(" .. marchInfo.leagueAsn .. ")" .. name
    end
    self.ui.m_nameAndAlliance:setString(name)
    if marchInfo:isBack() then
        self.ui.m_tilePoint:setString(getLang("108572"))
    elseif marchInfo.marchType == MarchMethodType.MethodScout then
        self.ui.m_tilePoint:setString(getLang("108539"))
    else
        self.ui.m_tilePoint:setString(getLang("108562"))
    end
    
    self:refreshView()
    return true
end

function DBTWTroopInfoOtherView:setButtonCount(count)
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

function DBTWTroopInfoOtherView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function DBTWTroopInfoOtherView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function DBTWTroopInfoOtherView:setButtonIcon(index, iconName)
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

function DBTWTroopInfoOtherView:refreshView()
    local function setCallBack(name, index, func, icon)
        local function callback() func(self) end
        self:setButtonName(index, name)
        self:setButtonCallback(index, callback)
        self:setButtonIcon(index, icon)
    end

    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if not marchInfo then
        return
    end
    local isSelf = marchInfo.ownerType == PlayerType.PlayerSelf
    if not isSelf then
        local marchInfos = self.carrCtl:getAllMarchInfo()
        for _uuid, _marchInfo in pairs(marchInfos) do
            if not _marchInfo:isDarts() and (_marchInfo.marchType == MarchMethodType.MethodRally or _marchInfo.marchType == MarchMethodType.MethodUnion) 
                and _marchInfo.teamUid == marchInfo.teamUid and _marchInfo.uuid ~= marchInfo.uuid then
                isSelf = _marchInfo.ownerType == PlayerType.PlayerSelf
                break
            end
        end
    end
    if not isSelf then self:setButtonCount(0) return end
    if marchInfo:isBack() then 
        self:setButtonCount(2)
        setCallBack(getLang("108724"), 1, self.onClickTroop, "tile_pop_icon5.png") --108724=部队详情
        setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")--104903=加速
    else
        self:setButtonCount(3)
        setCallBack(getLang("104903"), 3, self.accelerate, "tile_pop_icon15.png")--104903=加速
        setCallBack(getLang("108556"), 1, self.recall, "tile_pop_icon6.png")--108556=召回
        local rallyState = marchInfo:getRallyState()
        if rallyState == 2 or rallyState == 4 then
            setCallBack(getLang("115191"), 1, self.recall, "tile_pop_icon6.png")--115191=解散
        end
        setCallBack(getLang("108724"), 2, self.onClickTroop, "tile_pop_icon5.png") --108724=部队详情
    end
end

function DBTWTroopInfoOtherView:update(dt)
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
        local endPos = marchInfo.endPoint
        if marchInfo.stateType ~= MarchStateType.StateReturn then
            local dx, dy = marchInfo.dartsCb(marchInfo.targetUuid)
            if dx then
                endPos  = WorldController:call("getTilePointByViewPoint", ccp(dx, dy))
            end
        end
        local pointStr = getLang("108740", tostring(math.floor(endPos.x)), tostring(math.floor(endPos.y)))
        self.ui.m_pointLabel:setString(pointStr)
    else
        self.ui.m_pointLabel:setString(format_time_q(remainTime / 1000))
    end
end

function DBTWTroopInfoOtherView:onEnter()
    self:update()
    self:playShowAni()

	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function DBTWTroopInfoOtherView:onExit()
    self.carrCtl.followMarchId = ""
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function DBTWTroopInfoOtherView:playShowAni()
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

-- 加速
function DBTWTroopInfoOtherView:accelerate()
    local marchId = self.uuid
    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if marchInfo and not string.isNilOrEmpty(marchInfo.teamUid) then
        marchId = marchInfo.teamUid
    end

    local startTime = GlobalData:call("changeTime", marchInfo.startTime / 1000)
    local endTime = GlobalData:call("changeTime", marchInfo.endTime / 1000)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("UseCDToolView"), "name")
    dict:setObject(CCString:create(marchId), "uuid")
    dict:setObject(CCString:create("-3"), "qid")
    dict:setObject(CCString:create("1"), "timeFlag")
    dict:setObject(CCString:create(tostring(startTime)), "startTime")
    dict:setObject(CCString:create(tostring(endTime)), "endTime")
    LuaController:call("openPopViewInLua", dict) 

    self:closeThis()
end

-- 召回
function DBTWTroopInfoOtherView:recall()
    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if marchInfo:isOccupy() then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tostring(self.uuid)), "marchId")
        WorldMapView:call("afterMarchCancel", dict)
    elseif marchInfo.marchType == MarchMethodType.MethodRally
        or marchInfo.marchType == MarchMethodType.MethodTeamRally
        or marchInfo.marchType == MarchMethodType.CAMP_TEAM_BATTLE then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.uuid), "marchId")
		local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_MARCH_CANCEL_RALLY, dict)
		PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.uuid), "marchId")
		local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_MARCH_CANCEL, dict)
		PopupViewController:addPopupInView(view)
    end
    self:call("closeSelf")
end

-- 部队详情
function DBTWTroopInfoOtherView:onClickTroop( ... )
    local marchId = self.uuid
    local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
    if marchInfo and not string.isNilOrEmpty(marchInfo.teamUid) and marchInfo.stateType ~= MarchStateType.StateReturn then
        marchId = marchInfo.teamUid
    end
    local view = Drequire('game.WorldMapView.TroopInformationView'):create(marchId, -1, self.playerUuid)
	PopupViewController:addPopupView(view)

    self:closeThis()
end

function DBTWTroopInfoOtherView:onTouchBegan(x, y)
    if isTouchInside(self.m_btn1, x, y) 
        or isTouchInside(self.m_btn2, x, y) 
        or isTouchInside(self.m_btn3, x, y) then
        return false
    end

    return true
end

function DBTWTroopInfoOtherView:onTouchEnded(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_WORLD then return end
    if isTouchInside(self.ui.m_infoBG, x, y) then
        local marchInfo = self.carrCtl:getMarchInfo(self.uuid)
        if marchInfo then
            self.carrCtl.followMarchId = ""
            local pos = marchInfo.endPointMap
            if marchInfo.stateType ~= MarchStateType.StateReturn then
                local macheModel = self.carrCtl:getMarchInfo(marchInfo.targetUuid)
                pos = macheModel and macheModel:getLocation() or marchInfo.endPointMap
            end
            local point = WorldController:call("getTilePointByViewPoint", pos)
            WorldMapView:call("gotoTilePoint", point)
        end
    end
    self:closeThis()
end

function DBTWTroopInfoOtherView:closeThis()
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

return DBTWTroopInfoOtherView