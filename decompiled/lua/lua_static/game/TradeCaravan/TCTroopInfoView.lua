local TCTroopInfoView = class("TCTroopInfoView", PopupBaseView)

TCTroopInfoViewController = TCTroopInfoViewController or {}
ccb["TCTroopInfoViewController"] = TCTroopInfoViewController

local TOTAL_BUTTON_NUM = 5
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30

function TCTroopInfoView:create(uuid)
    local view = TCTroopInfoView.new(uuid)
    Drequire("game.TradeCaravan.TCTroopInfoView_ui"):create(view, 1)
    if view:initView() then return view end
end

function TCTroopInfoView:ctor(uuid)
    self.uuid = uuid
    self.btnCnt = 0
    self.saveMarchId = ""
    self.dataCtrl = require("game.TradeCaravan.TradeCaravanController").getInstance()   
end

function TCTroopInfoView:initView()
    self.ui.m_nodeBase:setPositionY(self.ui.m_nodeBase:getPositionY() + 100)

    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)

    self.aniManager = ccb["TCTroopInfoViewController"]["mAnimationManager"]

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then return false end

    -- local name = marchInfo.ownerInfo.name
    -- if marchInfo.ownerInfo.abbr ~= "" then
    --     name = "(" .. marchInfo.ownerInfo.abbr .. ")" .. name
    -- end
    -- self.ui.m_nameAndAlliance:setString(name)

    self.ui.m_tilePoint:setString(getLang("53109943"))

    self:refreshView()

    return true
end

function TCTroopInfoView:setButtonCount(count)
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
        -- btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setTouchPriority(3) 

        local node = self.ui["m_node" .. index]
        node:setVisible(false)

        local btnNode = self.ui["m_btnNode" .. index]
        if btnNode then
            btnNode:addChild(btn)
        end
    end
end

function TCTroopInfoView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function TCTroopInfoView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function TCTroopInfoView:setButtonIcon(index, iconName)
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

function TCTroopInfoView:refreshView()
    local function setCallBack(name, index, func, icon)
        local function callback() func(self) end
        self:setButtonName(index, name)
        self:setButtonCallback(index, callback)
        self:setButtonIcon(index, icon)
    end

    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local selfAllianceId = playerInfo:call("getAllianceId")
    --刷新一下ownerType
    marchInfo:setOwnerType(mineUid, selfAllianceId)
    --自己
    if marchInfo.ownerType == PlayerType.PlayerSelf then    
        --镖车
        self:setButtonCount(1)
        setCallBack(getLang("53109942"), 1, self.informationSelf, "icon_camel2.png")
    elseif marchInfo.ownerType == PlayerType.PlayerAlliance then
        --联盟
        self:setButtonCount(1)
        setCallBack(getLang("53109911"), 1, self.information, "icon_camel2.png")
    else
        self:setButtonCount(2)
        setCallBack(getLang("53109911"), 1, self.information, "icon_camel2.png")
        setCallBack(getLang("53109912"), 3, self.attack, "tile_pop_icon4.png")
    end
    self:refreshHintLabel(marchInfo)
end

function TCTroopInfoView:refreshHintLabel(marchInfo)
    self.ui.m_nameAndAlliance:setVisible(false)
    if marchInfo.ownerType ~= PlayerType.PlayerSelf then
        self.ui.m_nameAndAlliance:setVisible(true)
        local data = marchInfo.m_data
        if data then
            self.ui.m_nameAndAlliance:setVisible(true)
            local count = atoi(self.dataCtrl:getRobCartTimes()) - atoi(data.interceptedTimes)
            -- self.ui.m_nameAndAlliance:setString(count .. "/" .. self.dataCtrl:getRobCartTimes())
            self.ui.m_nameAndAlliance:setString(getLang("53110007", count, self.dataCtrl:getRobCartTimes()))
        end
    end
end

function TCTroopInfoView:update(dt)
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end

    if marchInfo.ownerType == PlayerType.PlayerSelf  then
        local pointStr = getLang("108740", tostring(math.floor(marchInfo.endPoint.x)), tostring(math.floor(marchInfo.endPoint.y)))
        self.ui.m_pointLabel:setString(pointStr)
    else
        local now = WorldController:call("getTime")
        local remainTime = marchInfo.endTime - now
        if remainTime <= 0 then 
            self:closeThis()
            return
        end
        self.ui.m_pointLabel:setString(format_time_q(remainTime / 1000))
    end
end

function TCTroopInfoView:onEnter()
    if self.saveMarchId and self.saveMarchId ~= "" then
        self.dataCtrl.followMarchId = self.saveMarchId
    end
    self:update()
    self:playShowAni()
    -- local function update(dt) self:update(dt) end 
	-- self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1, false)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.update)
end

function TCTroopInfoView:onExit()
    self.saveMarchId = self.dataCtrl.followMarchId
    self.dataCtrl.followMarchId = ""
    --cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
end

function TCTroopInfoView:playShowAni()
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

function TCTroopInfoView:informationSelf()
    self:closeThis()
    self.dataCtrl:showMapView(self.dataCtrl:getSelfCarDataByUUid(self.uuid), true)
end

function TCTroopInfoView:information()
    self:closeThis()
    -- self.dataCtrl:showMapView(self.dataCtrl:getTargetByUUid(self.uuid), false)
    self.dataCtrl:showDetailCarView(self.dataCtrl:getTargetByUUid(self.uuid), false)
end

function TCTroopInfoView:pushPop()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis()
        return
    end

    if marchInfo:isDarts() and marchInfo.ownerType ~= PlayerType.PlayerSelf then
        self:retain()
        PopupViewController:call("removePopupView", self, false)
        PopupViewController:call("pushPop", self, true)
        self:release()
    else
        self:closeThis()
    end
end

function TCTroopInfoView:troop()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    
    self:pushPop()

    local uuid = marchInfo:isDarts() and marchInfo.escortUuid or marchInfo.uuid
    local rewardT = {}
    if marchInfo.rewardId and marchInfo.rewardId ~= "" then
        table.insert(rewardT, marchInfo.rewardId)
    end
    if marchInfo.luckyReward then
        table.insert(rewardT, marchInfo.luckyReward)
    end

    local camelUuid = marchInfo:isDarts() and marchInfo.uuid or ""
    local view = Drequire("game.TradeCaravan.TradeCaravanDetailView"):create(marchInfo.ownerInfo, camelUuid, uuid, rewardT, marchInfo.baseRate)
    PopupViewController:addPopupView(view)
end

function TCTroopInfoView:attack()
    local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
    if not marchInfo then 
        self:closeThis() 
        return
    end
    local function doAttack()
        -- self:pushPop()
        self:closeThis()
        local view = Drequire("game.CommonPopup.BattleView"):createViewForTradeCaravanAttack(-176, self.uuid, {isAllSelect = true})
        PopupViewController:addPopupInView(view)
    end
    doAttack()
end

function TCTroopInfoView:onTouchBegan(x, y)
    if isTouchInside(self.m_btn1, x, y) 
        or isTouchInside(self.m_btn2, x, y) 
        or isTouchInside(self.m_btn3, x, y) then
        return false
    end

    return true
end

function TCTroopInfoView:onTouchEnded(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_WORLD then return end
    if isTouchInside(self.ui.m_infoBG, x, y) then
        local marchInfo = self.dataCtrl:getMarchInfo(self.uuid)
        if marchInfo then
            self.dataCtrl.followMarchId = ""
            WorldMapView:call("gotoTilePoint", ccp(marchInfo.endPoint.x, marchInfo.endPoint.y))
        end
    end
    self:closeThis()
end

function TCTroopInfoView:closeThis()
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

return TCTroopInfoView
