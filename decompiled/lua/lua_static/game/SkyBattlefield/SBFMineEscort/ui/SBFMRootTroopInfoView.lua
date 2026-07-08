local SBFMRootTroopInfoView = class("SBFMRootTroopInfoView", PopupBaseView)

SBFMTroopInfoViewController = SBFMTroopInfoViewController or {}
ccb["SBFMTroopInfoViewController"] = SBFMTroopInfoViewController

local TOTAL_BUTTON_NUM = 5
local ICON_TAG = 10
local BUTTON_TAG = 20
local ICON_DEL_TAG = 30
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
local SkyCampWarController =
    require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()

local SkyMarchAction = {
    NONE = 0,
    WALK = 1,
    STOP = 2,
    OVER = 3,
    BUILD = 4 -- 建筑状态
}

function SBFMRootTroopInfoView:create(uuid, isCanvas)
    local view = SBFMRootTroopInfoView.new(uuid, isCanvas)
    Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMTroopInfoView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function SBFMRootTroopInfoView:ctor(uuid, isCanvas)
    self.uuid = uuid
    self.btnCnt = 0
    self.saveMarchId = ""
    self.isCanvas = isCanvas
    self.dataCtrl = SBFMController.getInstance()
end

function SBFMRootTroopInfoView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2)
    end

    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)

    self.aniManager = ccb["SBFMTroopInfoViewController"]["mAnimationManager"]

    local marchInfo = self:getMarchInfo(self.uuid)
    if not marchInfo then
        return false
    end

    self.marchInfo = marchInfo
    -- 可否能援助
    -- self.canReplenishTroops = true

    -- if self.marchInfo:isDarts() then
    --     if self.marchInfo.type == 3 then
    --         self.ui.nodeccb:setPositionY(100)
    --     end
    -- end
    self.ui.m_addNode:setVisible(false)

    local name = marchInfo.teamType == "3" and getLang("360478") or getLang("360477")

    self.ui.m_nameAndAlliance:setString(name)

    self.ui.m_tilePoint:setVisible(false)
    self.ui.m_pMarqueeNum:setVisible(true)

    self:refreshView()

    return true
end

function SBFMRootTroopInfoView:setButtonCount(count)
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

function SBFMRootTroopInfoView:setButtonName(index, name)
    if self.ui["m_nameText" .. index] then
        self.ui["m_nameText" .. index]:setString(name)
    end
end

function SBFMRootTroopInfoView:setButtonCallback(index, callback)
    local btnNode = self.ui["m_btnNode" .. index]
    if btnNode then
        local btn = btnNode:getChildByTag(BUTTON_TAG)
        if btn then
            btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        end
    end
end

function SBFMRootTroopInfoView:setButtonIcon(index, iconName)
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

function SBFMRootTroopInfoView:refreshView()
    local function setCallBack(name, index, func, icon)
        local function callback()
            func(self)
        end
        self:setButtonName(index, name)
        self:setButtonCallback(index, callback)
        self:setButtonIcon(index, icon)
    end

    local marchInfo = self:getMarchInfo(self.uuid)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local myCampId = SkyBattlefieldController.getInstance().myCampId
    --刷新一下ownerType

    if marchInfo.m_state == SkyMarchAction.WALK then
        self:setButtonCount(1)
        setCallBack(getLang("41576037"), 1, self.troop, "tile_pop_icon5.png")
    else
        if marchInfo.ownerType ~= PlayerType.PlayerOther then -- 敌方战场不显示集结按钮
            self:setButtonCount(1)
            setCallBack(getLang("4250187"), 1, self.clickDetail, "tile_pop_icon50.png")
        else
            self:setButtonCount(0)
        end
    end
end

function SBFMRootTroopInfoView:getMoveTagPos(m_tagMarchData)
    if m_tagMarchData then
        local x, y = m_tagMarchData:getLocation()

        if x and y then
            local point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
            return point
        end
    end
    return ccp(-1, -1)
end

function SBFMRootTroopInfoView:update(dt)
    if not self.m_info then
        self:closeThis()
        return
    end

    local now = WorldController:call("getTime")

    local campBattleTeam = self.m_info.teamDetail.campBattleTeam
    if not self.isCanvas then
        local m_tagMarchData = SBFMController.getInstance():getMarchInfo(campBattleTeam.caravanUuid)
        local point = self:getMoveTagPos(m_tagMarchData)
        local pointStr = getLang("108740", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
        self.ui.m_pointLabel:setString(pointStr)
    else
        -- body
        local point = WorldController:call("getPointByIndex", tonumber(campBattleTeam.targetId))
        local pointStr = getLang("108740", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
        self.ui.m_pointLabel:setString(pointStr)
    end
    local max = campBattleTeam.maxSoldiers or "0"
    local currSoldiers = CC_ITOA_K(tonumber(campBattleTeam.currSoldiers or "0"))
    local maxSoldiers = CC_ITOA_K(tonumber(max))
    self.ui.m_pMarqueeNum:setString(getLang("52515225", currSoldiers, maxSoldiers))
end
function SBFMRootTroopInfoView:getMarchInfo(uuid)
    return self.isCanvas and self.dataCtrl:getMarchInfo(uuid) or self.dataCtrl:getRootMarchInfo(uuid)
end

function SBFMRootTroopInfoView:getTeamId()
    local marchInfo = self:getMarchInfo(self.uuid)
    local data = {}

    if self.isCanvas then
        local car = nil
        for k, v in pairs(SkyCampWarController.mTeamMap.rootACity) do
            Dprint("")
            if v.caravanUuid == marchInfo.uuid then
                car = v
                break
            end
        end
        if car then
            data.teamId = car.teamId
            data.isMoveTag = true
        end
    else
        data.teamId = marchInfo.uuid
        data.isMoveTag = true
    end

    return data
end
function SBFMRootTroopInfoView:clickDetail()
    -- 详情

    local marchInfo = self:getMarchInfo(self.uuid)
    if not marchInfo then
        self:closeThis()
        return
    end

    local data = {}

    if self.isCanvas then
        local car = nil
        for k, v in pairs(SkyCampWarController.mTeamMap.rootACity) do
            Dprint("")
            if v.caravanUuid == marchInfo.uuid then
                car = v
                break
            end
        end
        if car then
            data.teamId = car.teamId
            data.isMoveTag = true
        end
    else
        data.teamId = marchInfo.uuid
        data.isMoveTag = true
    end

    local warCtl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    warCtl:openSkyCampWarDetailView(data)

    self:closeThis()
end

function SBFMRootTroopInfoView:updateEntry()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SBFMRootTroopInfoView:onEnter()
    -- if self.saveMarchId and self.saveMarchId ~= "" then
    --     self.dataCtrl.followMarchId = self.saveMarchId
    -- end
    --registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

    local SkyCampWarController =
        require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    local data = self:getTeamId()
    SkyCampWarController:reqSkyCampWarDetail(
        data.teamId,
        data.isMoveTag,
        function(tbl)
            self.m_info = tbl
            self:update()
            self:updateEntry()
        end
    )

    self:playShowAni()
end

function SBFMRootTroopInfoView:onExit()
    -- unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self.dataCtrl.followMarchId = ""
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function SBFMRootTroopInfoView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    dump(data, "@@ SBFMRootTroopInfoView")
    self:refreshView()
end

function SBFMRootTroopInfoView:playShowAni()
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

function SBFMRootTroopInfoView:information()
    self:closeThis()
    self.dataCtrl:showPopView()
end

function SBFMRootTroopInfoView:pushPop()
    local marchInfo = self:getMarchInfo(self.uuid)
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

function SBFMRootTroopInfoView:troop()
    local marchInfo = self:getMarchInfo(self.uuid)
    if not marchInfo then
        self:closeThis()
        return
    end

    self:closeThis()

    --   local uuid = marchInfo:isDarts() and marchInfo.escortUuid or marchInfo.uuid
    local uuid = marchInfo.uuid
    local rewardT = {}
    -- if marchInfo.rewardId and marchInfo.rewardId ~= "" then
    --     table.insert(rewardT, marchInfo.rewardId)
    -- end
    -- if marchInfo.luckyReward then
    --     table.insert(rewardT, marchInfo.luckyReward)
    -- end

    local camelUuid = marchInfo:isDarts() and marchInfo.uuid or ""
    marchInfo.ownerInfo.teamId = marchInfo.teamId
    if marchInfo:isDarts() then
        local view =
            Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMDartsDetailView"):create(
            marchInfo.ownerInfo,
            camelUuid,
            uuid,
            rewardT,
            marchInfo.baseRate,
            marchInfo:isDarts()
        )
        PopupViewController:addPopupView(view)
    else
        local view =
            Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMDetailView"):create(
            marchInfo.ownerInfo,
            camelUuid,
            uuid,
            rewardT,
            marchInfo.baseRate,
            marchInfo:isDarts()
        )
        PopupViewController:addPopupView(view)
    end
end

function SBFMRootTroopInfoView:onTouchBegan(x, y)
    if isTouchInside(self.m_btn1, x, y) or isTouchInside(self.m_btn2, x, y) or isTouchInside(self.m_btn3, x, y) then
        return false
    end

    return true
end

function SBFMRootTroopInfoView:onTouchEnded(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_WORLD then
        return
    end
    if isTouchInside(self.ui.m_infoBG, x, y) then
        self.dataCtrl.followMarchId = ""
    -- local marchInfo = self.dataCtrl:getRootMarchInfo(self.uuid)
    -- if marchInfo then

    --     WorldMapView:call("gotoTilePoint", ccp(marchInfo.endPoint.x, marchInfo.endPoint.y))
    -- end
    end
    self:closeThis()
end

function SBFMRootTroopInfoView:closeThis()
    if self.isClosing then
        return
    end
    self.isClosing = true

    local function compelte()
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId == SCENE_ID_WORLD then
            local world = WorldMapView:call("instance")
            world:call("removeTouchEffect")
        end
        self:call("closeSelf")
        if self.entry then
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        end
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

return SBFMRootTroopInfoView
