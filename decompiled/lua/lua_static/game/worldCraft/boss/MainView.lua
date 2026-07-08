local MainView = class("MainView", PopupBaseView)

function MainView:create(pointId)
    local view = MainView.new(pointId)
    Drequire("game.worldCraft.boss.MainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function MainView:ctor(pointId)
    local cityInfo = WorldController:call("getCityInfoByIndex", pointId)
    local luaMap = cityInfo:call("getLuaMap")
    self.bossId = luaMap.id
    self.pointId = pointId
    self.canFight = false
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function MainView:initView()
    self:initHyperNode()
    self.ctrl:reqBossData(self.pointId)
    self.ui.m_attackBtn:setEnabled(false)

    self.useStamina = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.bossId, "usePower")
    self.ui.m_attackTxt:setString(getLang("623023"))
    self.ui.m_staminaTxt:setString(getLang("623024", self.useStamina))
    self.ui.m_stateTxt:setString(getLang("45000206", ""))

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.bossId, "name")
    self.ui.m_titleTxt:setString(getLang(name))

    return true
end

function MainView:initHyperNode()
    local x, y = self.ui.m_allysTxt:getPosition()
    local anchor = self.ui.m_allysTxt:getAnchorPoint()
    local parent = self.ui.m_allysTxt:getParent()

	local hyperText = "<s 18><c 84e9aaff><h " .. getLang("45000208") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), false)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
    parent:addChild(pLabel)
	
	local function onRegisterHyper() self:onClickMember() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

function MainView:refreshView(params)
    local data = dictToLuaTable(params)

    self.canFight = (data.canFight == "1")
    self.escapeTime = atoi(data.escapeTime) / 1000
    self.rank = data.rank or {}

    local function sort(c1, c2)
        return atoi(c2.point) < atoi(c1.point)
    end
    table.sort(self.rank, sort)

    for index, data in ipairs(self.rank) do
        local color = self.ctrl:getCampColor(data.camp)
        self.ui["m_campText" .. index .. "1"]:setColor(color)
        self.ui["m_campText" .. index .. "1"]:setString(tostring(index))
        self.ui["m_campText" .. index .. "2"]:setColor(color)
        self.ui["m_campText" .. index .. "2"]:setString(CC_CMDITOA(data.point))
        self.ui["m_campText" .. index .. "3"]:setColor(color)
        self.ui["m_campText" .. index .. "3"]:setString(tostring(data.name))

        local flag = self.ctrl:getCampFlag(data.camp)
        local flagSp = CCLoadSprite:call("createSprite", flag)
        self.ui["m_campNode" .. index]:addChild(flagSp)
        CCCommonUtilsForLua:setSpriteMaxSize(flagSp, 40)

        if atoi(data.camp) == self.ctrl.camp then
            self.ui.m_mRankTxt1:setColor(color)
            self.ui.m_mRankTxt2:setColor(color)
            self.ui.m_mRankTxt3:setColor(color)
            self.ui.m_mRankTxt1:setString(tostring(index))
            self.ui.m_mRankTxt2:setString(CC_CMDITOA(data.point))
            self.ui.m_mRankTxt3:setString(tostring(data.name))

            local flag = self.ctrl:getCampFlag(data.camp)
            local flagSp = CCLoadSprite:call("createSprite", flag)
            self.ui.m_campNode3:addChild(flagSp)
            CCCommonUtilsForLua:setSpriteMaxSize(flagSp, 40)
        end
    end
end

function MainView:onEnterFrame()
    if not self.escapeTime then return end

    local now = GlobalData:call("getTimeStamp")
    local remain = self.escapeTime - now

    if remain > 0 then
        self.ui.m_attackBtn:setEnabled(self.canFight)
    else
        remain = 0
        self.ui.m_attackBtn:setEnabled(false)
    end

    self.ui.m_stateTimeTxt:setString(format_time(remain))
end

function MainView:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshView, "msg.craft.boss")
end

function MainView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.boss")
end

function MainView:onClickMember()
    local memberView = Drequire("game.worldCraft.boss.MemberView"):create(self.pointId)
    if memberView then
        PopupViewController:addPopupInView(memberView)
    end
end

function MainView:onClickAttack()
    local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
    if stamina >= atoi(self.useStamina) then
        WorldController:call("openMarchDeploy", self.pointId, 1, 0, MarchMethodType.NationalWarBoss)
        self:call("closeSelf")
    else
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, nil, "137565")
        PopupViewController:addPopupInView(view)
    end
end

return MainView

