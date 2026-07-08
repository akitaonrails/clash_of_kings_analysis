-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-26 14:10:46
local BlackFriday2019View = class("BlackFriday2019View", PopupBaseView)

function BlackFriday2019View:ctor()
    

	local size = GlobalDataCtr.getContentSizeByCokPayment(self)
	local path = "game.activity.BlackFriday2019.BlackFriday2019View_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,self,3,size,66,"m_RootNode")
    
	
   -- Drequire("game.activity. BlackFriday2019.BlackFriday2019View_ui"):create(self, 3)
    self:initView()
end

function BlackFriday2019View:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("350428"))
end

function BlackFriday2019View:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function BlackFriday2019View:onExit()
  
end

function BlackFriday2019View:onCleanup()
	if self.m_contentRoots[self.m_shopTabIndex] then
		self.m_contentRoots[self.m_shopTabIndex]:onCleanup()
	end

	self.m_mgrIns:getHotMgrIns():getTimeEndEvent():remove(self.onRoundTimeEnd,self)
end

function BlackFriday2019View:getSwitchIndex(  )
	self.m_mgrIns = self.m_mgrIns or require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance()
	return self.m_mgrIns:getSwitchIndex()
end

function BlackFriday2019View:getMgrIns(  )
	self.m_mgrIns = self.m_mgrIns or require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance()
	return self.m_mgrIns
end

function BlackFriday2019View:checkThreeOpen()
	return self:getMgrIns():_isIconOpen()
end

function BlackFriday2019View:initView()
	self:getMgrIns()
	local old_three_open = self:checkThreeOpen()
	if old_three_open then
		self.m_mgrIns:getBasinMgrIns():requestBowlInfo()
	end

	CCLoadSprite:call("loadDynamicResourceByName", "GoldBasin_face")

	local switchIdxConfig = self:getSwitchIndex()

	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()

	local ld,id = self:getMgrIns():getLocalData()
	local d2 = ld and ld.dialog2 or '350642'
	local d3 = ld and ld.dialog3 or '350402'
	local d4 = ld and ld.dialog4 or '350401'
	local d5 = ld and ld.dialog5 or '9800100'
	id = id or 'fe_def'

	if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
		if self:isNewView2() then
			self.m_contentNodes = { self.ui.m_content1, self.ui.m_content3, self.ui.m_content2 }
			self.m_contentDatas = {
				handler(self,self.getLibaoData),
				handler(self,self.getShopData),
				handler(self,self.getBasinData),
			}
			self.m_switchNames = { getLang(d2), getLang(d3), getLang(d4)}
			self.m_switchNamesIds = { d2, string.join( '_', id, d3), string.join( '_', id, d4)}

			self.m_libaoTabIndex = 1
			self.m_shopTabIndex = 2
		else
			self.m_contentNodes = { self.ui.m_content4 }
			self.m_contentDatas = { handler(self,self.getHotData) }
			self.m_switchNames = { getLang(d5) }
			self.m_switchNamesIds = { string.join( '_', id,d5 ) }

			self.m_libaoTabIndex = 2
			self.m_shopTabIndex = 3
		end
	else
		-- 子页的父结点
		self.m_contentNodes = {self.ui.m_content4,self.ui.m_content1,self.ui.m_content3,self.ui.m_content2}

		-- 获取子页创建的数据
		self.m_contentDatas = {
			handler(self,self.getHotData),
			handler(self,self.getLibaoData),
			handler(self,self.getShopData),
			handler(self,self.getBasinData),
		}

		self.m_switchNames = {
			getLang(d5)
		}
		-- 创建新id 红点
		self.m_switchNamesIds = {
			string.join( '_', id,d5 )
		}

		if old_three_open then
			table.append(self.m_switchNames,{getLang(d2),getLang(d3),getLang(d4)})
			table.append(self.m_switchNamesIds,{d2,string.join( '_', id,d3 ),string.join( '_', id,d4 )})
		end

		self:handleTrimHot()
	end
    
	-- local offsetY = GlobalDataCtr.setViewCokPayment(true,{
    --     offestY = 75,
    --     rootNode = self.ui.m_RootNode,
    -- },false)




	self:setSwitch()
	self.ui.m_tipBtn:setVisible(false)
	self.m_mgrIns:getHotMgrIns():getTimeEndEvent():add(self.onRoundTimeEnd,self)
	self:logEntry()
	local hotIns = self:getMgrIns():getHotMgrIns()
	if hotIns then
		hotIns:requestList()
	end


    return true
end

function BlackFriday2019View:logEntry(  )
end

function BlackFriday2019View:getContentRoottNames(  )
	return {
		"game.activity.BlackFriday2019.BlackFriday2019Hot",
		"game.activity.BlackFriday2019.BlackFriday2019Libao",
		"game.activity.BlackFriday2019.BlackFriday2019Shop",
		"game.activity.BlackFriday2019.BlackFriday2019Nafu",
	}
end

function BlackFriday2019View:handleTrimHot(  )
	if self.m_mgrIns:getHotMgrIns():isTimeEnd() then
		table.remove(self.m_contentNodes,1)
		table.remove(self.m_contentRootNames,1)
		table.remove(self.m_contentDatas,1)
		table.remove(self.m_switchNames,1)
		table.remove(self.m_switchNamesIds,1)
		self.m_libaoTabIndex = 1
		self.m_shopTabIndex = 2
	else
		self.m_libaoTabIndex = 2
		self.m_shopTabIndex = 3
	end
end

function BlackFriday2019View:onRoundTimeEnd(  )
	self:closeSelf()
end

function BlackFriday2019View:getHotData(  )
	return {}
end

function BlackFriday2019View:getLibaoData(  )
	return {}
end

function BlackFriday2019View:getBasinData(  )
	return self.m_mgrIns:getBasinMgrIns():getCurrentData()
end

function BlackFriday2019View:getShopData(  )
	return self.ui.m_content3:getContentSize()
end

function BlackFriday2019View:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,56,bw},parKey="BlackFriday2019",oneTimeFlag=self.m_switchNamesIds},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function BlackFriday2019View:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	
	self.m_curIdx = switchIdx

	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
	end

	self.ui.m_touchBtn:setVisible(switchIdx ~= self.m_libaoTabIndex)


	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then

		local size = self.m_contentNodes[switchIdx]:getContentSize()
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


return BlackFriday2019View