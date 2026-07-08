--[[ 
	英雄招募：结果类
	2021.5.11	Awen
 ]]
local HeroRecruitResultView = class("HeroRecruitResultView", function() return PopupBaseView:create() end)
local HeroRecruitController = require("game.hero.recruit.HeroRecruitController").getInstance()
local HeroRecruitResultCell = Drequire("game.hero.recruit.HeroRecruitResultCell")
local HeroRecruitResultCell100 = Drequire("game.hero.recruit.HeroRecruitResultCell100")
local HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}
function HeroRecruitResultView.create(data)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_share_face")

	local view = HeroRecruitResultView.new()
	Drequire("game.hero.recruit.HeroRecruitResultView_ui"):create(view, 0)

	view:initView(data)
	return view
end

function HeroRecruitResultView:initView(data)
	self.data = data
	self.isUpdate = false
	self.items = {}
	if data.infoDic then
		self.recruitId = data.infoDic.drawId
		self.recruitCount = data.infoDic.count
		self.config = HeroRecruitController:getConfig(self.recruitId)
	end

	self.ui.m_rootHero:setVisible(false)
	self.ui.m_rootItems:setVisible(false)
	self.ui.m_btnShare:setVisible(false)
	self.heroIndex = 0
	self.heroExistIndex = 0
     
	self.isHundredContinuous = data.isHundredContinuous and true or false
	if table.isNilOrEmpty(self.config) == false then
		if self.data.isAssist then
			self.ui.m_nodeRecruit:setVisible(false)
			self.ui.m_btnOK:setVisible(false)
			
			local size = self:showItems()
			self.ui.m_btnOK:runAction(cc.Sequence:create(
				cc.DelayTime:create(size * 0.2 + 1),
				cc.CallFunc:create(function()
					self:closeSelf()
					CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
				end)
			))
		else
			local itemName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.config.drawItem,"icon")
			itemName = string.format("%s.png", itemName)
			local itemSpr = CCLoadSprite:createSprite(itemName)
			self.ui.m_nodeUse:addChild(itemSpr)
	
			local itemSf = CCLoadSprite:call("getSF", itemName)
			self.ui.m_sprCost:setSpriteFrame(itemSf)
	
			self.ui.m_nodeUse:runAction(cc.Sequence:create(
				cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, 1.5)),
				cc.CallFunc:create(function ()
					self.ui.m_nodeUse:setVisible(false)
					self:nextAction()
				end )))
		end
	else
		self:nextAction()
	end
end

function HeroRecruitResultView:showHero(heroId, itemCount, generalListMax)
	local heroInfo = HeroManager.getHeroInfoById(heroId)
	if nil == heroInfo then
		self:nextAction()
		return
	end
	
	self.ui.m_rootHero:setVisible(true)
	-- 英雄图
	local heroNodePosY = self.ui.m_nodeHero:getPositionY()
	local viewSize = self:getContentSize()
	local height = viewSize.height - heroNodePosY
	local sprHero = HeroManager.createHeroBody(heroId, height, false)
	local sprScale = sprHero:getScale()
	sprHero:setScale(sprScale * 0.8)
	sprHero:runAction(cc.Sequence:create(
        cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, sprScale))
	))
	self.ui.m_nodeHero:removeAllChildren()
	self.ui.m_nodeHero:addChild(sprHero)

	local needShowPowerAni = true
    -- 名称
	self.ui.m_labelName:setString(getLang(tostring(heroInfo.name)))
	if itemCount then
		if atoi(generalListMax) > 0 then
			-- 683189=英雄栏位不足，已转为该招募卡*{0}。请升级英雄殿堂提高栏位上限
			self.ui.m_labelTip:setString(getLang('683189', itemCount))
		else
			-- 169954=已拥有该英雄，自动转换为该英雄的招募卡x{0}
			self.ui.m_labelTip:setString(getLang('169954', itemCount))
		end
		needShowPowerAni = false
	end

	-- 星级
	local totalcnt = heroInfo:getMaxStar()
	local totalw = 60 * (totalcnt - 1)
	local StarCell = Drequire("game.hero.NewUI.HeroStarCell")
	self.ui.m_nodeStar:removeAllChildren()
	for i = 1, totalcnt do
		local cell = StarCell.create(heroId, i)
		if cell then
			self.ui.m_nodeStar:addChild(cell)
			cell:setPositionX(-totalw * 0.5 + (i - 1) * 60)
		end
	end

	-- subtype
	local subtype = atoi(heroInfo.subtype)
	self.ui.m_nodeSubtype:removeAllChildren()
	if subtype > 0 then
		local spr = CCLoadSprite:createSprite(HERO_SUBTYPE[subtype + 1])
		self.ui.m_nodeSubtype:addChild(spr)
	end

	local heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
	if heroPowerControl:isOpenNewHeroView() and needShowPowerAni then
		local power = heroPowerControl:getHeroTotalPower(heroId)
		PowerCtrl:getInstance():showPowerAni(self, power)
	end

	self:checkCanShare()
end

--检查能否截图分享
function HeroRecruitResultView:checkCanShare()
    local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    if gameShareCtl:checkCanShareByKey("obtain_hero") then
		self.ui.m_btnShare:setVisible(true)
	end
end


function HeroRecruitResultView:showItems10()
	-- body
	self.ui.m_rootHero:setVisible(false)
	self.ui.m_rootItems:setVisible(true)

	local items = {}
	for i,v in ipairs(self.data.heros or {}) do
		table.insert(items, HeroRecruitResultCell.create({heroId = v.id}))
	end
	for i,v in ipairs(self.data.existHeros or {}) do
		table.insert(items, HeroRecruitResultCell.create({heroId = v.heroId}))
	end
	for i,v in ipairs(self.data.items or {}) do
		table.insert(items, HeroRecruitResultCell.create(v))
	end

	local size = #items
	for i,v in ipairs(items or {}) do
		local index = i - 1
		local x = math.floor(index % 3) * 165
		local y = math.floor(index / 3) * -150
		v:setPosition(ccp(x, y))
		v:showAnim(size, index)
		self.ui.m_nodeItems:addChild(v)
	end

	if size == 1 then
		self.ui.m_nodeItems:setPosition(ccp(0, 0))
	end

	self.costCount = math.max(0, self.recruitCount - atoi(self.config.curFree)) 
    if self.costCount == 0 then
        self.ui.m_labelCost:setVisible(false)
        self.ui.m_sprCost:setVisible(false)
        self.ui.m_labelFree:setVisible(true)
    else
        self.ui.m_labelCost:setVisible(true)
        self.ui.m_sprCost:setVisible(true)
        self.ui.m_labelFree:setVisible(false)
        self.ui.m_labelCost:setString(tostring(self.costCount))
    end

	return size
end


function HeroRecruitResultView:showItems()

	if self.isHundredContinuous then
		-- body
		self.ui.m_rootHero:setVisible(false)
	    self.ui.m_rootItems:setVisible(true)
        self:updateItemsData()
		self:updateHelpTable()

		self.costCount = math.max(0, self.recruitCount - atoi(self.config.curFree)) 
		if self.costCount == 0 then
			self.ui.m_labelCost:setVisible(false)
			self.ui.m_sprCost:setVisible(false)
			self.ui.m_labelFree:setVisible(true)
		else
			self.ui.m_labelCost:setVisible(true)
			self.ui.m_sprCost:setVisible(true)
			self.ui.m_labelFree:setVisible(false)
			self.ui.m_labelCost:setString(tostring(self.costCount))
		end
		-- self.ui.m_nodeItems:setVisible(false)
		-- self.ui.m_pLayerItem:setVisible(true)
		return  #self.items 
	else 
		self.ui.m_nodeItems:setVisible(true)
		self.ui.m_pLayerItem:setVisible(false)
		return self:showItems10()
	end 
	
end

function HeroRecruitResultView:nextAction()
	if self.data.heros then
		if self.heroIndex < #self.data.heros then
			self.heroIndex = self.heroIndex + 1
			self:showHero(self.data.heros[self.heroIndex].id)
			return
		end
	end
	if self.data.existHeros then
		if self.heroExistIndex < #self.data.existHeros then
			self.heroExistIndex = self.heroExistIndex + 1
			local data = self.data.existHeros[self.heroExistIndex]
			if data then
				self:showHero(data.heroId, data.count, data.generalListMax)
			end
			return
		end
	end

	if self.data.items then
		self:showItems()
		return
	end

	self:closeSelf()
end

function HeroRecruitResultView:onClickBtnHeroOK(  )
	self:nextAction()
end

function HeroRecruitResultView:onClickShareBtn()
	self.ui.m_btnShare:setEnabled(false)
	performWithDelay(self.ui.m_btnShare, function() self.ui.m_btnShare:setEnabled(true) end, 1)
	local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    gameShareCtl:recordSceneWithKey("obtain_hero")
end

function HeroRecruitResultView:onClickBtnRecruit()
	self:closeSelf()
	local itemInfo = ToolController:call("getToolInfoByIdForLua",atoi(self.config.drawItem))
    local itemCount = itemInfo and itemInfo:call("getCNT") or 0
	if itemCount + atoi(self.config.curFree) < self.recruitCount then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.config.drawItem)
		if view then
			PopupViewController:addPopupView(view)
        else
            LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
        end
        return
    end
	LogController:postEventLog("HeroRecruit", {TIME=getWorldTime(),MainId= self.config.data.id,Count = self.recruitCount })
    require("game.hero.recruit.HeroRecruitController").getInstance():reqRecruit({drawId = self.recruitId, count = self.recruitCount},self.isHundredContinuous)
end

function HeroRecruitResultView:onClickBtnClose()
	self:closeSelf()
end

-- 获取引导结点
function HeroRecruitResultView:getGuideNode( key )
	if "LUA_luckdrawHero_ok" == key then
		return self.ui.m_nodeGuide
	end
end

------------

function HeroRecruitResultView:getHeroViewLevel(color)
	-- body
	
-- 英雄：012345，白橙绿蓝紫金
-- 道具：012345，白绿蓝紫橙金
			if color == 1 then     return  4  -- colorName = 'cheng'
			elseif color == 2 then return  1  --colorName = 'lv'
			elseif color == 3 then return  2  --colorName = 'lan'
			elseif color == 4 then return  3  --colorName = 'zi'
			elseif color == 5 then return  5  --colorName = 'huang'
			else
				return 0
			end
end
function HeroRecruitResultView:updateItemsData()

	if self.isUpdate then  return  end 
	self.isUpdate = true 
	self.items = {}
	local  _heros = {}
	local  _existHeros = {} 
	local  _items = {}

	for i,v in pairs(self.data.heros or {}) do
        
		local heroInfo = HeroManager.getHeroInfoById(v.id)
	    
		local data = {}
		data.viewLevel = 0
		data.viewType = 300
	    data.heroId = v.id
		if heroInfo then
			local color = atoi(heroInfo.type)
			data.viewLevel = tonumber(self:getHeroViewLevel(color)) 
		end 
		table.insert(self.items,data)
	end

	for i,v in pairs(self.data.existHeros or {}) do
		--local heroInfo = HeroManager.getHeroInfoById(v.id)
        

		if not _items[v.itemId] then
			-- body
			_items[v.itemId] =  {}
			_items[v.itemId].itemId = v.itemId
			_items[v.itemId].count = tonumber(v.count)
		else 
			_items[v.itemId].count  =  tonumber(_items[v.itemId].count) + tonumber(v.count)
		end

	end

	for i,v in pairs(self.data.items or {}) do  --物品剔除

		if not _items[v.itemId] then
			-- body
			_items[v.itemId] =  {}
			_items[v.itemId] = v
		else 
			_items[v.itemId].count  =  tonumber(_items[v.itemId].count) + tonumber(v.count)
		end
	end
    
	for  k,v in pairs(_items)  do
		-- body
		local itemColor = CCCommonUtilsForLua:getPropById(v.itemId, "color")

		local color = math.min(math.max(atoi(itemColor) , 0) , 5)
		v.viewLevel = tonumber(color) 
		v.viewType = 100
		
		table.insert(self.items,v)
	end
    
	-- table.sort(self.items,function (a,b)

	-- 	 if a.viewLevel > b.viewLevel then
	-- 		-- body
	-- 		 return true
	-- 	 end

	-- 	 if a.viewType > b.viewType then
	-- 		-- body
	-- 		 return true
	-- 	 end

	-- 	 return false
	-- end)
	self.isUpdate = false
end

function HeroRecruitResultView:updateHelpTable()
	-- body
    
	if self.m_tableView then
		-- body
		self.m_tableView:reloadData()
		return 
	end
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_pLayerItem:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
	self.m_tableView:setAnchorPoint(cc.p(0.5,1))
	self.m_tableView:setPosition(cc.p(-size.width/2,-size.height))
    self.ui.m_pNodeTable:addChild(self.m_tableView)
end


function HeroRecruitResultView:numberOfCellsInTableView()
    return math.ceil(#self.items/3)
end

function HeroRecruitResultView:numberOfGridsInCell()
    return 3
end

function HeroRecruitResultView:gridSizeForTable()
    return 175, 150
end


function HeroRecruitResultView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.items then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.items[luaIdx]

    if not cell then 
        cell = HeroRecruitResultCell100.create(itemData)
	else 
          
      cell:refreshCell(itemData)
    end

	return cell
end


return HeroRecruitResultView