local VoidBattlefieldTroopArmyView = class("VoidBattlefieldTroopArmyView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldTroopArmyView.__index = VoidBattlefieldTroopArmyView

local VoidBattlefieldTroopArmyCell = class("VoidBattlefieldTroopArmyCell",
	function() 
		return cc.Layer:create() 
	end
)
VoidBattlefieldTroopArmyCell.__index = VoidBattlefieldTroopArmyCell

function VoidBattlefieldTroopArmyView:create(params)
    local view = VoidBattlefieldTroopArmyView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldTroopArmyView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldTroopArmyView:initView(params)
    
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

	self:analysisData(params)
	self.ui.m_titleLabel:setString(_lang("108724"))
	self.ui.m_allLabel:setString(params.kingdomName)
	self.ui.m_allNumLabel:setString(_lang_1("169016",params.armyNum))

	local listSize = self.ui.m_infoList:getContentSize()

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_infoList:addChild(self.m_tableView)
	self.m_tableView:reloadData()
    
    return true
end

function VoidBattlefieldTroopArmyView:analysisData(params)
	self.m_data = {}
	if params.generalInfo ~=nil then
		for key,value in pairs (params.generalInfo) do
			local tempInfo = {
				itemId = value.itemId,
				itemNum = value.level,
				itemType = 1,
			}
			table.insert(self.m_data, #self.m_data + 1, tempInfo)
		end
	end
	if params.dragonInfo ~=nil then
		for key,value in pairs (params.dragonInfo) do
			local tempInfo = {
				itemId = value.itemId,
				itemNum = value.level,
				intimacy = value.friendly,
				itemType = 2,
			}
			table.insert(self.m_data, #self.m_data + 1, tempInfo)
		end
	end
	if params.info ~=nil then
		for key,value in pairs (params.info) do
			local tempInfo = {
				itemId = value.armyId,
				itemNum = value.armyNum,
				itemType = 3,
			}
			table.insert(self.m_data, #self.m_data + 1, tempInfo)
		end
	end
end

function VoidBattlefieldTroopArmyView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function VoidBattlefieldTroopArmyView:onTouchMoved(x, y)

end

function VoidBattlefieldTroopArmyView:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) then
		PopupViewController:call("removePopupView", self)
    end
end

function VoidBattlefieldTroopArmyView:onEnter()
	
end

function VoidBattlefieldTroopArmyView:onExit()
	
end

function VoidBattlefieldTroopArmyView:gridAtIndex(tab, idx)
	dump(#self.m_data, "self.m_data.length")
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = VoidBattlefieldTroopArmyCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_infoList
		cell:addChild(node)
	end

	return cell
end

function VoidBattlefieldTroopArmyView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /2 + (cellNum % 2 == 0 and 0 or 1))
end

function VoidBattlefieldTroopArmyView:numberOfGridsInCell(tab)
	return 2
end

function VoidBattlefieldTroopArmyView:gridSizeForTable(tab)
	return 300, 140
end

--CLASS VoidBattlefieldTroopArmyCell 
function VoidBattlefieldTroopArmyCell:create(idx, data)
	local node = VoidBattlefieldTroopArmyCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function VoidBattlefieldTroopArmyCell:initNode(idx, data)
	local ccbUri = "VoidBattlefieldTroopArmyCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	return true
end

function VoidBattlefieldTroopArmyCell:setData(idx, data)
	self.index = idx
	self.itemData = data
	dump(self.itemData, "self.itemData", 10)
	
	if data.itemId == "" then
		return
	end

	if data.itemType == 1 then 
		-- 英雄
		-- title
		-- data.itemId = "53515"
		local title = _lang(CCCommonUtilsForLua:call("getPropById", data.itemId, "title"))
		self.m_nameTxt:setString(title)

		-- name
		local name = _lang(CCCommonUtilsForLua:call("getPropById", data.itemId, "name"))
		self.m_numTxt:setString(name)

		-- level
		local lvStr = "Lv." .. data.itemNum
		local levelLabel = CCLabelIF:call("create")
		levelLabel:call("setString",lvStr)
		levelLabel:call("setFontSize", 18)
		levelLabel:setColor(cc.c3b(178,162,139))
	    -- self.m_levelNode:removeAllChildren()
		self.m_levelNode:addChild(levelLabel)

		-- icon
		local pic = CCCommonUtilsForLua:call("getPropById", data.itemId, "pic")
		pic = pic .. ".png"
		local cf = CCLoadSprite:call("getSF", pic)
		if cf == nil then 
			pic = "hero_head_1.png"
		end
		local spr = CCLoadSprite:call("createSprite", pic)
		-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90)
		spr:setScale(0.85)
		self.m_iconNode:removeAllChildren()
		self.m_iconNode:addChild(spr)

	elseif data.itemType == 2 then -- 龙信息
		-- name
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", data.itemId, "name")
		self.m_nameTxt:setString(getLang(name))

		self.m_numTxt:setString("")

		-- level
		local lvStr = "Lv." .. data.itemNum
		local levelLabel = CCLabelIF:call("create")
		levelLabel:call("setString",lvStr)
		levelLabel:call("setFontSize", 18)
		levelLabel:setColor(cc.c3b(178,162,139))
	    -- self.m_levelNode:removeAllChildren()
		self.m_levelNode:addChild(levelLabel)

		-- icon
		local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", data.itemId, "head_icon")
		pic = pic .. ".png"
		local cf = CCLoadSprite:call("getSF", pic)
		if cf == nil then 
			pic = "hero_head_1.png"
		end
		local spr = CCLoadSprite:call("createSprite", pic)
		-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90)
		spr:setScale(0.85)
		self.m_iconNode:removeAllChildren()
		self.m_iconNode:addChild(spr)
	else
		-- 兵种
		-- name 
		local name = CCCommonUtilsForLua:call("getNameById", data.itemId)
		self.m_nameTxt:setString(name)
		
		self.m_numTxt:setString(data.itemNum)
		local index = tonumber(data.itemId)/100 - 1070 + 200
		local icon = ArmyController:call("getArmyIconById", data.itemId)
		CCLoadSprite:call("doResourceByCommonIndex", index, true)

		local pic = SoldierIconCell:call("create", icon, 90,data.itemId,true,0)
		self.m_iconNode:addChild(pic)
		
		self.m_levelNode:removeAllChildren()
		local num1 = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", data.itemId, "level")
		local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
		self.m_levelNode:addChild(pic1)

	end
end
	
function VoidBattlefieldTroopArmyCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function VoidBattlefieldTroopArmyCell:onEnter()
	
end

function VoidBattlefieldTroopArmyCell:onExit()

end

function VoidBattlefieldTroopArmyCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end
	return false
end

function VoidBattlefieldTroopArmyCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end
end

return VoidBattlefieldTroopArmyView