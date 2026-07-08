-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 19:07:33
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019View")
local Double12_2019View = class("Double12_2019View", superClass)


function Double12_2019View:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("350445"))
end

function Double12_2019View:initView()
	self:getMgrIns()
	self.m_mgrIns:getBasinMgrIns():requestBowlInfo()

	CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")

	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content3,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = {
		"game.activity.Double12_2019.Double12_2019Libao",
		"game.activity.Double12_2019.Double12_2019Shop",
		"game.activity.Double12_2019.Double12_2019Nafu",
	}
	-- 获取子页创建的数据
	self.m_contentDatas = {
		handler(self,self.getLibaoData),
		handler(self,self.getShopData),
		handler(self,self.getBasinData),
	}

	self.m_switchNames = {
		getLang("350446"),getLang("350402"),getLang("350401")
	}
	self.m_switchNamesIds = {
		"350446","350449","350451"
	}

	self.m_libaoTabIndex = 1
	self.m_shopTabIndex = 2

	self:setSwitch()

	self.ui.m_tipBtn:setVisible(false)

    return true
end

function Double12_2019View:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.activity.Double12_2019.Double12_2019Mgr").getInstance()
	return self.m_mgrIns
end

function Double12_2019View:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end

end

return Double12_2019View