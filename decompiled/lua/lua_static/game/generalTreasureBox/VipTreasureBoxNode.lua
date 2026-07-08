local VipTreasureBoxNode = class("VipTreasureBoxNode", function()
        return CCLayer:create()
    end
)

VipTreasureBoxNode.__index = VipTreasureBoxNode

local PANEL_TURN_STEP_0 = 0
local PANEL_TURN_STEP_1 = 1
local PANEL_TURN_STEP_2 = 2
local PANEL_TURN_STEP_3 = 3
local PANEL_TURN_STEP_4 = 4
local PANEL_TURN_STEP_END = 5

function VipTreasureBoxNode:create(params)
	local view = VipTreasureBoxNode.new()
	if view:initView(params) == false then
		return nil
	end

  	return view
end

function VipTreasureBoxNode:initView(params)
	local  proxy = cc.CCBProxy:create()
	
	local ccbiURL = "ccbi/VipTreasureBoxNode.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	if nodeccb == nil then
		Dprint("VipTreasureBoxNode loadccb error")
		return false
	end

	self.ccbNode = nodeccb
	self:addChild(nodeccb)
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
    -- local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    -- if touchif ~= nil then
    --     -- touchif:setTouchEnabled(true)
    --     local dic1 = CCDictionary:create()
    --     dic1:setObject(CCBool:create(true),"1")
    --     touchif:comFunc("setTouchEnabled", dic1)

    --     print("ActivityInfoView_Olympic_plus:registerScriptTouchHandler")
    -- end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(true)

    local curSize = nodeccb:getContentSize()
	local descNode = callItSelfCallFunc(CommonItemDescNode, "create", "", "", false)
	-- local node = tolua.cast(descNode, "cc.Node")
	descNode:setPosition(curSize.width*0.5, curSize.height*0.5)
	self.ccbNode:addChild(descNode)
	self.descNode = descNode
	descNode:setVisible(false)

	self.m_nodeLight:setVisible(false)
	self.type = params.type

	self.actionNode = CCNode:create()
	self:addChild(self.actionNode)
	self.m_turnState = PANEL_TURN_STEP_0
	self.m_clickBtn_Quick:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.m_btnShare, getLang("107098"))
	if self.type == 2 then
		self.m_btnShare:setVisible(false)
		-- 107098
		self:initPanelDataWidthStr(params.itemListStr)
	end
    return true
end

function VipTreasureBoxNode:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.05, false)
end

function VipTreasureBoxNode:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function VipTreasureBoxNode:onShareClick()
	if self.m_turnState == PANEL_TURN_STEP_0 and self.hasData then
		local isInAlliance =GlobalData:comFunc("getPlayerInfo", 0):comFunc("isInAlliance",0):getValue()
  		if not isInAlliance then
  			LuaController:flyHint("", "", getLang("106204"))
  			return
  		end
  		
		local itemListStr = nil
		for key, itemData in pairs(self.panelItemData) do
			local itemStr = ""
			local hasGot = "0"
			if itemData.hasGot then
				hasGot = "1"
			end
			itemStr = ""..itemData.id.."X"..itemData.num.."X"..hasGot

			if itemListStr then
				itemListStr = itemListStr.."|"..itemStr
			else
				itemListStr = itemStr
			end
		end
		--callItSelfCallFunc(ChatController, "shareVIPGiftBoxResault", itemListStr, 1)
		ChatController:call("shareVIPGiftBoxResault", itemListStr, 1)
		LuaController:flyHint("", "", getLang("111137"))
	end
end

function VipTreasureBoxNode:initPanelDataWidthStr(str)
	local rewardData = {}
	local tbl = string.split(str, "|")

	-- 21000,1,0|21000,1,0|21000,1,0|21000,1,0|21000,1,0
	for key, itemStr in pairs(tbl) do
		local tmp = string.split(itemStr, "X")
		rewardData[key] = {}
		rewardData[key].id = tmp[1]
		rewardData[key].num = tmp[2]
		rewardData[key].hasGot = false
		if tmp[3] == "1" then
			rewardData[key].hasGot = true
		end
	end
	self:initPanelData(rewardData)
end

function VipTreasureBoxNode:initPanelData(rewardData)
	self.actionNode:stopAllActions()
	self.m_turnState = PANEL_TURN_STEP_0
	self.m_nodeLight:setVisible(false)
	self.hasData = true
	self.panelItemData = rewardData
	for i = 1, #rewardData do
		local reward = rewardData[i]
		local m_picNode = self["m_picNode"..i]
		m_picNode:removeAllChildren(true)
		CCCommonUtilsForLua:createGoodsIcon(tonumber(rewardData[i].id), m_picNode, CCSize(108, 108))
		self["m_numText"..i]:setString(rewardData[i].num)
		self["m_node"..i]:getChildByTag(2):setVisible(reward.hasGot)
		if reward.hasGot then
			CCCommonUtilsForLua:setSpriteGray(m_picNode:getChildByTag(GOODS_ICON_TAG), true)
			CCCommonUtilsForLua:setSpriteGray(m_picNode:getChildByTag(GOODS_BG_TAG), true)
			self["m_hasGotSign"..i]:setVisible(true)
		else
			CCCommonUtilsForLua:setSpriteGray(m_picNode:getChildByTag(GOODS_ICON_TAG), false)
			CCCommonUtilsForLua:setSpriteGray(m_picNode:getChildByTag(GOODS_BG_TAG), false)
			self["m_hasGotSign"..i]:setVisible(false)
		end
		-- CCCommonUtilsForLua:setSpriteGray(self["m_picNode"..i]:getChildByTag(GOODS_BG_TAG), isGray)
		-- CCCommonUtilsForLua:setSpriteGray(self["m_picNode"..i]:getChildByTag(GOODS_ICON_TAG), isGray)
	end
end

function VipTreasureBoxNode:onTouchBegan(x, y)
	self.touchType = 0
	if not self.hasData then
		return false
	end
	if self.m_clickBtn_Quick:isVisible() and touchInside(self.m_clickBtn_Quick, x, y) then
		self:onSkipClick()
		return true
	end

	if self.m_turnState > PANEL_TURN_STEP_0 then
		return
	end

	for i = 1, 12 do
		local nodeBg = self["m_node"..i]:getChildByTag(1)
		if touchInside(nodeBg, x, y) then
			self.touchType = i
			-- local descNode = tolua.cast(self.descNode, "cc.Node")
			local descNode = self.descNode
			descNode:setVisible(true)
			local name = CCCommonUtilsForLua:getPropById(self.panelItemData[i].id, "name")
			local content = CCCommonUtilsForLua:getPropById(self.panelItemData[i].id, "description")
			callItSelfCallFunc(self.descNode, "setItemNameAndContent", getLang(name), getLang(content))
			return true
		end
	end
	return false
end

function VipTreasureBoxNode:onTouchMoved(x, y)
end

function VipTreasureBoxNode:onTouchEnded(x, y)
	if self.touchType > 0 then
		-- local descNode = tolua.cast(self.descNode, "cc.Node")
		local descNode = self.descNode
		descNode:setVisible(false)
	end
end

local maxSpeedOneSecond = 13
function VipTreasureBoxNode:onSkipClick()
	self:showPlateResult(1)
end

function VipTreasureBoxNode:showPlateResult(result)
	self.m_clickBtn_Quick:setVisible(false)
	-- self.m_randomSpr:setVisible(false)
	self.m_turnState = PANEL_TURN_STEP_END
	self.m_speed = 0
	local delay1 = cc.DelayTime:create(0.2)
	local function turnEnded1()
		self._callBackFunc(result)
	end
	local fun1 = cc.CallFunc:create(turnEnded1)
	local delay2 = cc.DelayTime:create(2)
	local function turnEnded2()
  		self.m_turnState = PANEL_TURN_STEP_0
		self.m_nodeLight:setVisible(false)
		-- self.m_randomSpr:setVisible(true)
	end
	local fun2 = cc.CallFunc:create(turnEnded2)
	local action = cc.Sequence:create(delay1,fun1, delay2, fun2)
    self.actionNode:runAction(action)
    self:setItemNodeHight(self.itemIndexTbl[self.resultIndex])
    -- self.m_bigParticleNode:setScale(2)
    self:showParticle(self.m_bigParticleNode, "VIPacket_")

	-- self:showParticle(self.m_bigParticleNode, "NorPaBig_")
	
	-- self:showParticle(self.m_smallParticleNode, "NorPaSma_")
	-- self.m_smallParticleNode:setPosition(self["m_node"..self.itemIndexTbl[self.resultIndex]]:getPosition()))
end

function VipTreasureBoxNode:setItemNodeHight(index)
	self.m_nodeLight:setPosition(self["m_node"..index]:getPosition())
end

function VipTreasureBoxNode:update(dt)
	if self.m_turnState == PANEL_TURN_STEP_0 then
		return
	end

	if self.m_turnState == PANEL_TURN_STEP_1 then
		if self.m_speed < maxSpeedOneSecond then
			self.m_speed = self.m_speed + dt * maxSpeedOneSecond
		else
			self.m_speed = maxSpeedOneSecond
			self.m_turnState = PANEL_TURN_STEP_2
			self.turnDelayTime = 0
		end
	elseif self.m_turnState == PANEL_TURN_STEP_2 then
		if self.turnDelayTime > 1 then
			if self.resultIndex then
				self.m_turnState = PANEL_TURN_STEP_3
			elseif self.turnDelayTime > 10 then
				self.m_turnState = PANEL_TURN_STEP_0
				self:showPlateResult(0)
			end
		end
		self.turnDelayTime = self.turnDelayTime + dt
	elseif self.m_turnState == PANEL_TURN_STEP_3 then
		-- 计算当前位置满圈后再加一圈，然后+目标值-当前位置，
		local maxCount
		if self.itemNums > 8 then
			maxCount = self.itemNums * 3
		elseif self.itemNums > 4 then
			maxCount = self.itemNums * 6
		else
			maxCount = self.itemNums * 10
		end
		self.distance = maxCount + self.resultIndex - self.curIndex
		self.speed_offset = self.distance/8
		self.m_speed = self.speed_offset * 4
		-- s = 1/2*a*t*t  t= 4
		self.m_turnState = PANEL_TURN_STEP_4
	elseif self.m_turnState == PANEL_TURN_STEP_4 then
		if self.m_speed > 0 and self.distance > 0 then
			self.m_speed = self.m_speed - self.speed_offset * dt
			self.distance = self.distance - self.m_speed * dt
		else
			self:showPlateResult(1)
			return
		end
	end

	self.curIndex = self.curIndex + self.m_speed*dt
	local curNum = math.floor(self.curIndex) % self.itemNums
	if curNum == 0 then
		curNum = self.itemNums
	end
	self:setItemNodeHight(self.itemIndexTbl[curNum])
end

function VipTreasureBoxNode:startTurnPanel(callBackFunc)
	self.m_speed = 0
	self.m_turnState = PANEL_TURN_STEP_1
	self.itemIndexTbl = {}
	for key, itemData in pairs(self.panelItemData) do
		if not itemData.hasGot then
			self.itemIndexTbl[#self.itemIndexTbl+1] = key
		end
	end
	self.itemNums = #self.itemIndexTbl
	self.curIndex = 1
	self:setItemNodeHight(self.itemIndexTbl[1])
	self.resultIndex = nil
	self._callBackFunc = callBackFunc
	self.m_nodeLight:setVisible(true)
	-- self.m_randomSpr:setVisible(true)

end

function VipTreasureBoxNode:setTurnResult(index)
	for key, itemIndex in pairs(self.itemIndexTbl) do
		if index == itemIndex then
			self.resultIndex = key
		end
	end

	if self.resultIndex then
		self.m_clickBtn_Quick:setVisible(true)
		if self.itemNums == 1 then
			self:showPlateResult(1)
		end
	end
end

function VipTreasureBoxNode:showParticle(node, name)
	node:removeAllChildren(true)
    if nil~= node then
        for i=1,3 do
            -- local dic1 = CCDictionary:create()
            -- dic1:setObject(CCString:create(tostring("particle/Capacity_"..string.format(i))), "1")
            -- local particle1= LuaController:comFunc("createParticleForLua", dic1)
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/"..name..i)
            if nil ~= particle1 then
              	-- particle1:setScale(0.5)
                node:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function VipTreasureBoxNode:setShareVisible(beVisible)
	self.m_btnShare:setVisible(beVisible)
end

return VipTreasureBoxNode