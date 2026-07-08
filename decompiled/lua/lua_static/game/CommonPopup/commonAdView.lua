--[[ 
    弹出显示奖励，然后自动关闭
 ]]
local commonAdView = class("commonAdView",PopupBaseView)
local LuaAdController = require("game.controller.LuaAdController").getInstance()
commonAdView.__index = commonAdView



function commonAdView:create(ad_type)  -- ad_type：广告类型
    local view = commonAdView.new()
    Drequire("game.CommonPopup.commonAdView_ui"):create(view)
    if view:initView(ad_type) then
        return view
    end
end

function commonAdView:initView(ad_type)
    self.ui.m_labelTime:setString(getLang("3200147", second))
    self.ui.m_labelRwd:setString(getLang(TXT_TYPE1[ad_type]))
    self.second = 2  -- 倒计时两秒后弹窗关闭
    self.ad_type = ad_type
    return true
end

function commonAdView:onEnter()
    self:scheduleUpdate()
end

function commonAdView:onExit()
    self:unscheduleUpdate()
end


function commonAdView:scheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:onTimer(dt) end, 1, false)
end

function commonAdView:unscheduleUpdate()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function commonAdView:onTimer(dt)
	if self.second >= 0 then
        self.ui.m_labelTime:setString(getLang("3200147", self.second))   
        self.second = self.second - 1
    else
        self:unscheduleUpdate()
        self:call("closeSelf")
        LuaAdController:playVideo(self.ad_type)
    end
end

-- 点击关闭
function commonAdView:onClickBtnClose()
    self:call("closeSelf")
end

return commonAdView