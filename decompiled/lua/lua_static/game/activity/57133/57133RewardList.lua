local activityRewardList = class("activityRewardList_57133",
    function()
        return PopupBaseView:create()
    end
)
activityRewardList.__index = activityRewardList

-------------------------------------------- rewardRecordCell Start --------------------------------------------
local rewardListCell = class("rewardListCell", function()
    return CCTableViewCell:new()
end)

local rewardListCellSize = CCSize(550, 100)
function rewardListCell:createItemCellNode(itemData)
	local baseNode = cc.Node:create()
	local nodeSize = cc.size(rewardListCellSize.width-50, 70)
	baseNode:setContentSize(nodeSize)
	-- 背景条
	local img = CCLoadSprite:call("createScale9Sprite", "UI_frame_qianse.png")
	img:setContentSize(cc.size(nodeSize.width, 60))
	baseNode:addChild(img)
	-- 物品框
	local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
	baseNode:addChild(itemkuang)
	itemkuang:setPosition(cc.p(30 - nodeSize.width/2, 0))
	CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 60, true)
	-- 物品node
	local iconNode = cc.Node:create()
	baseNode:addChild(iconNode)
	iconNode:setPosition(cc.p(30 - nodeSize.width/2, 0))

	-- 物品icon
	local itemType = tonumber(itemData.type)
	local itmeName = ""
	local itemNum = ""
	if itemType == RewardTypeConfig.R_GOODS then
		local itemid = itemData.value.id
		CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemid), iconNode, CCSizeMake(56, 56))
		local vanishTime = tonumber(CCCommonUtilsForLua:call("getPropById", itemid, "vanishTime"))
		local name = getLang(CCCommonUtilsForLua:call("getPropById", itemid, "name"))
		-- vanishTime = 43200
		if vanishTime and vanishTime > 0 then
			local hour = math.floor(vanishTime / 60)
		    local day = 0
		    if hour > 24 then
		        local day = math.floor(hour / 24)
		        hour = hour - day * 24
		    end
		    if day > 0 then
		    	if hour > 0 then
		    		name = name..getLang("101506", day, hour)
		    	else
		    		name = name..getLang("101504", day)
		    	end
		    else
	    		name = name..getLang("101505", hour)
		    end
		end
		itmeName = name
		itemNum = " X"..CC_CMDITOA(itemData.value.num)
	elseif itemType == RewardTypeConfig.R_EQUIP then
		local eInfo = ec:call("getEquipInfoById", itemData.value.id) --EquipmentInfo
        if not eInfo then
            return
        end

        local ei_name = eInfo:call("getName")
        local ei_color = eInfo:call("getColor")

        itmeName = getLang(ei_name)
        itemNum = " X"..CC_CMDITOA(itemData.value.num)
        local ebgPath = CCCommonUtilsForLua:call("getToolBgByColor", ei_color)
        local ebgIcon = CCLoadSprite:call("createSprite", ebgPath) -- Sprite
        CCCommonUtilsForLua:call("setSpriteMaxSize", ebgIcon, 56, true)
        iconNode:addChild(ebgIcon)
        local epicStr = CCCommonUtilsForLua:call("getIcon", tostring(mi_itemId))
        local eicon = CCLoadSprite:call("createSprite", epicStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        CCCommonUtilsForLua:call("setSpriteMaxSize", eicon, 54, true)
        iconNode:addChild(eicon)
    else
    	local pic = CCLoadSprite:call( "createSprite", CCCommonUtilsForLua:call("getResourceIconByType", tonumber(itemData.type)))
		itmeName = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(itemData.type))
		local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 2))
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 56, true)
		iconNode:addChild(iconBg)
		-- local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        icon = pic
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 48, true)
		iconNode:addChild(icon)
		itemNum = " X"..CC_CMDITOA(itemData.value)
	end

	local nameLabel = cc.Label:createWithSystemFont(itmeName, "Helvetica", 22, cc.size(0.0,0))
	nameLabel:setColor(cc.c3b(77, 37, 0))
	nameLabel:setPosition(cc.p(80-nodeSize.width/2, 0))
	nameLabel:setAnchorPoint(cc.p(0, 0.5))
	baseNode:addChild(nameLabel)

	local numLabel = cc.Label:createWithSystemFont(itemNum, "Helvetica", 22, cc.size(0.0,0))
	numLabel:setColor(cc.c3b(77, 37, 0))
	numLabel:setAnchorPoint(cc.p(1, 0.5))
	numLabel:setPosition(cc.p(nodeSize.width/2 - 20, 0))
	baseNode:addChild(numLabel)

	return baseNode
end
function rewardListCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/ActivityView_57133_rewardListCell.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("activityRewardList loadccb error")
		return false
	end
	
	self:addChild(nodeccb)	
	self:refresh(param)
    return self
end

function rewardListCell:refresh(param)
	self.itemData = param.itemData

	self.m_titleLabel:setString(getLang(self.itemData.name or ""))
	if self.itemData.level then
		self.m_countLabel:setString(getLang("151998", self.itemData.level))
	elseif self.itemData.tips then
		self.m_countLabel:setString(self.itemData.tips)
	end

	local nums = #self.itemData.reward
	local viewSize = cc.size(rewardListCellSize.width, rewardListCellSize.height+nums*70)
	self:setContentSize(viewSize)
	self.m_itemHeadNode:setPositionY(viewSize.height)

	local posY = -35
	self.m_itemNode:removeAllChildren()
	for key, reward in pairs(self.itemData.reward) do
		local baseNode = self:createItemCellNode(reward)
		self.m_itemNode:addChild(baseNode)
		baseNode:setPosition(cc.p(0, posY))
		posY = posY - 70
	end
end

-------------------------------------------- rewardRecordCell End --------------------------------------------

function activityRewardList:create(param)
	local view = activityRewardList.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function activityRewardList:initView(param)
	if self:init(true, 0) == false then
		print("activityRewardList init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/ActivityView_57133_list.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("activityRewardList loadccb error")
		return false
	end
	self:addChild(nodeccb)
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)

	if self.m_bIsPad then
  		nodeccb:setScale(2)
  		nodeccb:setPosition(cc.p((-640)*1.2, (-852)*1.2))
  	end

  	local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

  	self.itemData = param

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)

  	self:initListTable()
    return true
end

function activityRewardList:onEnter()

end

function activityRewardList:onExit()

end

function activityRewardList:onTouchBegan(x, y)
	-- dump("activityRewardList onTouchBegan ~~~~~~~~~~~~~~")
	self.touchType = nil
	if not touchInside(self.m_infoList, x, y) then
		self.touchType = 1
		return true
	end

	return false
end

function activityRewardList:onTouchMoved(x, y)
	-- dump("activityRewardList onTouchMoved ~~~~~~~~~~~~~~")
end

function activityRewardList:onTouchEnded(x, y)
	-- dump("activityRewardList onTouchEnded ~~~~~~~~~~~~~~")
	if self.touchType == 1 and not touchInside(self.m_infoList, x, y) then
		self:call("closeSelf")
	end
end

function activityRewardList:initListTable()
	if self.m_rewardViewList then
		self.m_rewardViewList:reloadData()
	else
        self.rewardCellSize = {}
		local listViewSize = self.m_infoList:getContentSize()

		local function createFunc(index)
	        local item = rewardListCell.new()
	        return item:create({
	        	itemData = self.itemData[index + 1],
	        	touchFunc	= _touchFunc,
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.itemData[index + 1],
	        	})
	    end

	    local function cellSizeFunc(view, index)
            return self:getRewardListCellSize(index+1)
	    end

	    local function _numFunc()
	    	return #self.itemData
	    end

		self.m_rewardViewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        numFunc     = _numFunc,
	        cellSize    = rewardListCellSize,
	        cellSizeFunc = cellSizeFunc,
            -- scrollFunc = function()
            --     self:SyncAllList(2)
            -- end,
	    })
	    self.m_infoList:addChild(self.m_rewardViewList)
	    self.m_rewardListSize = listViewSize
	end

	local contentSize = self.m_rewardViewList:getContentSize()
	local viewSize = self.m_rewardViewList:getViewSize()
	if self.m_rewardListSize.height >= contentSize.height then
		self.m_rewardViewList:setTouchEnabled(false)
	else
		self.m_rewardViewList:setTouchEnabled(true)
	end
end

function activityRewardList:getRewardListCellSize(index)
	if index < 1 then
        index = 1
    end
    if not self.rewardCellSize[index] then
        local nums = #(self.itemData[index].reward)
        self.rewardCellSize[index] = cc.size(rewardListCellSize.width, rewardListCellSize.height + 70 * nums)
    end
    return self.rewardCellSize[index]	
end

return activityRewardList







