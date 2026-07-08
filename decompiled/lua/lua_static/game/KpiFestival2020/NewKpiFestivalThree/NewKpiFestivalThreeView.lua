-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 主页面

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019View")
local NewKpiFestivalThreeView = class("NewKpiFestivalThreeView", superClass)

function NewKpiFestivalThreeView:onEnter()
	UIComponent:call("showPopupView", 1)
	local ld = self:getMgrIns():getLocalData()
	self.ui.m_titleTxt:setString(getLang(ld and ld.dialog1 or "350641"))
    -- UIComponent:call("showPopupView", 4)
    -- local nameStr = getLang(ld and ld.dialog1 or "350641")
    -- self:setTitleName(nameStr)
end

function NewKpiFestivalThreeView:checkThreeOpen()
	return self:getMgrIns():_isIconOpen() and not self:getMgrIns():tiemNotOpen()
end

function NewKpiFestivalThreeView:getContentRoottNames(  )
	return {
		"game.activity.BlackFriday2019.BlackFriday2019Hot",
		"game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeLibao",
		"game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeShop",
		"game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeNafu",
	}
end

function NewKpiFestivalThreeView:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance()
	return self.m_mgrIns
end

function NewKpiFestivalThreeView:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end

end

function NewKpiFestivalThreeView:logEntry(  )
	local mgrIns = self:getMgrIns():getShopMgrIns()
	local tf = mgrIns:getOneTimeFlag()
	if tf and (not tf:getFlag() and tf:canSetOneDayFlagTrue()) then
		tf:setFlag(true)
		local actId = self:getMgrIns():getActId()
		LogController:postEventLog("LogActivityEntrance", {actId = actId, pos = 'shop' , TIME = getTimeStamp()})
	end
end

return NewKpiFestivalThreeView