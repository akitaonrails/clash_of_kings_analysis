local Glory6Manager = require("game.Glory6.Glory6Manager")


local Glory6StrengthenArmyView = class("Glory6StrengthenArmyView", function()
        return PopupBaseView:create()
    end
)
Glory6StrengthenArmyView.__index = Glory6StrengthenArmyView

local Army_Cell_Height = 320
local armySkillNum = 4
local column = 3 -- cell列数
local dataList = {} -- cell数据列表
local nowArmyList = {} -- cell数据列表

------------------------------------------ Glory6StrengthenArmyView Start --------------------------------------------
function Glory6StrengthenArmyView:create(armyId,origonSkillTbl,bool)
	local view = Glory6StrengthenArmyView.new()
	if view:initView(armyId,origonSkillTbl,bool) == false then
		return nil
	end
  	return view
end

function Glory6StrengthenArmyView:initView(armyId,origonSkillTbl,bool)
	if self:init(true, 0) == false then
		--MyPrint("Glory6StrengthenArmyView init error")
    	return false
	end

	self:setHDPanelFlag(true)
	LuaController:call("doResourceByCommonIndex", 513, true)
	LuaController:call("doResourceByCommonIndex", 202, true)
	LuaController:call("doResourceByCommonIndex", 8, true)
	LuaController:call("doResourceByCommonIndex", 310, true)
	LuaController:call("doResourceByCommonIndex", 200, true)
	LuaController:call("doResourceByCommonIndex", 518, true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")

	local proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/Glory6StrengthenArmyView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		--MyPrint("Glory6StrengthenArmyView loadccb error")
		return false
	end
	self.ccbNode = nodeccb

	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    self:addChild(layer)
    self.m_layerColor = layer

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		self.ccbNode:setScale(2.4)
  		self.ccbNode:setAnchorPoint(0.5,1)
  	end

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

       ----MyPrint("Glory6StrengthenArmyView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

	self.m_armyId = armyId
	self.m_origonSkillTbl = origonSkillTbl
	self.isTransfer = bool
	local armyinfo = GlobalData:call("getArmyInfoById", tostring(self.m_armyId))
    if nil == armyinfo then
        return false
    end
    self.m_armyInfo = armyinfo
	self:initUI()

    return true
end

function Glory6StrengthenArmyView:initUI(  )
	self = tolua.cast(self,"PopupBaseView")
	local addHeight = self:call("getExtendHeight")
	if addHeight > 0 then
		self.m_layerColor:setPositionY(- addHeight)
		self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - addHeight)
		self.m_pScale9Sprite11:setPositionY(self.m_pScale9Sprite11:getPositionY() - addHeight / 2)
		self.m_pScale9Sprite11:setContentSize(cc.size(self.m_pScale9Sprite11:getContentSize().width,self.m_pScale9Sprite11:getContentSize().height + addHeight))
		self.node_armyProperty:setPositionY(self.node_armyProperty:getPositionY() - addHeight / 3 * 2)
		-- self.node_armyTop:setPositionY(self.node_armyTop:getPositionY() - addHeight / 2)
		self.m_pSprite13:setPositionY(self.m_pSprite13:getPositionY() - addHeight / 2)
		self.m_pSprite13:setContentSize(cc.size(self.m_pSprite13:getContentSize().width,self.m_pSprite13:getContentSize().height + addHeight))
		self.m_pSprite13_1:setPositionY(self.m_pSprite13_1:getPositionY() - addHeight / 2)
		self.m_pSprite13_1:setContentSize(cc.size(self.m_pSprite13_1:getContentSize().width,self.m_pSprite13_1:getContentSize().height + addHeight))
		self.m_pSprite13_2:setPositionY(self.m_pSprite13_2:getPositionY() - addHeight / 2)
		self.m_pSprite13_2:setContentSize(cc.size(self.m_pSprite13_2:getContentSize().width,self.m_pSprite13_2:getContentSize().height + addHeight))
		self.m_pSprite13_3:setPositionY(self.m_pSprite13_3:getPositionY() - addHeight / 2)
		self.m_pSprite13_3:setContentSize(cc.size(self.m_pSprite13_3:getContentSize().width,self.m_pSprite13_3:getContentSize().height + addHeight))
		self.node_armyBgImg:setPositionY(self.node_armyBgImg:getPositionY() - addHeight / 2)
		self.node_armyBgImg:setScale((self.node_armyBgContent:getContentSize().height + addHeight) / self.node_armyBgContent:getContentSize().height + 0.6)
		self.node_bgRight:setPositionY(self.node_bgRight:getPositionY() - addHeight)
		self.node_bgLeft:setPositionY(self.node_bgLeft:getPositionY() - addHeight)
		self.node_jineng:setPositionY(self.node_jineng:getPositionY() - addHeight / 3 * 2)
		self.node_army:setScale(self.node_armyBgImg:getScale() / 1.6 * 0.8)
		self.node_army:setPositionY(self.node_army:getPositionY() - addHeight / 3 * 2 + 30)
	end
	--armybody
	local armySprName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_armyId),"icon")..".png"
	--new_arms
	local new_arms = atoi(CCCommonUtilsForLua:call("getPropById",tostring(self.m_armyId),"new_arms"))
	-- --MyPrint("cjy armySprName ",armySprName)
	local armySpr = CCLoadSprite:createSprite(armySprName)
	if armySpr then
		self.node_armySpr:addChild(armySpr)
		armySpr:setAnchorPoint(cc.p(0.5,0))
		if new_arms >= 1 then
			armySpr:setScale(0.8)
			self.m_soldierBg:setVisible(false)
		end
	end
	armySprName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_armyId),"name")
	self.txt_armyName:setString(getLang(armySprName))

	self.spr_skillBg1:setVisible(false)
	self.spr_skillBg2:setVisible(false)
	self.spr_skillBg3:setVisible(false)
	self.spr_skillBg4:setVisible(false)

	local skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_origonSkillTbl[1]),"icon")..".png"
	if skillPicName then
		self.node_skillSpr1:addChild(CCLoadSprite:createSprite(skillPicName))
		self.node_skillSpr1:setScale(1.2)
	end
	skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_origonSkillTbl[2]),"icon")..".png"
	if skillPicName then
		self.node_skillSpr2:addChild(CCLoadSprite:createSprite(skillPicName))
		self.node_skillSpr2:setScale(1.2)
	end
	skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_origonSkillTbl[3]),"icon")..".png"
	if skillPicName then
		self.node_skillSpr3:addChild(CCLoadSprite:createSprite(skillPicName))
		self.node_skillSpr3:setScale(1.2)
	end
	skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_origonSkillTbl[4]),"icon")..".png"
	if skillPicName then
		self.node_skillSpr4:addChild(CCLoadSprite:createSprite(skillPicName))
		self.node_skillSpr4:setScale(1.2)
	end

	--添加技能满级图标
	for i=1,4 do
		self["maxSpr"..i] = CCLoadSprite:createSprite("TxtMax.png")
        self["maxSpr"..i]:setPositionY(- self["maxSpr"..i]:getContentSize().height*0.2)
        self["node_skillSpr"..i]:addChild(self["maxSpr"..i])
        self["maxSpr"..i]:setVisible(false)
		
	end


	--skillcontent
	local lablePosX = 0	
	local lablePosY = 0	
	local labelText = ""
	for i=0,7 do
		labelText = ""
		if i == 0 then
			labelText = getLang("105034")..":"..string.format("%.1f",self.m_armyInfo:getProperty("power"))
		elseif i == 1 then
			labelText = getLang("103600")..":"..self.m_armyInfo:getProperty("attack")
		elseif i == 2 then
			labelText = getLang("103601")..":"..self.m_armyInfo:getProperty("defence")
		elseif i == 3 then
			labelText = getLang("103605")..":"..self.m_armyInfo:getProperty("health")
		elseif i == 4 then
			labelText = getLang("103602")..":"..self.m_armyInfo:getProperty("speed")
		elseif i == 5 then
			labelText = getLang("103604")..":"..math.floor(ArmyController:call("getInstance"):call("getLoad",self.m_armyInfo))
		elseif i == 6 then
			local armyRange = self.m_armyInfo:getProperty("range") / 10
			armyRange = math.max(1,armyRange)
			labelText = getLang("103603")..":"..armyRange
		elseif i == 7 then
			labelText = getLang("103606")..":"..string.format("%.2f",self.m_armyInfo:getProperty("upkeep"))
		end
		lablePosX = i % 2 * 300
		lablePosY = math.floor(i / 2) * -35
		-- --MyPrint("cjy lablePosX ",lablePosX,lablePosY)
		self:addLabel(labelText,18,cc.c3b(206,196,151),lablePosX,lablePosY)
	end

	--解锁条件
	local p6_unlock_Dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", self.m_armyId, "p6_unlock_Dialog")
	if p6_unlock_Dialog and p6_unlock_Dialog ~= "" then
		local building_position = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", self.m_armyId, "building_position") 
		if atoi(building_position) > 0 then
			building_position = "(" .. building_position .. "%)"
		else
			building_position = ""
		end
		self.m_unlockTxt:setString(getLang(p6_unlock_Dialog, building_position))
	end

	self:refreshView()
	
end

function Glory6StrengthenArmyView:addLabel(labelText,fontSize,color3b,posX,posY)
	local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
	label:setColor(color3b)
	label:setAnchorPoint(0,0)
	self.node_armyPropertyList:addChild(label)
	label:setPosition(cc.p(posX,posY))
	return label:getContentSize().height
end
function Glory6StrengthenArmyView:refreshView()
	for i = 1, 4 do
		local skillName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_origonSkillTbl[i]),"name")
		
		local sInfo = Glory6Manager.armyData[self.m_origonSkillTbl[i]]
		local skillLv = sInfo.level
		if not self.isTransfer then 
			skillLv = skillLv + sInfo.effectLv
		end
		local txt_armySkill = "txt_armySkill"..i
		self[txt_armySkill]:setString(string.format("Lv.%d %s", skillLv, getLang(skillName)))

		local spr_jiantou = "spr_jiantou"..i
		self[spr_jiantou]:setVisible(false)

		local m_change = "m_change"..i
		self[m_change]:setVisible(false)

		local m_changeBG = "m_changeBG"..i
		self[m_changeBG]:setVisible(false)

		self["maxSpr"..i]:setVisible(Glory6Manager.getStrenType(tonumber(Glory6Manager.armyData[self.m_origonSkillTbl[i]].nowSkillId)) == StrenType.TopMax)
	end

    local timeDelta = 0.2
    local moveDeltaY1 = 8
    local moveDeltaY2 = 0
    local moveDeltaX = 37
    local repeatTime = 2

    for i = 1, 4 do
    	if Glory6Manager.getStrenType(tonumber(Glory6Manager.armyData[self.m_origonSkillTbl[i]].nowSkillId)) == StrenType.normal then
			local sprName = "spr_jiantou"..i
			local m_change = "m_change"..i
			local m_changeBG = "m_changeBG"..i
			local moveUp = cc.MoveTo:create(timeDelta, ccp(moveDeltaX, moveDeltaY1))
			local moveDown = cc.MoveTo:create(timeDelta, ccp(moveDeltaX, moveDeltaY2))
	    	local delay = cc.DelayTime:create(timeDelta)
	    	local scale1 = cc.ScaleTo:create(timeDelta,0.8)
	    	local scale2 = cc.ScaleTo:create(timeDelta,0.7)

			local sequence = cc.Sequence:create(moveUp, moveDown, delay)
			local sequence2 = cc.Sequence:create(scale1,scale2,delay)

			if self.isTransfer then
				self[m_changeBG]:setVisible(true)
				self[m_change]:setVisible(true)
				self[sprName]:setVisible(false)
				self[m_change]:runAction(cc.Repeat:create(sequence2 , repeatTime))
			else
				self[sprName]:setVisible(true)
				self[m_change]:setVisible(false)
				self[sprName]:runAction(cc.Repeat:create(sequence , repeatTime))
			end			
    	end
    end
    
end
function Glory6StrengthenArmyView:onEnter()
	self:refreshView()
	UIComponent:call("showPopupView", 4)
	--MyPrint("Glory6StrengthenArmyView:onEnter")
	self = tolua.cast(self, "PopupBaseView")
	if self.isTransfer then
		self:setTitleName(getLang("101727"))
	else
		self:setTitleName(getLang("5000030"))
	end
	local t = tolua.cast(self, "cc.Node")
	local function onRefresh( ref )
		self:refreshView()
	end
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_strengthen_ChangeData")
end

function Glory6StrengthenArmyView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_strengthen_ChangeData")
end

function Glory6StrengthenArmyView:onTouchBegan(x, y)
	local clickSkillIndex = 0
	if isTouchInside(self.spr_skillBg1,x,y) then
		clickSkillIndex = 1
	elseif isTouchInside(self.spr_skillBg2,x,y) then
		clickSkillIndex = 2
	elseif isTouchInside(self.spr_skillBg3,x,y) then
		clickSkillIndex = 3
	elseif isTouchInside(self.spr_skillBg4,x,y) then
		clickSkillIndex = 4
	end
	if clickSkillIndex > 0 then
		local origionSkillId = self.m_origonSkillTbl[clickSkillIndex]
		MyPrint("cjy origionSkillId ",origionSkillId)
        
		local lua_path = "game.Glory6.Glory6StrengthenPopupView"
		if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
			 lua_path = "game.Glory6.Glory6StrengthenPopupView_v2025"
		end 
		
	    package.loaded[lua_path] = nil
	    require(lua_path)
		local view = require(lua_path):create(self.m_armyId,origionSkillId,self.isTransfer)
	    PopupViewController:addPopupView(view)
	end
	return true
end

function Glory6StrengthenArmyView:onTouchMoved(x, y)
end

function Glory6StrengthenArmyView:onTouchEnded(x, y)
end

return Glory6StrengthenArmyView

