--[[ 
	英雄经验
 ]]
HeroUseItemView = class("HeroUseItemView", function()
        return PopupBaseView:create()
    end
)
HeroUseItemView.__index = HeroUseItemView

local HeroManager = require("game.hero.HeroManager")
local ToolNumSelectView = require("game.CommonPopup.ToolNumSelectView")

local HeroUseItemCellSize = CCSize(610, 145)
local HeroUseItemCellHDSize = CCSize(1476, 290)
local cellName = ""
------------------------------------------ HeroUseItemCell Start --------------------------------------------
local HeroUseItemCell = class("HeroUseItemCell", function()
    return CCTableViewCell:new()
end)

function HeroUseItemCell:create(param)
    --初始化界面
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroUseItemCell.ccbi"
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/HeroUseItemCell.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroUseItemCell loadccb error")
		return nil
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)
  	self.m_itemType = param.itemType
	self.m_heroId = param.heroId
	self.m_needExp = param.needExp
	self.jump = param.jump
	self:refresh(param)
    return self
end

function HeroUseItemCell:refresh(param)
	self.m_itemId = param.itemId
	if self.m_itemType == HeroUseItemType.HeroExp then
		local toolInfo = ToolController:call("getToolInfoForLua", self.m_itemId)
		if toolInfo then
			local count = toolInfo:call("getCNT")
			self.m_count = count
			self.m_numLabel:setString(tostring(count))
			local name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
			self.m_nameLabel:setString(name)
			local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "description")
			self.m_desLabel:setString(getLang(desc))
			local icon = CCCommonUtilsForLua:call("getIcon", tostring(self.m_itemId))
			self.m_picNode:removeAllChildren()
			local spr = CCCommonUtilsForLua:call("createGoodsIcon", self.m_itemId, self.m_picNode, CCSize(80, 80))
			self.m_needNum = count
			local addExp = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "para"))
			if addExp then
				local needNum = math.ceil(self.m_needExp / addExp)
				if needNum < count then
					self.m_needNum = needNum
				end
			end
		end
		
		
		self.m_buyNode:setVisible(false)
		self.m_des2Label:setVisible(false)

		if self.m_count and  tonumber(self.m_count) > 0 then
			-- body
			CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("102137"))
			self:updateButtonSpriteFrame(tonumber(self.m_count))
		else 
            
			if  param.jump then
				-- body
				CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("683890"))
				self:updateButtonSpriteFrame(tonumber(self.m_count))
			end
		end 
		
	end
end

function HeroUseItemCell:onClickUseBtn()
	if self.m_itemType == HeroUseItemType.HeroExp then
		local toolInfo = ToolController:call("getToolInfoForLua", self.m_itemId)
		if toolInfo == nil then
			MyPrint("HeroUseItemView getToolInfo fail with itemId "..tostring(self.m_itemId))
		else 
             local count =  toolInfo:call("getCNT")
			if self.jump and count <=0  then
				-- body
					--处理跳转掉落ui
			   local  itemId =  tonumber(toolInfo:getProperty("itemId"))
	            view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	            PopupViewController:call("addPopupView", view)
			else 
				cellName = toolInfo:getProperty("para2")
				local selectView = ToolNumSelectView:create(self.m_itemId, self.m_needNum, self.m_heroId, HeroUseItemType.HeroExp)
				PopupViewController:addPopupView(selectView)
			end
			
		end
	end
end

function HeroUseItemCell:updateButtonSpriteFrame(count)
	-- body
	if count > 0 then
		-- bod
		local  sprite =CCLoadSprite:call('getSF', 'btn_yellow.png')
		if sprite then
			-- body
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateNormal)
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateHighlighted)
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateDisabled)
		end
    else 
		local  sprite =CCLoadSprite:call('getSF', 'btn_green3.png')
		if sprite then
			-- body
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateNormal)
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateHighlighted)
			self.m_useBtn:setBackgroundSpriteFrameForState(sprite, CCControlStateDisabled)
		end
	end
end

function HeroUseItemCell:onClickBuyBtn()
end

function HeroUseItemCell:getBtnUse()
	return self.m_useBtn
end
------------------------------------------ HeroUseItemCell End --------------------------------------------

------------------------------------------ HeroUseItemView Start --------------------------------------------
function HeroUseItemView:create(itemType, heroId)
	local view = HeroUseItemView.new()
    Drequire("game.hero.HeroUseItemView_ui"):create(view, 0)
	self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
    view:initView(itemType, heroId)
    return view  
end

function HeroUseItemView:initView(itemType, heroId)
	if self:init(true, 0) == false then
    	return false
	end

	self:setHDPanelFlag(true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")

  	self.m_itemType = itemType
  	self.m_heroId = heroId

	self.staffData = CCCommonUtilsForLua:getGroupByKey("staff_get")

  
	 -- local staffGetMethodData = CCCommonUtilsForLua:getGroupByKey("staff_get_method")
	

    self:refreshView()
end

function HeroUseItemView:isJump(itemId)
	-- body
	for k,v in pairs(self.staffData) do
        if v.item_id == nil then 
            dump(v,"nil id tempData")
        end
        if v.item_id ~= nil and string.find(v.item_id, itemId) ~= nil then
    		return true
    	end
  	end

	return false 
end



function HeroUseItemView:refreshView()
	local heroTable = HeroManager.getHeroInfo()
	if heroTable == nil then
		return
	end

	if heroTable[self.m_heroId] == nil then
		return
	end

	self.heroInfo = heroTable[self.m_heroId]
	if not self.heroInfo.level then
		return
	end
	self.m_heroLevel = self.heroInfo.level
	self.ui.m_nameLabel:setString(getLang("169628",self.heroInfo.level))--等级{0}

	if self.heroPowerControl:isOpenNewHeroView() then
		self.m_oldLevel = self.heroInfo.level
		self.m_oldPower = self.heroPowerControl:getHeroLevelPower(tostring(self.heroInfo.level))
	else
		self.m_oldLevel = self.heroInfo.level
		self.m_oldPower = 0
	end

 	--进度条
 	self.m_heroJindutiaoMax = 1000
    local heroLevelTable = {}
    heroLevelTable = CCCommonUtilsForLua:getGroupByKey("general_level")
    self.m_heroLevelTable = heroLevelTable
    local keyStr = "exp"
    if self.heroInfo.type == "0" then
        keyStr = "exp1"
    end
    for k,v in pairs(heroLevelTable) do
        if v.level == tostring(self.heroInfo.level) then
            self.m_heroJindutiaoMax = v[keyStr]
        end
    end

    if not self.heroInfo.exp then
    	return
    end
    self.m_heroExp = self.heroInfo.exp
 	local expScalex = self.heroInfo.exp / self.m_heroJindutiaoMax
 	expScalex = math.min(1,expScalex)
 	self.ui.m_bar:setScaleX(expScalex)
 	self.ui.m_timeLabel:setString(self.heroInfo.exp.."/"..self.m_heroJindutiaoMax)

	local goodsData = {}
	if self.m_itemType == HeroUseItemType.HeroExp then
		local typeTools =  ToolController:call("getInstance"):getProperty("m_typeTools")

		
		local toolTable = typeTools[3] or {}

		
		for i,v in ipairs(toolTable) do
			local toolInfo = ToolController:call("getToolInfoForLua", tonumber(v))

			
			if toolInfo then
				local count = toolInfo:call("getCNT")
				local toolType = toolInfo:getProperty("type")
				local toolType2 = toolInfo:getProperty("type2")
				local canUseLord = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_heroId), "lord_exp"))
				local para = tonumber(toolInfo:getProperty("para2")) or 0
				local para3 = tostring(toolInfo:getProperty("para3")) or ""
				local  itemId =  tonumber(toolInfo:getProperty("itemId"))
                 
				
				
				local special = 0
				if para3 ~= "" then
					special = 1
				end

				local isJump  = self:isJump(itemId)
				
				-- if isJump then
				-- 	-- body
				-- 	self:updateButtonSpriteFrame(tonumber(count))
				-- end
				
				if tonumber(toolType2) == 14  and (isJump or tonumber(count)>0) then
					if canUseLord == 1 then
						if para3 == "" or para3 == "all" or string.find(para3, tostring(self.m_heroId)) ~= nil then
							table.insert(goodsData, {itemId = tonumber(v), para = para, order = special ,jump = isJump,count = count})
						end
					elseif canUseLord == 0 then
						if para3 == "all" or string.find(para3, tostring(self.m_heroId)) ~= nil then
							table.insert(goodsData, {itemId = tonumber(v), para = para, order = special,jump = isJump,count = count})
						end
					end
				end
			end
		end
	end
	self.m_data = goodsData

	
	local function sort(a,b)

		if (a.count > 0 and b.count  > 0) or   (a.count <= 0 and b.count <= 0) then 
			-- body
			if a.order == b.order then
				return a.para > b.para
			else
				return a.order > b.order
			end
		else 
			return a.count > b.count
		end
		
  	end
  	table.sort( self.m_data, sort )
	self:setTableViewData()
end


function HeroUseItemView:setTableViewData()

  	if self.m_itemType == HeroUseItemType.HeroExp then
  		-- 英雄经验，则计算英雄需要的最大经验
  		local heroType = HeroManager.getHeroType(self.m_heroId)
		local curLevel = self.heroInfo.level
		local curExp = self.heroInfo.exp
		local levelData = {}
		for id, data in pairs(self.m_heroLevelTable) do
			levelData[tonumber(data.level)] = data
		end
		-- local maxLevel = tonumber(self.heroInfo.max_level) or 1
		local maxLevel = self.heroInfo:getNextBreach()
		local key = "exp"
		if heroType == 0 then
			key = "exp1"
		end
		local needExp = 0 - curExp
		for i = curLevel, maxLevel-1 do
			needExp = needExp + levelData[i][key]
		end
		self.m_needExp = needExp
  	end

	if self._tableviewList then
		self._tableviewList:removeFromParent()
		self._tableviewList = nil
	end

	local listViewSize = self.ui.m_infoList:getContentSize()
	local cellSize = HeroUseItemCellSize
	if self.m_bIsPad then
		cellSize = HeroUseItemCellHDSize
	end

	local function createFunc(index)
        local item = HeroUseItemCell.new()
        return item:create({
            itemId = self.m_data[index + 1].itemId,
            itemType = self.m_itemType,
            heroId = self.m_heroId,
            needExp = self.m_needExp,
			jump = self.m_data[index + 1].jump
        })
    end

    local function refreshFunc(cell, index)
        cell:refresh({
        	itemId = self.m_data[index + 1].itemId
        	})
    end

	self._tableviewList = require("game.utility.TableViewExt").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionVertical,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellNum     = #self.m_data,
        cellSize    = cellSize,
    })

    self.ui.m_infoList:addChild(self._tableviewList)
    self.listViewSize = listViewSize
end

function HeroUseItemView:refreshData()
	local data = self.m_data
	-- dump(data, "HeroUseItemView:refreshData begin to count item num")
	if self.m_itemType == HeroUseItemType.HeroExp then
		for i=#data,1,-1 do
			local toolInfo = ToolController:call("getToolInfoForLua", tonumber(data[i].itemId))
			if toolInfo == nil and   (not data[i].jump) then
				table.remove(data,i)
			else
				local count = toolInfo:call("getCNT")
				if tonumber(count) == 0 and (not data[i].jump) then
					table.remove(data, i)
				end
			end
		end
	end
	self.m_data = data
	local heroTable = HeroManager.getHeroInfo()
	if heroTable == nil then
		return
	end

	if heroTable[self.m_heroId] == nil then
		MyPrint("HeroUseItemView getHeroInfo fail with heroId "..tostring(self.m_heroId))
		return
	end

	self.heroInfo = heroTable[self.m_heroId]
	--进度条
 	self.m_heroJindutiaoMax = 1000
    local heroLevelTable = {}
    heroLevelTable = CCCommonUtilsForLua:getGroupByKey("general_level")
    self.m_heroLevelTable = heroLevelTable
    if not self.heroInfo.level or not self.heroInfo.exp then
    	return
    end
    -- local tempName = CCCommonUtilsForLua:call("getNameById", tostring(self.m_heroId))
    -- if tonumber(self.m_heroLevel) < tonumber(self.heroInfo.level) and "" ~= tempName and "" ~= cellName then--等级提升 
    -- 	self.m_heroLevel = self.heroInfo.level   	
    -- 	LuaController:flyHint("", "", getLang("169731",tempName,cellName,self.heroInfo.level))--等级提升 
    -- elseif tempName and "" ~= tempName and "" ~= cellName then
    -- 	LuaController:flyHint("", "", getLang("169730",tempName,cellName))--经验提升 
    -- end
    local heroBaseInfo = HeroManager.getHeroInfo()[self.m_heroId]
    local keyStr = "exp"
    if heroBaseInfo.type == "0" then
        keyStr = "exp1"
    end
    for k,v in pairs(heroLevelTable) do
        if v.level == tostring(self.heroInfo.level) then
            print("heromainview:level10 : "..v.exp)
            self.m_heroJindutiaoMax = v[keyStr]
        end
    end

 	local expScalex = self.heroInfo.exp / self.m_heroJindutiaoMax
 	expScalex = math.min(1,expScalex)
 	self.ui.m_bar:setScaleX(expScalex)
 	self.ui.m_timeLabel:setString(string.format("%s/%s", self.heroInfo.exp, self.m_heroJindutiaoMax))
 	self.ui.m_nameLabel:setString(getLang("169628",self.heroInfo.level))--169628=等级：{0}

	self:setTableViewData()
end

function HeroUseItemView:onEnter()
	--self:setTitleName(getLang("169627"))
	--self:call("showCloseBtn", true)
	local function onRefresh( ref )
		self:refreshData()
		if self.heroPowerControl:isOpenNewHeroView() then
			local newLv = self.heroInfo.level
			local newPower = self.heroPowerControl:getHeroLevelPower(tostring(newLv))
			if self.m_oldLevel < newLv then
				local subPower = newPower - self.m_oldPower
				self.m_oldLevel = newLv
				self.m_oldPower = newPower
				if subPower > 0 then
					self:showPowerAni(subPower)
				end
			end
		end
	end
	
    local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")

  --  loalc function ()
    -- local function onRefreshDate( ) --为了不影响老代码逻辑，这里单独做一个方法
	-- 	Dprint("@@@@@@@onRefreshDate")
	--    self:refreshData()
    -- end
	registerScriptObserver(self,self.onRefreshDate, MSG_TOOL_CHANGE)

    
	Dprint("@@@@@@onEnter")
	self:refreshData()
	self:setTableViewData()
end

function HeroUseItemView:onRefreshDate() --为了不影响老代码逻辑，这里单独做一个方法
   self:refreshData()
end
function HeroUseItemView:onExit()
	Dprint("@@@@@@onExit")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

-- 获取引导结点 已废弃
function HeroUseItemView:getGuideNode( key ) 
	if key == 'LUA_hero_useitem' then
		local _cell = self._tableviewList:cellAtIndex(0)
		if _cell then
			return _cell:getBtnUse()
		end
	elseif key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end

function HeroUseItemView:showPowerAni(powerNum)
    self.ui.m_lbAddPower:setString("+"..CC_CMDITOA(powerNum))
    self.ui.m_powerAniNode:setVisible(true)

	self:addAni(self.ui.m_powerAni,"king_biography_powerup",false,true,function()
        self.ui.m_powerAniNode:setVisible(false)
    end)
end

function HeroUseItemView:addAni(node,name,loop,isRemove,cbfun)
    if isRemove then
        node:removeAllChildren()
    end
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)
        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end

return HeroUseItemView