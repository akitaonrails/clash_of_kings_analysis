--银行产品
local FestivalActivitiesBankCell = class("FestivalActivitiesBankCell", function()
    return cc.TableViewCell:create()
end)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBankCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
    default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBankCell_v2_ui"
end
function FestivalActivitiesBankCell:create()
    local view = FestivalActivitiesBankCell.new()
    Drequire(default_ccb_ui):create(view, 0)
    self.bankDataCtl = require("game.FestivalActivities.FestivalActivitiesBankController").getInstance()
    return view
end

function FestivalActivitiesBankCell:onEnter()
	if self.entry then self.entry = nil end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
	end, 1, false))
end

function FestivalActivitiesBankCell:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function FestivalActivitiesBankCell:refreshCell(info , idx)
    self.ui.m_timeLabel:setString("")
    self.ui.m_bankBtn:setVisible(true)
    local base_rate = info.rate
    local extra_rate = info.extraRate
    self.type = info.type
  
    local dialogTitle =  CCCommonUtilsForLua:call("getPropByIdGroup", "new_bank", self.type, "name")
    self.ui.m_bankName:setString(getLang(dialogTitle))
    local rate = getLang("4249985")..string.format( "%0.2f",base_rate).."%"
    self.ui.m_bankNum1:setString(rate)
    local exRate = "+"..string.format( "%0.2f",extra_rate).."%"
    self.ui.m_bankNum2:setString(exRate)
    self.ui.m_bankNum2:setPositionX(self.ui.m_bankNum1:getContentSize().width+20)

    self.state = self:checkState() --是否已购买
    self.dealTime = self:getDealTiem()  
    self:setButtonState()
end

function FestivalActivitiesBankCell:checkState()
    local deposit = self.bankDataCtl.m_deposit
    for k,v in pairs(deposit or {}) do
        if v.type == self.type then
            return 1
        end
    end
    return 0
end

function FestivalActivitiesBankCell:getDealTiem()
    if self.state == 1 then
        local deposit = self.bankDataCtl.m_deposit
        for k,v in pairs(deposit or {}) do
            if v.type == self.type then
                return tonumber(v.endTime)
            end
        end
    end
    return nil
end

--产品收益倒计时，结束后刷新button状态，延后10秒处理
function FestivalActivitiesBankCell:updateTime(dt)
    if nil~=self.dealTime then
        local now = getTimeStamp()
        local lessTime = self.dealTime/1000 - now
        if lessTime >= 0 then
            self.ui.m_timeLabel:setString(CC_SECTOA(lessTime))
        elseif lessTime < 0 and lessTime >= -1 then
            self.bankDataCtl:reqData()
        end
    else
        self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function FestivalActivitiesBankCell:setButtonState()   
    --未购买
    if self.state == 0 then
        CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_bankBtn, "BTN_huanganniu.png")
        self.ui.m_btnLabel:setString(getLang("4249717"))
    else        
        local now = getTimeStamp()     
        if self.dealTime/1000 >= now then --进行中
            self.ui.m_bankBtn:setVisible(false)
            self.ui.m_btnLabel:setString(getLang("4249986"))
        else --待领取
            CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_bankBtn, "BTN_lvanniu.png")
            self.ui.m_btnLabel:setString(getLang("4249120"))
        end
        
    end
end

--判断是否解锁
function FestivalActivitiesBankCell:checkIsUnLockBuild()
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_BANK)
    if buildId > 0 then
        local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", buildId)		
        if buildInfo then
            local open = buildInfo:getProperty("open")
            local cityLv = FunBuildController:call("getMainCityLv")
            if open <= cityLv then
                return true
            end
        end
    end
    return false
end

--按钮点击 FUN_BUILD_BANK = 438000 --新版银行
function FestivalActivitiesBankCell:onClickBank()
    if self:checkIsUnLockBuild() then
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
        BankController:getInstance():openBankView(self.state)
    else
        CCCommonUtilsForLua:call("flyHint","","",getLang("4249987"))
    end
end

return FestivalActivitiesBankCell