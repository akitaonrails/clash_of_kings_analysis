-- @Author:fenghaibin 
-- @Date: 2022-07-11
-- @Description: 新龙背包商店view

local DragonBagShopView = class("DragonBagShopView", cc.Layer)

local PAGE_NUM = 3
function DragonBagShopView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonBagShopView.ccbi",0,viewSize,true,
    {"onCloseButtonClick"})
	self:initView()
end

function DragonBagShopView:initView()
	self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redCommond = self.shopMgr:getRedCommod()
    self.redQuery = self.shopMgr:getRedQuery()
	gNotifierCenter:listen(self.shopMgr:getRedChangeEvent(), self.refreshRedDot, self)
    -- 子页的父结点
	self.m_contentNodes = {self.ui.m_listNode1,self.ui.m_listNode2,self.ui.m_listNode3}
	-- 子页实例
	self.m_contentRoots = {}
    self.m_switchNames = { getLang('52512380'), getLang('52512381'), getLang('52512382')}

	
    -- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getPage1Data),
		handler(self,self.getPage2Data),
		handler(self,self.getPage3Data),
	}
	if self:isNostalgicDragon() then
		self.m_switchNames = { getLang('52512380')}
		self.m_contentNodes = {self.ui.m_listNode1}
		self.m_contentDatas = {
			handler(self,self.getPage1Data),

		}
		local poy = self.ui.m_listNode1:getPositionY()
		self.ui.m_listNode1:setPositionY(poy + 70)
	end 

    self:setSwitch()
    --134:龙背包商店
    self.shopCtl = Drequire("game.shop.ShopMallController").new(134)
	return true
end


function DragonBagShopView:isNostalgicDragon()
    return CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon')
end 

function DragonBagShopView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = 640
		local bw = sw / #names
		local btnBinds = {nil, nil, "DragonItem_INF_3"}
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names, btnBinds=btnBinds,
			size_cfg={sw,67,bw},fc_cfg={cc.c3b(236, 220, 170),20},parKey="DragonBagShopViewSwitch",isRedView = not self:isNostalgicDragon()},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        touchGroup:highLight(1)

		if self:isNostalgicDragon() then 
			self.m_touchGroup:setVisible(false)
		end 
	end
end

function DragonBagShopView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire("game.NewDragon.DragonBag.DragonBagShopLayer"):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end

function DragonBagShopView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_dragon_bag_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    self.shopCtl:getSellItem()
end

function DragonBagShopView:onExit()
    unregisterScriptObserver(self, "on_dragon_bag_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
end

function DragonBagShopView:refreshView(data)
    self.m_data = data
    local switchIdx = self.m_curIdx
    local t_data = self.m_contentDatas[switchIdx]()
    self.m_contentRoots[switchIdx]:refreshView(t_data)
end

function DragonBagShopView:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
	self.redCommond:parseShopRedData(shopTbl)
    self:refreshView(shopTbl)
end

function DragonBagShopView:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
        self.shopCtl:buyShopItem(shopId, count)
    end
end

function DragonBagShopView:getPage1Data(  )
	local v_sz = self.ui.m_listNode1:getContentSize()
    local tmp_data = not self.m_data and {} or table.findAll(self.m_data, function(cur)
        return cur.m_info.page == '0'
    end)
	return {data = tmp_data, viewSize = v_sz}
end

function DragonBagShopView:getPage2Data(  )
	local v_sz = self.ui.m_listNode2:getContentSize()
    local tmp_data = not self.m_data and {} or table.findAll(self.m_data, function(cur)
        return cur.m_info.page == '1'
    end)
	return {data = tmp_data, viewSize = v_sz}
end

function DragonBagShopView:getPage3Data(  )
	local v_sz = self.ui.m_listNode3:getContentSize()
    local tmp_data = not self.m_data and {} or table.findAll(self.m_data, function(cur)
        return cur.m_info.page == '2'
    end)
	return {data = tmp_data, viewSize = v_sz}
end

function DragonBagShopView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function DragonBagShopView:refreshRedDot()
	self.redDotTbl = self.redDotTbl or {}
	for page = 0, PAGE_NUM-1 do
		local showRedDot = self.redQuery:checkHaveRedDots(tostring(page))
		local redDot = self.redDotTbl and self.redDotTbl[page] or nil
		if redDot then
			redDot:setVisible(showRedDot)
			if  self:isNostalgicDragon() then 
				redDot:setVisible(false)
			end 
		elseif showRedDot and not redDot then
			if not self:isNostalgicDragon() then 
				redDot = utils.getExtendClass("redDot"):create()
				redDot:setPosition(cc.p(-120 + page * 212, 25))
				self.ui.m_switchroot:addChild(redDot)
				self.redDotTbl[page] = redDot
			end 
			
		end

		local pageContent = self.m_contentRoots[page+1]
		if pageContent then
			local t_data = self.m_contentDatas[page+1]()
			pageContent:refreshView(t_data)
		end
	end
end

return DragonBagShopView