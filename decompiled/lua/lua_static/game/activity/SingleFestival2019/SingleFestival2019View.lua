-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-09 14:57:42
local SingleFestival2019View = class("SingleFestival2019View", PopupBaseView)

function SingleFestival2019View:create()
    local view = SingleFestival2019View.new()
    Drequire("game.activity.SingleFestival2019.SingleFestival2019View_ui"):create(view, 0)
    if view:initView() then return view end
end

function SingleFestival2019View:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("350399"))
end

function SingleFestival2019View:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function SingleFestival2019View:onExit()
  
end

function SingleFestival2019View:onCleanup()
	if self.m_contentRoots[3] then
		self.m_contentRoots[3]:onCleanup()
	end
end

function SingleFestival2019View:getSwitchIndex(  )
	self.m_mgrIns = self.m_mgrIns or require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance()
	return self.m_mgrIns:getSwitchIndex()
end

function SingleFestival2019View:initView()
	self.m_mgrIns = require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance()
	self.m_mgrIns:getBasinMgrIns():requestBowlInfo()

	CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")

	local switchIdxConfig = self:getSwitchIndex()

	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2,self.ui.m_content3}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = {
		"game.activity.SingleFestival2019.SingleFestival2019Libao",
		"game.activity.SingleFestival2019.SingleFestival2019Nafu",
		"game.activity.SingleFestival2019.SingleFestival2019Shop"
	}
	-- 获取子页创建的数据
	self.m_contentDatas = {
		handler(self,self.getLibaoData),
		handler(self,self.getBasinData),
		handler(self,self.getShopData),
	}
	self:setSwitch()

	self.ui.m_tipBtn:setVisible(false)
    return true
end

function SingleFestival2019View:getLibaoData(  )
	return {}
end

function SingleFestival2019View:getBasinData(  )
	return self.m_mgrIns:getBasinMgrIns():getCurrentData()
end

function SingleFestival2019View:getShopData(  )
	return self.ui.m_content3:getContentSize()
end

function SingleFestival2019View:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = {getLang("350400"),getLang("350401"),getLang("350402")}
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,size_cfg={sw,56,bw}},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function SingleFestival2019View:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	
	self.m_curIdx = switchIdx

	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
	end

	self.ui.m_touchBtn:setVisible(switchIdx ~= 1)

	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)

		-- if switchIdx == 2 then
		-- 	local winSize = use_data.viewSize
		-- 	content_node:setPosition(cc.p(0, winSize.height - content_node:getContentSize().height))
		-- end
	end
end


return SingleFestival2019View