-- 自动加入集结
local ActBossAutoAssemblyView = class("ActBossAutoAssemblyView", function() return PopupBaseView:create() end)
function ActBossAutoAssemblyView.create()
    local view = ActBossAutoAssemblyView.new()
    Drequire("game.allianceBoss.ActBossAutoAssemblyView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ActBossAutoAssemblyView:initView()
    registerTouchHandler(self)
    self.ctrl = require("game.allianceBoss.ActBossAssemblyController").getInstance()
    self.chooseState_1 = false -- 是否全兵or使用编队
    self.chooseState_3 = false -- 是否仅离线自动加入
    self.chooseState_4 = true -- 是否选择巨型狮鹫
    self.chooseState_5 = false -- 是否选择三头犬
    -- 参与者每日奖励限制次数
    self.basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k3") or 0
    self:initTextView()

    if not CCCommonUtilsForLua:isFunOpenByKey("monster_hunting_activity") then 
        self.ui.m_chooseNode5:setVisible(false)
        self.ui.m_chooseNodeSp5:setPreferredSize(cc.size(540, 100))
    end

    return true
end

function ActBossAutoAssemblyView:initTextView()
    self.ui.m_labelTitle:setString(getLang("53152804"))
    self.ui.m_armTitle:setString(getLang("53152810"))
    self.ui.m_joinTitle:setString(getLang("53152820"))
    self.ui.m_fightTitle:setString(getLang("53152814"))
    self.ui.m_infoText:setString(getLang("53152817"))

    self.ui.m_allJoinText:setString(getLang("53152811"))
    self.ui.m_useFormationText:setString(getLang("53152812"))
    self.ui.m_autoJoinText:setString(getLang("53152821"))
    self.ui.m_bossName:setString(getLang("53152815"))
    self.ui.m_bossName2:setString(getLang("53142917"))

    self.ui.m_timeText:setString(getLang("53152807",getLang("53152809")))
    self.ui.m_positionText:setString(getLang("53152808",getLang("53152809")))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_stopBtn, getLang("53152818"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_starBtn, getLang("53152819"))
end

function ActBossAutoAssemblyView:refreshData()
    self.m_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    if atoi(self.ctrl.m_rank) <= 0 then
        self.ui.m_positionText:setString(getLang("53152808",getLang("53152809")))
        self.ui.m_timeText:setString(getLang("53152807",getLang("53152809")))
        self.ui.m_stopBtn:setEnabled(false)
    else
        self.ui.m_positionText:setString(getLang("53152808",tostring(self.ctrl.m_rank)))
        self.ui.m_stopBtn:setEnabled(true)
    end
    local rewardCount = math.min(self.ctrl.m_rewardCount, self.basicReward)
    self.ui.m_bossInfo:setString(getLang("53152816",rewardCount,self.basicReward))

    local basicReward2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k7") or 0

    local rewardCount2 = math.min(self.ctrl.m_rewardCountSummon, basicReward2)
    self.ui.m_bossInfo2:setString(getLang("53152816", rewardCount2, basicReward2))

    self:refreshCD()
    self:setChooseState()
end

function ActBossAutoAssemblyView:setChooseState()
    self.chooseState_1 = self.ctrl.m_allSoldiers == 1 and true or false
    self.chooseState_3 = self.ctrl.m_noOnlineJoin == 1 and true or false
    self.ui.m_choose1:setVisible(self.chooseState_1)
    self.ui.m_choose2:setVisible(not self.chooseState_1)
    self.ui.m_choose3:setVisible(self.chooseState_3)
    -- self.ui.m_choose4:setVisible(self.chooseState_4)
    -- self.ui.m_choose5:setVisible(self.chooseState_5)

    if self.ctrl.m_flag == 0 then
        self.ui.m_choose4:setVisible(false)
        self.ui.m_choose5:setVisible(false)
        self.chooseState_4 = false
        self.chooseState_5 = false
    elseif self.ctrl.m_flag == 1 then
        self.ui.m_choose4:setVisible(true)
        self.ui.m_choose5:setVisible(false)
        self.chooseState_4 = true
        self.chooseState_5 = false
    elseif self.ctrl.m_flag == 2 then
        self.ui.m_choose4:setVisible(false)
        self.ui.m_choose5:setVisible(true)
        self.chooseState_4 = false
        self.chooseState_5 = true
    elseif self.ctrl.m_flag == 3 then
        self.ui.m_choose4:setVisible(true)
        self.ui.m_choose5:setVisible(true)
        self.chooseState_4 = true
        self.chooseState_5 = true
    end
    self:refreshStarBtn()
end

function ActBossAutoAssemblyView:refreshStarBtn()
    if not self.chooseState_4 and not self.chooseState_5 then
        self.ui.m_starBtn:setEnabled(false)
    else
        self.ui.m_starBtn:setEnabled(true)
    end
end

function ActBossAutoAssemblyView:refreshCD()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.m_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp(dt) end, 1, false)
    end
end

function ActBossAutoAssemblyView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.m_endTime - _stamp
    if _time >= 0 then
        local str = CC_SECTOA(_time)
        self.ui.m_timeText:setString(getLang("53152807",str))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.ui.m_stopBtn:setEnabled(false)
        self.ui.m_positionText:setString(getLang("53152808",getLang("53152809")))
        self.ui.m_timeText:setString(getLang("53152807",getLang("53152809")))
    end
end

function ActBossAutoAssemblyView:onEnter()
    registerScriptObserver(self, self.refreshData, 'ACTBOSSASSEMBLY_GETDATA_BACK')
    registerScriptObserver(self, self.refreshData, 'ACTBOSSASSEMBLY_SAVEDATA_BACK')
    self.ctrl:reqData()
end

function ActBossAutoAssemblyView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "ACTBOSSASSEMBLY_GETDATA_BACK")
    unregisterScriptObserver(self,  "ACTBOSSASSEMBLY_SAVEDATA_BACK")
end

function ActBossAutoAssemblyView:setJoinTypeShow()
    self.chooseState_1 = not self.chooseState_1
    self.ui.m_choose1:setVisible(self.chooseState_1)
    self.ui.m_choose2:setVisible(not self.chooseState_1)
end

-- 全兵加入
function ActBossAutoAssemblyView:onClickChoose1()
    self:setJoinTypeShow()
end
-- 使用编队
function ActBossAutoAssemblyView:onClickChoose2()
    self:setJoinTypeShow()
end
-- 仅离线时加入
function ActBossAutoAssemblyView:onClickChoose3()
    self.chooseState_3 = not self.chooseState_3
    self.ui.m_choose3:setVisible(self.chooseState_3)
end

-- 选择Boss-巨型狮鹫 
function ActBossAutoAssemblyView:onClickChoose4()
    self.chooseState_4 = not self.chooseState_4
    self.ui.m_choose4:setVisible(self.chooseState_4)
    self:refreshStarBtn()
end

function ActBossAutoAssemblyView:onClickChoose5()
    self.chooseState_5 = not self.chooseState_5
    self.ui.m_choose5:setVisible(self.chooseState_5)
    self:refreshStarBtn()
end


function ActBossAutoAssemblyView:sendCmd(type)
    local startJoin = type
    local allSoldiers = self.chooseState_1 == true and 1 or 0
    local noOnlineJoin = self.chooseState_3 == true and 1 or 0
    local flag = 0
    if self.chooseState_4 and self.chooseState_5 then
        flag = 3
    elseif self.chooseState_4 then
        flag = 1
    elseif self.chooseState_5 then
        flag = 2
    end

    self.ctrl:reqOpenOrStopAuto(startJoin, allSoldiers, noOnlineJoin, flag)
end


function ActBossAutoAssemblyView:onClickStar()
    self:sendCmd(1)
end

function ActBossAutoAssemblyView:onClickStop()
    self:sendCmd(0)
end

function ActBossAutoAssemblyView:onClickSetting()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("MarchFormationView"), "name")
    dict:setObject(CCString:create("999"), "index")
    LuaController:call("openPopViewInLua", dict)
    self:onClickBtnClose()
end

function ActBossAutoAssemblyView:onClickJoinTps()
	local params = {}
    params.title = getLang("53152804")
    params.info = getLang("53152813")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ActBossAutoAssemblyView:onClickTypeTips()
	local params = {}
    params.title = getLang("53152804")
    params.info = getLang("53152822")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ActBossAutoAssemblyView:onClickBtnClose()
	self:closeSelf()
end

function ActBossAutoAssemblyView:onTouchBegan(x, y)
    return true
end

function ActBossAutoAssemblyView:onTouchMoved(x, y)
end

function ActBossAutoAssemblyView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_touchNode, x, y) then
		return
	end
    self:closeSelf()
end

return ActBossAutoAssemblyView