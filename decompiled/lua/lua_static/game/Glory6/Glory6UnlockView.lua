--1->解锁荣耀升级
--2->解锁荣耀新建筑
local GLORY_UNLOCK_UPGRADE = 1
local GLORY_UNLOCK_BUILDING = 2

--荣耀解锁相关条件
local UNLOCK_QUEST_NUM = 1 --完成任务数量
local UNLOCK_RAPE_RESOURCE = 2  --掠夺资源数量
local UNLOCK_LORD_LEVEL = 3 --领主等级
local UNLOCK_TECH_POWER = 4 --科技战斗力
local UNLOCK_GOLDEN_SUIT = 5 --至少拥有一件金色套装
local UNLOCK_ARMY_NUM = 6 --拥有士兵数量
local UNLOCK_ATTACK_VICTORY = 7 --攻城胜利累计次数
local UNLOCK_HEAL_NUM = 8 --治疗伤兵量
local UNLOCK_KILL_NUM = 9 --杀敌数量
local UNLOCK_ANABASIS_VICTORY = 10 --所在王国下一次远征获得胜利

local Glory6UnlockView = class("Glory6UnlockView",
	function()
		return ArcPopupBaseView:call("create", 3)
    end
)

Glory6UnlockView.__index = Glory6UnlockView

local Glory6UnlockCell = class("Glory6UnlockCell",
	function()
		return cc.Layer:create()
	end
)
Glory6UnlockCell.__index = Glory6UnlockCell

local glory6manager = require("game.Glory6.Glory6Manager")

local glory6UnlockIcon = {
	{1, "item006.png"},
	{1, "icon_deposit.png"},
	{101, "quest_wb_score.png"},
	{1, "science_icon.png"},
	{308, "weapon_35_3.png"},
	{101, "quest_wb_army.png"},
	{101, "quest_wb_battle.png"},
	{101, "quest_Hospital_icon1.png"},
	{7, "event_fail.png"},
	{1, "ui_kingdom_icon.png"}
}

--------------------------------Glory6UnlockView--------------------------------

function Glory6UnlockView:create(uuid, unlockType)
	local unlockView = Glory6UnlockView.new()
	if unlockView:initView(uuid, unlockType) then return unlockView end
end

function Glory6UnlockView:initView(uuid, unlockType)
	--if (self:call("init", 3)) then
		
		self.uuid = uuid
		self.unlockType = unlockType

		local ccbUri = "Glory6UnlockView.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
 			end
		end
		node:registerScriptHandler(onNodeEvent)

		local nodeSize = node:getContentSize()
		self:addChild(node)
		self:setContentSize(nodeSize)

		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			node:setAnchorPoint(0.5, 0.5)
			node:setScale(2.4)
		end

		self.buildInfo = FunBuildController:call("getFunBuildInfoByUuid", uuid)

		self.gloryUnlockType = self.buildInfo:getProperty("gloryUnlockType")
		self.gloryUnlockValue = self.buildInfo:getProperty("gloryUnlockValue")

		self.gloryUnlockCostType = self.buildInfo:getProperty("gloryUnlockCostType")
		self.gloryUnlockCostValue = self.buildInfo:getProperty("gloryUnlockCostValue")
		self.gloryUnlockCostNum = self.buildInfo:getProperty("gloryUnlockCostNum")
		self.m_instantNode:setVisible(false)

		if (unlockType == GLORY_UNLOCK_UPGRADE) then
			self:addLoadingAni()
			self.m_unlockBtn:setEnabled(false)
			
			local cmd = require("game.command.Glory6UnlockInfoCmd").create(uuid, tonumber(self.gloryUnlockType))
			cmd:send()

		elseif (unlockType == GLORY_UNLOCK_BUILDING) then
			self:showUnlockInfoDirectly()
		end

		self.m_demandLabel:setString(getLang("102130"))	
		CCCommonUtilsForLua:setButtonTitle(self.m_unlockBtn, getLang("102113"))		

		return true
	--end

	--return false
end

function Glory6UnlockView:addLoadingAni()
	self:removeLoadingAni()

	self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))

	local cSize = self.m_infoList:getContentSize()
	self.m_loadingIcon:setPosition(ccp(cSize.width / 2, cSize.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self.m_infoList:addChild(self.m_loadingIcon, 1000000)
end

function Glory6UnlockView:removeLoadingAni()
	if (self.m_loadingIcon) then
		self.m_infoList:removeChild(self.m_loadingIcon)
		self.m_loadingIcon = nil
	end
end

function Glory6UnlockView:showUnlockInfoDirectly()
	-- self.gloryUnlockType = "423000;424000;425000;426000"
	-- self.gloryUnlockValue = "35;35;35;35"



	local buildId = self.buildInfo:getProperty("itemId")
	local buildItemId = math.floor(buildId / 1000)

	local buildTypes = splitString(self.gloryUnlockType, ";")
	local buildLevels = splitString(self.gloryUnlockValue, ";")

	if (buildItemId == FUN_BUILD_NEWARMY_IMPROVE or buildItemId == FUN_BUILD_NEWARMY_CURE) then
		buildTypes = { self.gloryUnlockType }
		buildLevels = { self.gloryUnlockValue }
	end

	MyPrint("unlockType unlockValue", self.gloryUnlockType, self.gloryUnlockValue)

	local enable = true

	self.m_data = {}
	for index, buildType in ipairs(buildTypes) do
		local buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(buildType))
		if (buildId > 0) then
			MyPrint("buildId", buildId)
			local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
			local level = buildInfo:getProperty("level")
			local starNum = buildInfo:getProperty("starNum")
			local buildLevel = tonumber(buildLevels[index])
			if (level + starNum < buildLevel) then
				enable = false
			end
			MyPrint("level,starNum,buildLevel", level,starNum,buildLevel)
			self.m_data[#self.m_data + 1] = 
			{
				type = "quest",
				unlockType = buildId,
				current = level + starNum,
				max = buildLevel,
				bigUnlockType = self.unlockType,
			}

		end
	end

	self.m_unlockBtn:setEnabled(enable)
	self:showUnlockCostNode(enable)

	self:initTableView()
end

function Glory6UnlockView:showUnlockInfo(pObj)
	-- body
	if not pObj then return end

	local dict = tolua.cast(pObj, "CCDictionary")
	local uuid = dict:valueForKey("uuid"):getCString()
	if uuid ~= self.uuid then return end

	self:removeLoadingAni()
	self.m_unlockBtn:setEnabled(true)

	local current = dict:valueForKey("count"):doubleValue()
	local cValue = tonumber(self.gloryUnlockValue)

	self.m_unlockBtn:setEnabled(current >= cValue)
	self:showUnlockCostNode(current >= cValue)

	self.m_data = {
		{
			type = "quest",
			unlockType = tonumber(self.gloryUnlockType),
			current = current,
			max = cValue,
			bigUnlockType = self.unlockType,
		}
	}
	self:setNeedResInfo()
	self:initTableView()
end

function Glory6UnlockView:setNeedResInfo( )
	local wood_need = tonumber(self.buildInfo:getProperty("wood_need") or "0")
	local food_need = tonumber(self.buildInfo:getProperty("food_need") or "0")
	local iron_need = tonumber(self.buildInfo:getProperty("iron_need") or "0")
	local stone_need = tonumber(self.buildInfo:getProperty("stone_need") or "0")
	local tool_need = self.buildInfo:getProperty("tool_need")
	local buildType = self.buildInfo:getProperty("type")
	local level = self.buildInfo:getProperty("level")
	local building_need = self.buildInfo:getProperty("building")
    stone_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",stone_need, buildType, level, 5, WorldResourceType.Stone)
    iron_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",iron_need, buildType, level, 5, WorldResourceType.Iron)
    food_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",food_need, buildType, level, 5, WorldResourceType.Food )
    wood_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",wood_need, buildType, level, 5, WorldResourceType.Wood )

    if building_need ~= "" then
    	local tmpVec1 = string.split(tool_need, "|")
    	for k,v in pairs(tmpVec1) do
    		local tmpVec2 = string.split(v, ";")
    		if #tmpVec2 == 2 then 
    			self.m_data[#self.m_data+1] = {
    			type = "building",
    			buildingId = tmpVec2[1] .. tmpVec2[2],
    		}
	    	end
    	end
    end
    if tool_need ~= "" then
    	local tmpVec1 = string.split(tool_need, "|")
    	for k,v in pairs(tmpVec1) do
    		local tmpVec2 = string.split(v, ";")
    		if #tmpVec2 == 2 then 
    			self.m_data[#self.m_data+1] = {
    			type = "tool",
    			itemId = tmpVec2[1],
    			value = tmpVec2[2],
    		}
	    	end
    	end
    end
    if wood_need > 0 then
    	self.m_data[#self.m_data+1] = {
    	type = "wood",
    	value = wood_need,
    }
	end
    if food_need > 0 then
    	self.m_data[#self.m_data+1] = {
    	type = "food",
    	value = food_need,
    }
	end
    if iron_need > 0 then
    	self.m_data[#self.m_data+1] = {
    	type = "iron",
    	value = iron_need,
    }
	end
    if stone_need > 0 then
    	self.m_data[#self.m_data+1] = {
    	type = "stone",
    	value = stone_need,
    }
	end

end

function Glory6UnlockView:showUnlockCostNode(isEnable)
	if isEnable or self.gloryUnlockCostValue<=0 or not CCCommonUtilsForLua:isFunOpenByKey("p6_unlock_cost") then
		return
	end
	self.m_instantNode:setVisible(true)
	self.m_unlockNode:setPosition(ccp(140,0))
	self.m_instantBtnText:setString(getLang("5000170"))

	local totalValue = 0
	if self.gloryUnlockCostType == 0 then
		--金币
		totalValue = self.gloryUnlockCostValue
	elseif self.gloryUnlockCostType == 1 then
		--金币
		totalValue = self.gloryUnlockCostValue*(self.gloryUnlockCostNum+1)
	else
		--道具
		totalValue = self.gloryUnlockCostValue
		local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.gloryUnlockCostType))
		local frame = CCLoadSprite:call("getSF", pic)
		self.m_goldSpr:setSpriteFrame(frame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_goldSpr, 50, true)
	end
	self.m_goldText:setString(tostring(totalValue))
end

function Glory6UnlockView:initTableView()

	if #self.m_data == 1 then
		local node = cc.Node:create()
		local cell = Glory6UnlockCell:create(self.m_data[1])
		node:addChild(cell)
		self.m_infoList:addChild(node)

		local cellSize = cell:getContentSize()
		local listSize = self.m_infoList:getContentSize()
		MyPrint("cellSize", listSize.height, cellSize.heigh)
		node:setPosition(0, 100)

		local picNode = cell:getPicNode() 
		picNode:setScale(1.25)
		self.m_introductionLabel:setString(getLang("5000104"))
	else
		self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setAnchorPoint(ccp(0, 0))
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_infoList:addChild(self.m_tableView)
		self.m_tableView:reloadData()
	end
end

function Glory6UnlockView:cellSizeForTable(table)
	return 500, 50
end

function Glory6UnlockView:tableCellAtIndex(table, idx)
	local node = Glory6UnlockCell:create(self.m_data[idx + 1])
	node:setTag(666)
	local cell = cc.TableViewCell:create()
	cell:addChild(node)
	return cell
end

function Glory6UnlockView:numberOfCellsInTableView(table)
	MyPrint("numberOfCellsInTableView", #self.m_data)
	return #self.m_data
end

function Glory6UnlockView:unlockUpgradeSuccess(pObj)
	if not pObj then return end

	local ccstr = tolua.cast(pObj, "CCString")
	local uuid = ccstr:getCString()
	if uuid ~= self.uuid then return end

	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	PopupViewController:call("removePopupView", self)

	if self.unlockType == GLORY_UNLOCK_UPGRADE then
		local _type = self.buildInfo:getProperty("type")
		local pos = self.buildInfo:getProperty("pos")
		local buildKey = FunBuildController:call("getBuildKey", _type, pos)

		local dict = CCDictionary:create()
		dict:setObject(CCString:create("UpstarView"), "name")
		dict:setObject(CCString:create(tostring(buildKey)), "buildKey")
		dict:setObject(CCString:create(tostring(pos)), "pos")
		LuaController:call("openPopViewInLua", dict)
	elseif self.unlockType == GLORY_UNLOCK_BUILDING then
		
	end
end

function Glory6UnlockView:onEnter()
	UIComponent:call("showResourceBar", true)

	local function callback1(pObj) self:showUnlockInfo(pObj) end
	local function callback2(pObj) self:unlockUpgradeSuccess(pObj) end
	local function callback3(pObj) self:unlockBuildingSuccess(pObj) end
	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "glory.show.unlock.info")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "glory.unlock.upgrade")
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "glory.unlock.building")
end

function Glory6UnlockView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory.show.unlock.info")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory.unlock.upgrade")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "glory.unlock.building")
end

function Glory6UnlockView:onUnlockClick()
	MyPrint("Glory6UnlockView:onUnlockBtnClick")
	local cmd = require("game.command.Glory6UnlockUpgradeCmd").create(self.uuid, 0)
	cmd:send()

	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	self.m_waitInterface = GameController:call("showWaitInterface1", self.m_unlockBtn, 64, 0)
end

function Glory6UnlockView:onInstantClick()
	local totalValue = 0
	local tips = ""
	local icon = "ui_gold.png"
	if self.gloryUnlockCostType == 0 then
		totalValue = self.gloryUnlockCostValue
		tips = getLang("5000169", tostring(self.gloryUnlockCostValue)).."\n"..getLang("5000167")
	elseif self.gloryUnlockCostType == 1 then
		totalValue = self.gloryUnlockCostValue*(self.gloryUnlockCostNum+1)
		tips = getLang("5000165", tostring(self.gloryUnlockCostNum+1), tostring(self.gloryUnlockCostValue).."*"..tostring(self.gloryUnlockCostNum+1))
		tips = tips.."\n"..getLang("5000167")
	else
		totalValue = self.gloryUnlockCostValue
	end

	if self.gloryUnlockCostType == 0 or self.gloryUnlockCostType == 1 then
        local gd = GlobalData:call("shared")
        local playerInfo = gd:call("getPlayerInfo")
        if totalValue > playerInfo:getProperty("gold") then
        	YesNoDialog:call("gotoPayTips")
        	return
        end
	else
		local tinfo = ToolController:call("getToolInfoByIdForLua", self.gloryUnlockCostType)
		if nil ~= tinfo then
			local cnt = tinfo:call("getCNT")
			if cnt < totalValue then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("5000171"))
				return
			end
		end
		local name = tinfo:call("getName")
		dump("Glory6UnlockView_fubin:  toolName  "..name)
		tips = getLang("5000166", name, tostring(self.gloryUnlockCostValue))
		tips = tips.."\n"..getLang("5000167")
		icon = CCCommonUtilsForLua:call("getIcon", tostring(self.gloryUnlockCostType))
		dump("Glory6UnlockView_fubin:  icon  "..icon)
	end
	

	local function callback() 
		local cmd = require("game.command.Glory6UnlockUpgradeCmd").create(self.uuid, 1)
		cmd:send()
		if (self.m_waitInterface) then
			self.m_waitInterface:call("remove")
			self.m_waitInterface = nil
		end
		self.m_waitInterface = GameController:call("showWaitInterface1", self.m_instantBtn, 64, 0)
	end
	local func = cc.CallFunc:create(callback)
	--static YesNoDialog* show(const char * content,CCCallFunc* yesfunc,int gold=0,bool canShowMulti=false, CCCallFunc* nofunc=NULL, CCCallFunc* selfunc=NULL, const char * buttonStr = "", const char * iconName = "",bool showFAQ = false);
	local dialog = YesNoDialog:call("show", tips, func, totalValue, false, nil, nil, getLang("5000168"), icon, false)
	dialog:call("setYesText", getLang("5000168"))
	
end

--------------------------------Glory6UnlockView--------------------------------

--------------------------------Glory6UnlockCell--------------------------------

function Glory6UnlockCell:create(property)
	local node = Glory6UnlockCell.new()
	if node:initNode(property) then
		return node
	end
end

function Glory6UnlockCell:initNode(property)
	local ccbUri = "Glory6UnlockCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self.m_property = property
	self:setData()

	self:addChild(node)

	return true
end

function Glory6UnlockCell:setData( )
	if self.m_property.type == "quest" then
		self.m_questNode:setVisible(true)
		self.m_resNode:setVisible(false)
		local current = self.m_property.current
		local max = self.m_property.max
		local unlockType = self.m_property.unlockType
		local bigUnlockType = self.m_property.bigUnlockType

		self.unlockType = unlockType
		self.current = current

		local pro = 0
		if max == 0 then 
			pro = 0
		else
			pro = current / max
		end

		pro = pro > 1 and 1 or pro
		pro = pro < 0 and 0 or pro

		MyPrint("initNode pro", pro)

		self.m_yesSprite:setVisible(pro == 1)
		self.m_noSprite:setVisible(pro ~= 1)
		self.m_gotoBtn:setVisible(pro ~= 1)
		CCCommonUtilsForLua:call("setButtonTitle", self.m_gotoBtn, getLang("103658"))

		self.m_progressBar:setScaleX(pro)

		if (current >= max) then
			self.m_nameLabel:setColor(cc.c3b(0, 255, 0))
		end

		fitMarqueeStyle(self.m_nameLabel)

		local nameStr = getLang(tostring(5000013 + unlockType), CC_CMDITOA(max))

		--解锁条件为建筑
		if (unlockType > 1000) then
			local buildInfo = FunBuildController:call("getFunbuildForLua", unlockType)
			nameStr = getLang(buildInfo:getProperty("name"))

			local buildType = buildInfo:getProperty("type")
			local picName = "pic" .. buildType .. "_2.png"

			local pic = CCLoadSprite:call("createSprite", picName)
			self.m_picNode:addChild(pic)
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 60)

			local desc = ""
			if current > 30 then
				desc = desc .. getLang("160001") .. tostring(current - 30)
			else
				desc = desc .. getLang("169605") .. tostring(current)
			end

			desc = desc .. " / "

			if max > 30 then
				desc = desc .. getLang("160001") .. tostring(max - 30)
			else
				desc = desc .. getLang("169605") .. tostring(max)
			end
			self.m_descLabel:setString(desc)
		else
			local resIndex = glory6UnlockIcon[self.unlockType][1]
			local picName = glory6UnlockIcon[self.unlockType][2]
			CCLoadSprite:call("doResourceByCommonIndex", resIndex, true)
			local pic = CCLoadSprite:call("createSprite", picName)
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode:addChild(pic)

			self.m_descLabel:setString(tostring(CC_CMDITOA(current)) .. "/" .. tostring(CC_CMDITOA(max)))
		end

		self.m_nameLabel:setString(nameStr)
	else
		self.m_questNode:setVisible(false)
		self.m_resNode:setVisible(true)
		if self.m_property.type == "wood" then
			local pic = CCLoadSprite:call("createSprite", "ui_wood.png")
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			self.m_nameLabel1:setString(CC_CMDITOA(self.m_property.value))
		elseif self.m_property.type == "food" then
			local pic = CCLoadSprite:call("createSprite", "ui_food.png")
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			self.m_nameLabel1:setString(CC_CMDITOA(self.m_property.value))
		elseif self.m_property.type == "iron" then
			local pic = CCLoadSprite:call("createSprite", "ui_iron.png")
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			self.m_nameLabel1:setString(CC_CMDITOA(self.m_property.value))
		elseif self.m_property.type == "stone" then
			local pic = CCLoadSprite:call("createSprite", "ui_stone.png")
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			self.m_nameLabel1:setString(CC_CMDITOA(self.m_property.value))
		elseif self.m_property.type == "building" then
			local lv = tonumber(self.m_property.buildingId) % 1000
			local buildId = tostring(tonumber(self.m_property.buildingId) - lv )
			local name = CCCommonUtilsForLua:getPropByIdGroup("building", buildId, "name")
			self.m_nameLabel1:setString(name)
			local picName = CCCommonUtilsForLua:getPropByIdGroup("building",buildId, "pic") .. ".png"
			local pic = CCLoadSprite:call("createSprite", picName)
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			self.m_value2Label:setString(getLang("102272", lv))
		elseif self.m_property.type == "tool" then
			local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",self.m_property.itemId, "icon") .. ".png"
			local pic = CCLoadSprite:call("createSprite", picName)
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 45)
			self.m_picNode1:addChild(pic)
			local name = CCCommonUtilsForLua:getPropByIdGroup("goods",self.m_property.itemId, "name")
			self.m_nameLabel1:setString(getLang(name))
			self.m_value2Label:setString(CC_CMDITOA(self.m_property.value))
		end
	end
end

function Glory6UnlockCell:getPicNode()
	return self.m_picNode
end

--页面跳转
function Glory6UnlockCell:onGotoBtnClick()
	--先关闭自己
	PopupViewController:call("removeAllPopupView")     

	if (self.unlockType == UNLOCK_QUEST_NUM) then
		local questViewClass = require "game.quest.QuestMainView"
		local view = questViewClass:create()
		PopupViewController:addPopupInView(view, true, false, false, true)
	elseif (self.unlockType == UNLOCK_RAPE_RESOURCE) then
		SceneController:call("gotoScene", SCENE_ID_WORLD)
	elseif (self.unlockType == UNLOCK_LORD_LEVEL) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("GeneralsPopupView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (self.unlockType == UNLOCK_TECH_POWER) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("ScienceListView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (self.unlockType == UNLOCK_GOLDEN_SUIT) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("SuitListView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (self.unlockType == UNLOCK_ARMY_NUM) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("NewTroopsView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (self.unlockType == UNLOCK_ATTACK_VICTORY) then
		SceneController:call("gotoScene", SCENE_ID_WORLD)
	elseif (self.unlockType == UNLOCK_HEAL_NUM) then
		local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HOSPITAL)
		if (buildId ~= 0) then
			local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
			local dict = CCDictionary:create()
			dict:setObject(buildInfo, "buildInfo")
			dict:setObject(CCString:create("BuildingHospitalPopUpView"), "name")
			LuaController:call("openPopViewInLua", dict)
		end
	elseif (self.unlockType == UNLOCK_KILL_NUM) then
		SceneController:call("gotoScene", SCENE_ID_WORLD)
	elseif (self.unlockType == UNLOCK_ANABASIS_VICTORY) then
		ActivityController.getInstance():shouActUIById("57155")
	else
		local scene = ImperialScene:call("getInstance")
        if scene then
        	scene:call("onMoveToBuildAndPlay", self.unlockType, true) 
        end
	end
end

--------------------------------Glory6UnlockCell--------------------------------

return Glory6UnlockView
