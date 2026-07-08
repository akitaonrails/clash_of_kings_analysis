-- @Author:fenghaibin 
-- @Date: 2021-08-26
-- @Description: 免费装扮自定义活动 主页面

local SkinScaleFreeView = class("SkinScaleFreeView", PopupBaseView)

function SkinScaleFreeView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScaleFreeView.ccbi",0,nil,true,
    {"onClickClose","onClickGo"})
	self:initView()
end

function SkinScaleFreeView:initView()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():reqData()
    self:initStaticTxt()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function SkinScaleFreeView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_headTxt,getLang('9461692') },
        {self.ui.m_desHeadTxt,getLang('9461694') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
		{self.ui.m_goBtn,"9461696"}, --9461696=点击参与
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

    local strValue = getLang("9461695")
    local ts = cc.size(440,430)
    local tcolor = cc.c3b(147,147,147)
    local fs = 22
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_msgBaseNode:addChild(resLabel)
    resLabel:setPosition(cc.p(0,-80))
    -- self.ui.m_msglabel:setString(getLang("9461695"))
end

function SkinScaleFreeView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self:updateTimer()
end

function SkinScaleFreeView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance()
    end
    return self.m_mgrIns
end

function SkinScaleFreeView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SkinScaleFreeView:onEnter()
    local id = self:getMgrIns():getActId()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", id, "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461691"   --9461691=装扮自定义
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
end

function SkinScaleFreeView:onExit()
end

function SkinScaleFreeView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end

    local endAtTime = atoi(self:getMgrIns():getCurDataMem('fpe')) / 1000
    self.timerId = XEvtTimer:createCounterTimer(endAtTime, function(last)
        -- 9461693=限时免费剩余时间：
        local strTmp = getLang("9461693") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
                self:onClickClose()
                self:getMgrIns():showView()
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            local strShow = table.concat({strTmp, format_time(last)})
            self.ui.m_timeActTxt:setString(strShow)
        end
    end)
end

function SkinScaleFreeView:onClickClose()
    -- self.__close_by_btn__ = true
    PopupViewController:call("removePopupView", self)
end

function SkinScaleFreeView:onClickGo()
    LogController:sendBiEvent("SkinScaleFreeGo")
    require('game.skinScale.SkinScaleMgr').getInstance():OpenView()
    self:onClickClose()
end

return SkinScaleFreeView