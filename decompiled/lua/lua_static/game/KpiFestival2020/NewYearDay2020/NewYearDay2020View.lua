-- @Author: tangwen
-- @Desc:   元旦界面
-- @Note:   None
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019View")
local NewYearDay2020View = class("NewYearDay2020View", superClass)


function NewYearDay2020View:onEnter()
	UIComponent:call("showPopupView", 1)
	local ld = self:getMgrIns():getLocalData()
	self.ui.m_titleTxt:setString(getLang(ld and ld.dialog1 or "350641"))
end

function NewYearDay2020View:getContentRoottNames(  )
	return {
		"game.activity.BlackFriday2019.BlackFriday2019Hot",
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Libao",
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Shop",
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Nafu",
	}
end

function NewYearDay2020View:checkThreeOpen()
	return self:getMgrIns():_isIconOpen() and not self:getMgrIns():tiemNotOpen()
end

function NewYearDay2020View:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance()
	return self.m_mgrIns
end

function NewYearDay2020View:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end

end

function NewYearDay2020View:logEntry(  )
	local mgrIns = self:getMgrIns():getShopMgrIns()
	local tf = mgrIns:getOneTimeFlag()
	if tf and (not tf:getFlag() and tf:canSetOneDayFlagTrue()) then
		tf:setFlag(true)
		local actId = self:getMgrIns():getActId()
		LogController:postEventLog("LogActivityEntrance", {actId = actId, pos = 'shop' , TIME = getTimeStamp()})
	end
end

return NewYearDay2020View