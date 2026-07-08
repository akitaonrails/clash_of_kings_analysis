--[[ 
    领主死斗：
    @author: Awen
    @date: 2019-12-18
 ]]
local FightDeathReadyView = class("FightDeathReadyView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

function FightDeathReadyView.create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "FightDeath_face")
    local view = FightDeathReadyView.new()
    Drequire("game.fightDeath.FightDeathReadyView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function FightDeathReadyView:initView(data)
    registerTouchHandler(self)

    if data then
        self.v_data = data
        self:refreshView()
    else
        if FightDeathController:isHasFightInfo() then
            self:refreshData()
        end
    end

    return true
end

function FightDeathReadyView:refreshData()
    self.v_data = FightDeathController.CurFight
    self:refreshView()
end

function FightDeathReadyView:refreshView()
    local _totalPopularity = 0
    local isReadyNone = true
    for i = 1, 2 do
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", self.v_data.Players[i].uid, self.v_data.Players[i].pic, self.v_data.Players[i].picfraId, self.v_data.Players[i].picVer, 95)
        self.ui["m_nodeHead" .. i]:removeAllChildren()
        self.ui["m_nodeHead" .. i]:addChild(headIcon)

        if atoi(self.v_data.Players[i].isReady) == 0 then
            self.ui["m_labelState" .. i]:setColor(cc.c3b(208, 124, 68))
            self.ui["m_labelState" .. i]:setString(getLang("9900231"))  --9900231=准备中
            isReadyNone = false
        else
            self.ui["m_labelState" .. i]:setColor(cc.c3b(132, 233, 170))
            self.ui["m_labelState" .. i]:setString(getLang("9900229"))  --9900229=准备完成
        end

        self.ui["m_labelPower" .. i]:setString(CC_CMDITOA(atoi(self.v_data.Players[i].power)))
        self.ui["m_labelName" .. i]:setString(self.v_data.Players[i].userName)
        self.ui["m_labelLevel" .. i]:setString(string.format("Lv.%d", atoi(self.v_data.Players[i].level)))
        if string.isNilOrEmpty(self.v_data.Players[i].allianceName) then
            self.ui["m_labelAlliance" .. i]:setString(getLang("115207"))            --115207=无联盟
        else
            self.ui["m_labelAlliance" .. i]:setString(self.v_data.Players[i].allianceName)  --9900211=领主联盟：{0}
        end
        self.ui["m_labelScope" .. i]:setString(CC_ITOA_K(atoi(self.v_data.ArmyScope)))

        local _popularity = atoi(self.v_data.Players[i].popularity)
        self.ui["m_labelPopularity" .. i]:setString(_popularity)
        _totalPopularity = _totalPopularity + _popularity
    end

    local _uuid = PlayerInfoController:getUid()
    local _isSelfBattle = false
    self.isSelfReady = false
    for i = 1, 2 do
        if self.v_data.Players[i].uid == _uuid then
            _isSelfBattle = true
            self.isSelfReady = atoi(self.v_data.Players[i].isReady) > 0
            break
        end
    end
    if _isSelfBattle then
        if self.isSelfReady or isReadyNone then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFinish, getLang("9900302"))  --9900302=取消准备
            self.ui.m_btnEdit:setEnabled(false)
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFinish, getLang("9900229"))  --9900229=准备完成
            self.ui.m_btnEdit:setEnabled(true)
        end

        if atoi(self.v_data.State) == 3 or isReadyNone then    --双方都准备完成
            self.ui.m_btnFinish:setEnabled(false)
            self.ui.m_btnEdit:setEnabled(false)
        end

        self.ui.m_nodeVote:setVisible(false)
        self.ui.m_labelTitle:setString(getLang("9900242")) --9900242=战前准备

        local function refresh()
            local _time = atoi(self.v_data.Time) - getTimeStamp()
            if _time >= 0 then
                self.ui.m_labelTime:setString(getLang("9900217", format_time(_time)))  --9900217={0}后自动开战
            else
                self.ui.m_labelTime:setString("")
                self:cancelSchedule()
            end
        end
        refresh()
        self:cancelSchedule()
        self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) refresh() end, 1, false)
    else
        self.ui.m_labelTitle:setString(getLang("9900218")) --9900218=支持领主
        self.ui.m_nodeReady:setVisible(false)
        self.ui.m_nodeVote:setVisible(true)
        local support = atoi(self.v_data.IsSupporter)
        self.ui.m_btnVote1:setEnabled(support == 0 or support == 1)
        self.ui.m_btnVote2:setEnabled(support == 0 or support == 2)
    end

    if _totalPopularity == 0 then
        self.ui.m_sprPopularity1:setScaleX(0.5)
        self.ui.m_sprPopularity2:setScaleX(0.5)
    else
        local _process = atoi(self.v_data.Players[1].popularity) / math.max(1, _totalPopularity)
        self.ui.m_sprPopularity1:setScaleX(_process)
        self.ui.m_sprPopularity2:setScaleX(1 - _process)
    end
end

function FightDeathReadyView:cancelSchedule()
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
        self.schedule = nil
    end
end

function FightDeathReadyView:onEnter()
    registerScriptObserver(self, self.refreshData, "FightDeathReadyView:refreshData")
    registerScriptObserver(self, self.refreshView, "FightDeathReadyView:refreshView")
end

function FightDeathReadyView:onExit()
    self:cancelSchedule()
    unregisterScriptObserver(self, "FightDeathReadyView:refreshData")
    unregisterScriptObserver(self, "FightDeathReadyView:refreshView")
end

function FightDeathReadyView:onClickBtnClose()
    self:closeSelf()
end

function FightDeathReadyView:onClickBtnVoteList()
    local view = Drequire("game.fightDeath.FightDeathVoteListView").create(self.v_data.Uuid)
    PopupViewController:addPopupView(view)
end

function FightDeathReadyView:onClickBtnVote1()
    if self.v_data.Players[1] then
        local view = Drequire("game.fightDeath.FightDeathVoteView").create(self.v_data.Uuid, self.v_data.Players[1])
        PopupViewController:addPopupView(view)
    end
end

function FightDeathReadyView:onClickBtnVote2()
    if self.v_data.Players[2] then
        local view = Drequire("game.fightDeath.FightDeathVoteView").create(self.v_data.Uuid, self.v_data.Players[2])
        PopupViewController:addPopupView(view)
    end
end

function FightDeathReadyView:onClickBtnFinish()
    Dprint('FightDeathReadyView:onClickBtnFinish')
    if self.isSelfReady then
        FightDeathController:reqCancelReady()
    else
        FightDeathController:reqReadyFinish()
    end
end

function FightDeathReadyView:onClickBtnEdit()
    Dprint('FightDeathReadyView:onClickBtnEdit', self.v_data.ArmyScope, self.v_data.ArmyLevel)
    CCSafeNotificationCenter:postNotification("FightDeathListView:onClickBtnClose")
    self:onClickBtnClose()

    local view = Drequire("game.CommonPopup.BattleView"):createViewForFightDeath(self.v_data.ArmyScope, self.v_data.ArmyLevel)
    PopupViewController:call("addPopupInView", view)
end

-------------------------------------------------------------- 
function FightDeathReadyView:onTouchBegan(x, y)
    return true
end

function FightDeathReadyView:onTouchMoved(x, y)
end

function FightDeathReadyView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

return FightDeathReadyView