-- @Author: tangwen
-- @Desc:   元旦界面
-- @Note:   None
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019View")
local NewYearDay2020ViewNew2 = class("NewYearDay2020ViewNew2", superClass)


function NewYearDay2020ViewNew2:onEnter()
	
	local ld = self:getMgrIns():getLocalData()
	self.ui.m_titleTxt:setString(getLang(ld and ld.dialog1 or "350641"))
   
	 if not GlobalDataCtr.isOpenCokPayment()  then
    --   -- self.ui.tittleNode:setVisible(false)
	    self:setTitleName(getLang("350402"))
	    self.ui.m_titleTxt:setString(getLang("350402"))
		UIComponent:call("showPopupView", 4)
	 else 
	 	--self.ui.tittleNode:setVisible(true)
		 UIComponent:call("showPopupView", 1)
     end
	
end

function NewYearDay2020ViewNew2:getContentRoottNames(  )
	return {
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Libao",
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Shop",
		"game.KpiFestival2020.NewYearDay2020.NewYearDay2020Nafu",
	}
end

function NewYearDay2020ViewNew2:checkThreeOpen()
	return self:getMgrIns():_isIconOpen() and not self:getMgrIns():tiemNotOpen()
end

function NewYearDay2020ViewNew2:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance()
	return self.m_mgrIns
end

function NewYearDay2020ViewNew2:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end

end

function NewYearDay2020ViewNew2:logEntry(  )
	local mgrIns = self:getMgrIns():getShopMgrIns()
	local tf = mgrIns:getOneTimeFlag()
	if tf and (not tf:getFlag() and tf:canSetOneDayFlagTrue()) then
		tf:setFlag(true)
		local actId = self:getMgrIns():getActId()
		LogController:postEventLog("LogActivityEntrance", {actId = actId, pos = 'shop' , TIME = getTimeStamp()})
	end
end

function NewYearDay2020ViewNew2:isNewView2()
	return true
end

return NewYearDay2020ViewNew2