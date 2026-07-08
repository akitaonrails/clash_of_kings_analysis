-- 巨龙OB部队详情
local DragonBattleOBTroopArmyView = class("DragonBattleOBTroopArmyView",
	function()
        return PopupBaseView:create()
    end
)
DragonBattleOBTroopArmyView.__index = DragonBattleOBTroopArmyView

local DragonBattleOBPersonalTroopArmy = class("DragonBattleOBPersonalTroopArmy",
	function() 
		return cc.Layer:create() 
	end
)
DragonBattleOBPersonalTroopArmy.__index = DragonBattleOBPersonalTroopArmy

local DragonBattleOBTroopArmyCell = class("DragonBattleOBTroopArmyCell",
	function() 
		return cc.Layer:create() 
	end
)
DragonBattleOBTroopArmyCell.__index = DragonBattleOBTroopArmyCell

function DragonBattleOBTroopArmyView:create(params)
    local view = DragonBattleOBTroopArmyView.new()
    Drequire("game.dragonBattle.DragonBattleOBTroopArmyView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function DragonBattleOBTroopArmyView:initView(params)
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	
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
	self.pointId = params.index
	self.ui.m_titleLabel:setString(_lang("108724"))

	self:sendCmdGetData()
	-- self.ui.m_allLabel:setString(params.kingdomName)
	-- self.ui.m_allNumLabel:setString(_lang_1("169016",params.armyNum))

    return true
end

function DragonBattleOBTroopArmyView:sendCmdGetData()
	local cmd = Drequire("game.command.DragonBattleOBBuildingInfoCommand"):create(self.pointId)
    cmd:send()
end

function DragonBattleOBTroopArmyView:analysisData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "DragonBattleOBTroopArmyView:analysisData", 10)
	self.m_data = {}
	if tbl.armyInfos then
		for i=1, #tbl.armyInfos do
			local perArmyInfo = tbl.armyInfos[i]
			local data = {}
			data.name = perArmyInfo.name
			data.totalNum = perArmyInfo.totalNum
			if perArmyInfo.newGeneral ~=nil then
				local tempInfo = {
					itemId = perArmyInfo.newGeneral.generalId,
					itemNum = perArmyInfo.newGeneral.level,
					itemType = 1,
				}
				table.insert(data, #data + 1, tempInfo)
			end
			if perArmyInfo.petDragon ~=nil then
				local tempInfo = {
					itemId = perArmyInfo.petDragon.itemId,
					itemNum = perArmyInfo.petDragon.level or 0,
					intimacy = perArmyInfo.petDragon.friendShip,
					itemType = 2,
				}
				table.insert(data, #data + 1, tempInfo)
			end
			if perArmyInfo.soldiers ~=nil then
				for key,value in pairs (perArmyInfo.soldiers) do
					local tempInfo = {
						itemId = value.armyId,
						itemNum = value.count,
						itemStar = value.star,
						itemType = 3,
					}
					table.insert(data, #data + 1, tempInfo)
				end
			end

			table.insert(self.m_data, #self.m_data + 1, data)
		end
	end
	
	if table.isNilOrEmpty(self.m_data) then
		self.ui.m_tipNoTroops:setVisible(true)
	else
		self.ui.m_tipNoTroops:setVisible(false)
		self:createArmyView()
	end
end

function DragonBattleOBTroopArmyView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function DragonBattleOBTroopArmyView:onTouchMoved(x, y)

end

function DragonBattleOBTroopArmyView:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) then
		PopupViewController:call("removePopupView", self)
    end
end

function DragonBattleOBTroopArmyView:onEnter()
	registerScriptObserver(self, self.analysisData, "MsgDragonBattleOBBuildingInfoCommand")
end

function DragonBattleOBTroopArmyView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleOBBuildingInfoCommand")
end

function DragonBattleOBTroopArmyView:createArmyView()
	self.ui.m_infoList:removeAllChildren()
	local scrollViewSize = self.ui.m_infoList:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_infoList:addChild(scrollView)
	local scrollContentHeight = 0
	local tempY = 0
	local nodeArr = {}
	for i=1, #self.m_data do
		local data = self.m_data[i]
		local troopNode = DragonBattleOBPersonalTroopArmy:create(data)
		scrollView:addChild(troopNode)
		nodeArr[i] = troopNode
		local troopNodeHeight = troopNode:getNodeHeight()
		scrollContentHeight = scrollContentHeight + troopNodeHeight
		tempY = tempY + troopNodeHeight
	end
	for i=1, #nodeArr do
		local height = nodeArr[i]:getNodeHeight()
		tempY = tempY - height
		nodeArr[i]:setPosition(cc.p(0, tempY))
	end

	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end
end

--------------------------------------------------------------------------
function DragonBattleOBPersonalTroopArmy:create(data)
	local ret = DragonBattleOBPersonalTroopArmy.new()
    ret:initView(data)
    return ret
end

function DragonBattleOBPersonalTroopArmy:initView(data)
	local tempY = 0
	local addY1 = 140
	local addY2 = 20
	local x_1 = 0
	local x_2 = 288
	local armyNodeArr = {}

	local spr9Bg = CCLoadSprite:call("createScale9Sprite", "BG_danse06.png");
	spr9Bg:setAnchorPoint(ccp(0, 1))
	spr9Bg:setPosition(cc.p(0, tempY))
	spr9Bg:setContentSize(cc.size(576, 40))
	self:addChild(spr9Bg)

	local lblName = cc.Label:createWithSystemFont(data.name, "Helvetica", 18, cc.size(0,0))
	lblName:setColor(cc.c3b(219,148,81))
	lblName:setPosition(cc.p(20,20))
	lblName:setAnchorPoint(cc.p(0, 0.5))
	spr9Bg:addChild(lblName)

	local lblNum = cc.Label:createWithSystemFont(getLang("169016", data.totalNum), "Helvetica", 18, cc.size(0,0))
	lblNum:setColor(cc.c3b(219,148,81))
	lblNum:setPosition(cc.p(560,20))
	lblNum:setAnchorPoint(cc.p(1, 0.5))
	spr9Bg:addChild(lblNum)

	tempY = tempY + addY2

	for i=1, #data do
		local armyNode = DragonBattleOBTroopArmyCell:create(i, data[i])
		armyNodeArr[i] = armyNode
		self:addChild(armyNode)
		if i%2 == 0 then
			armyNode:setPosition(cc.p(x_2, tempY))
			tempY = tempY + addY1
		else
			armyNode:setPosition(cc.p(x_1, tempY))
			if i == #data then
				tempY = tempY + addY1
			end
		end
	end
	self.nodeHeight = tempY
	spr9Bg:setPositionY(tempY-10)
	for i=1, #armyNodeArr do
		armyNodeArr[i]:setPositionY(tempY - addY1 - addY2 - armyNodeArr[i]:getPositionY())
	end
end

function DragonBattleOBPersonalTroopArmy:getNodeHeight()
	return self.nodeHeight
end

------------------------------------------------------
function DragonBattleOBTroopArmyCell:create(idx, data)
	local node = DragonBattleOBTroopArmyCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function DragonBattleOBTroopArmyCell:initNode(idx, data)
	local ccbUri = "DragonBattleOBTroopArmyCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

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

function DragonBattleOBTroopArmyCell:setData(idx, data)
	self.index = idx
	self.itemData = data

	if data.itemId == "" then
		return
	end

	if data.itemType == 1 then 
		-- 英雄
		-- title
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

		local friendShip = tonumber(data.intimacy)
		local baseId = CCCommonUtilsForLua:call("getPropById", data.itemId, "base_id")
		--friendship
		local friendShipTotal = CCCommonUtilsForLua:call("getPropById", data.itemId, "friendship")
		local per = math.floor(friendShip * 100 / friendShipTotal) 
		per = per.."%"
		per = getLang("164330",per)
		self.m_numTxt:setString(per)
		-- name
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", baseId, "name")
		self.m_nameTxt:setString(getLang(name))

		-- level
		local lvStr = "Lv." .. CCCommonUtilsForLua:call("getPropById", data.itemId, "level")
		local levelLabel = CCLabelIF:call("create")
		levelLabel:call("setString",lvStr)
		levelLabel:call("setFontSize", 18)
		levelLabel:setColor(cc.c3b(178,162,139))
	    -- self.m_levelNode:removeAllChildren()
		self.m_levelNode:addChild(levelLabel)

		-- icon
		local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", baseId, "head_icon")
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

function DragonBattleOBTroopArmyCell:onEnter()
	
end

function DragonBattleOBTroopArmyCell:onExit()

end

return DragonBattleOBTroopArmyView