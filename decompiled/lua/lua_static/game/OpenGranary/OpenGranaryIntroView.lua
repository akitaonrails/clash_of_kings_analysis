--[[
    OpenGranaryIntroView
    开仓放粮-说明界面
]]
local OpenGranaryController = require("game.OpenGranary.OpenGranaryController")
local OpenGranaryIntroView = class("OpenGranaryIntroView", PopupBaseView)

function OpenGranaryIntroView:create(cityIndex)
    local view = OpenGranaryIntroView.new()
    Drequire("game.OpenGranary.OpenGranaryIntroView_ui"):create(view)
    if view:initView(cityIndex) then
        return view
    end
    return false
end

function OpenGranaryIntroView:ctor()

end

function OpenGranaryIntroView:initView(cityIndex)
    self.m_cityIndex = cityIndex
    self.m_granary_info = OpenGranaryController.getInstance():getGranaryInfo(self.m_cityIndex)
    OpenGranaryController.getInstance():sendGetInfoCmd(cityIndex)

    tolua.cast(self.ui.m_progressBar, "cc.ProgressTimer")
    self.ui.m_titleLabel:setString(getLang("6910009"))      -- 6910009=说明
    self.ui.m_transportLabel:setString(getLang("6910010"))  -- 6910010=搬运资源
    self.ui.m_descLabel:setString(getLang("571503"))        -- 571503=搬运资源描述
    self.ui.m_detailLabel:setString(getLang("6910010"))     -- 6910011=详情
    self.ui.m_leftTimeLabel:setString(getLang("6910012"))   -- 6910012=剩余消失时间：
    self.ui.m_leftResource:setString(getLang("6910013"))    -- 6910013=剩余资源存量：

    return true
end

function OpenGranaryIntroView:refreshView(param_dict)
    self.m_granary_info = OpenGranaryController.getInstance():getGranaryInfo(self.m_cityIndex)
    if self.m_granary_info == nil then
        return
    end

    self.ui.m_leftRate:setString((100-self.m_granary_info.all_collect*100).."%")

    -- 资源显示顺序
    local type_order = {
        WorldResourceType.Food,
        WorldResourceType.Wood,
        WorldResourceType.Iron,
        WorldResourceType.Stone,
    }

    for index, value in ipairs(type_order) do
        local resInfo = self.m_granary_info.resInfo[value]
        self.ui["m_resIcon_"..tostring(index)]:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:call("getResourceIconByType", value)))
        self.ui["m_resLabel_"..tostring(index)]:setString(CCCommonUtilsForLua:call("getResourceNameByType", value))
        self.ui["m_curLabel_"..tostring(index)]:setString(resInfo.curCount)
        self.ui["m_maxLabel_"..tostring(index)]:setString("/"..resInfo.maxCount)
    end
end

function OpenGranaryIntroView:refreshTime(dt)
    if self.m_granary_info then
        local left_time = self.m_granary_info.endTime - getTimeStamp()
        if left_time >= 0 then
            self.ui.m_timeLabel:setString(format_time(left_time))
            self.ui.m_progressBar:setVisible(true)
            self.ui.m_progressBar:setPercentage(left_time/self.m_granary_info.duringTime*100)
        else
            self.ui.m_progressBar:setVisible(false)
            self:removeScheduler()
        end
    else
        self.ui.m_progressBar:setVisible(false)
        self:removeScheduler()
    end
end

function OpenGranaryIntroView:resetScheduler()
    self:removeScheduler()
    self:refreshTime()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:refreshTime(dt) end, 1, false)
end

function OpenGranaryIntroView:removeScheduler()
    if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function OpenGranaryIntroView:onEnter()
    registerScriptObserver(self, self.refreshView, "OpenGranary.refreshView")
    self:resetScheduler()
end

function OpenGranaryIntroView:onExit()
    unregisterScriptObserver(self, "OpenGranary.refreshView")
    self:removeScheduler()
end

function OpenGranaryIntroView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return OpenGranaryIntroView
