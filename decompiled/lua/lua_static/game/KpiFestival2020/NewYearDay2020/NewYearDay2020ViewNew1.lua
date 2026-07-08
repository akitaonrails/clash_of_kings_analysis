-- @Author: Shadowe
-- @Desc:   全城抢购界面
-- @Note:   None

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019View")
local NewYearDay2020ViewNew1 = class("NewYearDay2020ViewNew1", superClass)


function NewYearDay2020ViewNew1:initView()
	superClass.initView(self)
	GlobalDataCtr.setViewCokPaymentNoConsize(true)
end


function NewYearDay2020ViewNew1:onEnter()
	UIComponent:call("showPopupView", 1)
	local ld = self:getMgrIns():getLocalData()
	self.ui.m_titleTxt:setString(getLang("9800100"))

	 
	self.m_touchGroup:setVisible( not GlobalDataCtr.isOpenCokPayment() )
	--self:setTitleName(getLang(ld and ld.dialog1 or "350641"))
end

function NewYearDay2020ViewNew1:getContentRoottNames(  )
	return {
		"game.activity.BlackFriday2019.BlackFriday2019Hot",
	}
end

function NewYearDay2020ViewNew1:checkThreeOpen()
	-- return self:getMgrIns():_isIconOpen() and not self:getMgrIns():tiemNotOpen()
	return false
end

function NewYearDay2020ViewNew1:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance()
	return self.m_mgrIns
end

function NewYearDay2020ViewNew1:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end
	GlobalDataCtr.setViewCokPaymentNoConsize(false)
end

function NewYearDay2020ViewNew1:logEntry(  )
	local mgrIns = self:getMgrIns():getShopMgrIns()
	local tf = mgrIns:getOneTimeFlag()
	if tf and (not tf:getFlag() and tf:canSetOneDayFlagTrue()) then
		tf:setFlag(true)
		local actId = self:getMgrIns():getActId()
		LogController:postEventLog("LogActivityEntrance", {actId = actId, pos = 'shop' , TIME = getTimeStamp()})
	end
end

function NewYearDay2020ViewNew1:isNewView2()
	return false
end

return NewYearDay2020ViewNew1