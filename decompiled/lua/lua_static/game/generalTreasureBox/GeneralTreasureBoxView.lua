GeneralTreasureBoxLuaView = GeneralTreasureBoxLuaView or {}
ccb["GeneralTreasureBoxLuaView"] = GeneralTreasureBoxLuaView

package.loaded["game.generalTreasureBox.GeneralTreasureBoxController"] = nil
require "game.generalTreasureBox.GeneralTreasureBoxController"

GeneralTreasureBoxView = class("GeneralTreasureBoxView",
    function()
        return PopupBaseView:create()
    end
)
GeneralTreasureBoxView.__index = GeneralTreasureBoxView

local PI = 3.1415926

local maxPlateNum = 12
local oneCircleDegree = 360
local oneCircleRadius = 260
local angle = 0
local waittime = 0

local PLATE_TURN_STEP_0 = 0
local PLATE_TURN_STEP_1 = 1
local PLATE_TURN_STEP_2 = 2
local PLATE_TURN_STEP_3 = 3
local PLATE_TURN_STEP_4 = 4
local PLATE_TURN_STEP_END = 5
local SELECT_ITEM_NUM_ACK_MSG = "GeneralTreasureBoxView_SelectItemNum"
local function touchInside(touchnode, x, y)
    if nil ~= touchnode:getParent() then
        local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = touchnode:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == true then
            return true
        end
    end
    return false
end

function GeneralTreasureBoxView:create(dict)
	local view = GeneralTreasureBoxView.new()
	if view:initView(dict["itemId"]) == false then
		return false
	end

	PopupViewController:addPopupInView(view, false)
  	return true
end

function GeneralTreasureBoxView:initView(itemId)
	if self:init(true, 0) == false then
		-- print("GeneralTreasureBoxView init error")
    	return false	
	end

	MyPrint("GeneralTreasureBoxView:initView : " .. itemId)
	self.itemId = itemId
	self:setHDPanelFlag(true)
    self:setTitleName(getLang("164518"))
    self.bIsBatchOpenOn = CCCommonUtilsForLua:isFunOpenByKey("lucky_box")

	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)

	m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	-- self:onResolveCCBCCControlSelector()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/GeneralTreasureBoxView.ccbi"
  	
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
  	-- local nodeccb = CCBReaderLoad(ccbiURL,proxy,GeneralTreasureBoxLuaView)
	if nodeccb == nil then
		-- print("GeneralTreasureBoxView loadccb error")
		return false
	end
	-- self:onAssignCCBMemberVariable()
	local realSize = getWinSize()
	local screenSize
	if m_bIsPad then
		screenSize = CCSize(realSize.width/2.4, realSize.height/2.4)
		nodeccb:setScale(2.4)
  		nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
  		nodeccb:setAnchorPoint(0.5, 0.5)
	else
		screenSize = CCSize(realSize.width, realSize.height)
  		nodeccb:setPosition(0, (realSize.height-852))
  		nodeccb:setAnchorPoint(0.5, 0.5)
	end
	dump(screenSize)
	self:setContentSize(realSize)

	local curSize = nodeccb:getContentSize()

	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
	layer:setContentSize(realSize)
	self:addChild(layer)
  	self:addChild(nodeccb)
  	self.nodeccb = nodeccb

	-- local descNode = CommonItemDescNode:create()
	local descNode = callItSelfCallFunc(CommonItemDescNode, "create", "", "", false)
	-- local node = tolua.cast(descNode, "cc.Node")
	descNode:setPosition(curSize.width*0.5, curSize.height*0.5)
	self.baseNode:addChild(descNode)
	self.descNode = descNode
	descNode:setVisible(false)

  	-- nodeccb:setPosition(realSize.width /2, realSize.height/2)
  	-- 屏幕适配
  	local offsetY = screenSize.height - curSize.height
	self.m_bottomNode:setPositionY(0 - offsetY)
	-- self.m_middleNode:setPositionY(110 - offsetY)
	-- 圆盘大小
	local turnNodeSize = self.m_turnNode:getContentSize()
	local wallNodePosY = self.m_turnNode:getPositionY() - turnNodeSize.height
	local wallNodeOffset = 40
	if m_bIsPad then
		self.m_turnBaseNode:setScale(0.6)
		turnNodeSize = CCSize(turnNodeSize.width, turnNodeSize.height*0.8)
		self.m_turnNode:setContentSize(turnNodeSize)
		wallNodePosY = self.m_turnNode:getPositionY() - turnNodeSize.height * 0.8
		wallNodeOffset = 0
		self.m_middleNode:setScale(0.9)
	else
		self.m_turnBaseNode:setScale(0.95)
		if screenSize.height <= 1000 then
			self.m_turnBaseNode:setScale(0.86)
			turnNodeSize = CCSize(turnNodeSize.width, turnNodeSize.height*0.9)
			self.m_turnNode:setContentSize(turnNodeSize)
			wallNodePosY = self.m_turnNode:getPositionY() - turnNodeSize.height * 0.9
		end
	end

	self.m_wallNode:setPositionY(wallNodePosY - wallNodeOffset)
	self.m_middleNode:setPositionY(wallNodePosY - wallNodeOffset)

  	self.plateState = PLATE_TURN_STEP_0
  	self:initCCBData()

	self.ccbNode = nodeccb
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
        -- touchif:setTouchEnabled(true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        -- print("ActivityInfoView_Olympic_plus:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.autoOpenBox = false

	self.descNodeHightPos = cc.p(curSize.width*0.5, self.m_turnNode:getPositionY() - turnNodeSize.height*0.5)
	self.descNodeLowPos = cc.p(curSize.width*0.5, self.m_middleNode:getPositionY() - 150)

	self.newTypeBox = CCCommonUtilsForLua:isFunOpenByKey("box_ordinary_money")

	self.m_getMoreLabel:setString(getLang("102153"))
	
	self.m_newTypeNode:setVisible(false)
	self.curTypeIndex = 1

	-- 加载动态资源
	local zipName = "activity_ad_2"
	local plistName= "_alpha_activity_ad_2.plist"
	local spr = createDynamicResSpr(zipName, plistName, "genBoxCenterBox.png", "Common/Common_7.plist", "daily_shortmen.png")
	self.m_turnBgSprite1:addChild(spr,100000)
	self.m_turnBgSprite1:setVisible(false)

	for i = 3, 4 do
		local particle = ParticleController:call("createParticle", "Collection_Loop_"..i, {0, 0})
		self.m_turnBgSprite1:addChild(particle)
	end

	local spr1 = createDynamicResSpr(zipName, plistName, "genBoxGoldBtn.png", "Common/Common_2.plist", "button_dark.png")
	self.m_typeBtnSpr1:addChild(spr1,100000)

	local spr2 = createDynamicResSpr(zipName, plistName, "genBoxItemBtn.png", "Common/Common_2.plist", "button_dark.png")
	self.m_typeBtnSpr2:addChild(spr2,100000)
	self.firstIn = true
	self.m_helpBtn:setVisible(self:isBatchOpenOn())
	return true
end

-- 刷新函数
function GeneralTreasureBoxView:refreshRewardData(ref)
	MyPrint("GeneralTreasureBoxView:refreshRewardData ~~")
	self.getResult = true
	self.m_clickBtn_Quick:setVisible(true)
	-- 选中索引
	self.selectPlateNum = GenTreasureBoxController.getCurTurnItemIndex()
	self.selectPlateAngle = ((self.selectPlateNum-1) * oneCircleDegree / self.plateNum)
	dump(self.selectPlateNum, "result num is curNum")
end

function GeneralTreasureBoxView:onEnter()
	self.m_entryId = self.actionNode:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)

	local function onGetCmdBack( ref )
		self:initPanelData()
    end

    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onGetCmdBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "getGenTreasureBoxReward")

	local function onGetUseToolsBack(ref)
		self:refreshRewardData(ref)
	end
	local handler = t:registerHandler(onGetUseToolsBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_back_treasure_box_use_item")
	
	GenTreasureBoxController.initReward(self.itemId)
	registerScriptObserver(self, self.onUseToolSelectBack, SELECT_ITEM_NUM_ACK_MSG)
end

function GeneralTreasureBoxView:onExit()
	self.actionNode:getScheduler():unscheduleScriptEntry(self.m_entryId)

	CCSafeNotificationCenter:unregisterScriptObserver(self, "getGenTreasureBoxReward")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_back_treasure_box_use_item")
	unregisterScriptObserver(self, SELECT_ITEM_NUM_ACK_MSG)
end

function GeneralTreasureBoxView:onHelpBtnClick()
	CCCommonUtilsForLua:call("flyText",getLang("176181"))
end

--批量使用道具确认操作
function GeneralTreasureBoxView:onUseToolSelectBack( dict )
	dump("GeneralTreasureBoxView:onUseToolSelectBack+++")
	local tbl = dictToLuaTable(dict)
	if tbl.num then
		self:startPanelRun(tbl.num)
	end
end

function GeneralTreasureBoxView:checkCCBNode(nodeName, nameType)
	if nil ~= GeneralTreasureBoxLuaView[nodeName] then
		self[nodeName] = tolua.cast(GeneralTreasureBoxLuaView[nodeName], nameType)
	end
	if nil == self[nodeName] then
		-- print("GeneralTreasureBoxView "..nodeName.." error")
		return false
	end
end

-- 获取ccb中变量
function GeneralTreasureBoxView:onAssignCCBMemberVariable()
	
	self:checkCCBNode("m_clickBtn_Once", "cc.ControlButton")
	self:checkCCBNode("m_clickBtn_serial", "cc.ControlButton")
	self:checkCCBNode("m_clickBtn_Quick", "cc.Node")

	self:checkCCBNode("m_descKeyNum", "cc.Label")
	self:checkCCBNode("m_descKeyTxt", "cc.Label")
	self:checkCCBNode("m_descBoxTxt", "cc.Label")

	self:checkCCBNode("baseNode", "cc.Node")
	self:checkCCBNode("m_turnNode", "cc.Node")
	self:checkCCBNode("m_turnBaseNode", "cc.Node")
	self:checkCCBNode("m_middleNode", "cc.Node")
	self:checkCCBNode("m_bottomNode", "cc.Node")
	self:checkCCBNode("m_turnCenterNode", "cc.Node")
	self:checkCCBNode("m_wallNode", "cc.Node")

	self:checkCCBNode("m_descSpriteNode", "cc.Node")
	self:checkCCBNode("m_turn_light", "cc.Node")

	for i = 1, 4 do
		self:checkCCBNode("m_rotaLine"..i, "cc.Sprite")
	end
end

-- 获取按钮消息
function GeneralTreasureBoxView:onResolveCCBCCControlSelector()
    GeneralTreasureBoxLuaView.onClickBtn_Once = function()
        self:onClickBtn_Once()
    end

    GeneralTreasureBoxLuaView.onClickBtn_Serial = function()
        self:onClickBtn_Serial()
    end

    -- GeneralTreasureBoxLuaView.onClickBtn_Quick = function()
    --     self:onClickBtn_Quick()
    -- end
end

function GeneralTreasureBoxView:onClickBtn_Once()
	self.rewardTipType = nil
	self.turnRoundDirection = 1
	self:startPanelRun()
	
	-- callItSelfCallFunc(ToolController, "useTool", tonumber("210507"), 1, true, false)
end

--是否使用批量开启
function GeneralTreasureBoxView:isBatchOpenOn( )
	return self.bIsBatchOpenOn
end

--修改“批量开启”、“连续开启”按钮
function GeneralTreasureBoxView:changeSerialBtnName( )
	if self:isBatchOpenOn() then 
		CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("176147")) --批量开启
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("164516")) --连续开启
	end
end

function GeneralTreasureBoxView:onClickBtn_Serial()
	dump("GeneralTreasureBoxView:onClickBtn_Serial+++")
	self.rewardTipType = nil
	if not self:isBatchOpenOn() then  -- “连续开启”
		self.turnRoundDirection = 1
		if not self.autoOpenBox then
			-- 收到服务器数据，才可以
			if not self:startPanelRun() then
				return
			end
			CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("108532"))
		else
			CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("164516"))
		end
		self.autoOpenBox = not self.autoOpenBox

	else --“批量开启”
		-- id 210920|211087|211089|211187|211188|211317|211331
		dump("batch open+++") 
		self.rewardTipType = 1
		self.turnRoundDirection = 1
		local openItemNum = 0
		local boxnum, keynum, keyId = GenTreasureBoxController.getItemCount(self.itemId)
		if self.newTypeBox and self.curTypeIndex == 2 then 
			--使用金币开启
			dump("gold open+++")
			local curGold = GlobalDataCtr.getPlayerGold()
			local needGold = GenTreasureBoxController.needGold
			if curGold and needGold and curGold >= needGold and needGold > 0 then  
				openItemNum = math.floor(curGold/needGold)
				if openItemNum > boxnum then 
					openItemNum = boxnum
				end
			end
		else
			--使用钥匙开启
			dump("boxid="..self.itemId..",key id="..keyId)
			openItemNum = keynum
			if keynum > boxnum then 
				openItemNum = boxnum
			end
		end
		
		dump(openItemNum,"openItemNum+++")
		if openItemNum > 0 then 
			local maxOpen = GenTreasureBoxController.getMaxBatchOpenCount()
			dump(maxOpen,"maxOpen+++")
			if maxOpen and maxOpen > 0 and openItemNum > maxOpen then 
				openItemNum = maxOpen
			end
			local params = {}
			params.maxNum = openItemNum
			params.messagePosted = SELECT_ITEM_NUM_ACK_MSG 
			params.ackQuestionTip = getLang("176148") --176148=领主大人，你要使用幸运宝箱吗?
			local UseItemSelectView = Drequire("game.CommonPopup.UseItemSelectView")
		    local view = UseItemSelectView:create(params)
			PopupViewController:addPopupView(view)
		else
			if GenTreasureBoxController.canLottery(self.itemId) == false then
				MyPrint(" canLottery = false+++")
				if self.newTypeBox and self.curTypeIndex == 1 then
					self:showBoxGetTip()
				else
					LuaController:flyHint("", "", getLang("164607"))
				end
			end
		end
	end
end

function GeneralTreasureBoxView:onClickBtn_Quick()
	if self.getResult 
		and (self.plateState > PLATE_TURN_STEP_0 and  self.plateState < PLATE_TURN_STEP_END)
		then
		self:showPlateResult()
	end
end

function GeneralTreasureBoxView:initCCBData()
	-- 初始化盘子上的控件
	self.actionNode = CCNode:create()
	self:addChild(self.actionNode)
	self.plateNodeTbl = {}
	self.m_turnCenterNode:setVisible(true)
	for i = 1, maxPlateNum do
		local plateNode = CCNode:create()
		self.plateNodeTbl[i] = plateNode
		self.m_turnCenterNode:addChild(self.plateNodeTbl[i])
		local bg = CCLoadSprite:createSprite("TreasureBoxItemBg.png")
		plateNode:addChild(bg)
		self.itemBgSize = bg:getContentSize()
		-- bg:setScale(2)
		bg:setTag(1)
		plateNode:setVisible(false)
		local node = CCNode:create()
		plateNode:addChild(node)
		node:setTag(2)
		-- local txt = cc.Label:createWithSystemFont("index_"..i,"Helvetica",24,cc.size(0.0,0))
		-- txt:setTag(2)
		-- plateNode:addChild(txt)
	end

	-- 待修改
	CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_Once, getLang("164515"))
	self:changeSerialBtnName()
	self.m_clickBtn_Quick:setVisible(false)
	self:setBoxNumText()

end

function GeneralTreasureBoxView:initPanelData()
	local rewardData = GenTreasureBoxController.getReawrdData()
	num = #rewardData
	dump(rewardData)
	self.plateState = PLATE_TURN_STEP_0
	angle = 0 
	-- 初始化显隐
	num = num > maxPlateNum and maxPlateNum or num
	for i = 1, maxPlateNum do
		local plateNode = self.plateNodeTbl[i]
		plateNode:setVisible(i <= num)
	end

	-- 计算间隔
	local angle = oneCircleDegree / num
	-- dump(angle is)
	local x = 0;
	local y = 0;
	for i = 1, num do
		local angle1 = angle * (num - i + 1) * PI / 180
		x = math.sin(angle1) * oneCircleRadius
		y = math.cos(angle1) * oneCircleRadius
		local plateNode = self.plateNodeTbl[i]
		plateNode:setPosition(ccp(x, y))
		
		local bgSpr = plateNode:getChildByTag(1)
		local IconNode = plateNode:getChildByTag(2)
		IconNode:removeAllChildren(true)

		local itemInfo = {}
		itemInfo.color = CCCommonUtilsForLua:getPropById(rewardData[i].id, "color")
		local colorBg = CCLoadSprite:createSprite("color_c_"..itemInfo.color..".png")
		IconNode:addChild(colorBg)
		colorBg:setScale(1.08)

		-- itemInfo.icon = CCCommonUtilsForLua:getPropById(rewardData[i].id, "icon")
		-- local sprIcon = CCLoadSprite:createSprite(itemInfo.icon..".png")
		-- IconNode:addChild(sprIcon)
		CCCommonUtilsForLua:createGoodsIcon(tonumber(rewardData[i].id), IconNode, CCSize(88, 88) )
		-- 蛋疼的不同底框，所以手动取消
		IconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)

		local numBg = CCLoadSprite:createSprite("frame_02png.png")
		IconNode:addChild(numBg)
		numBg:setPosition(0, 0 - self.itemBgSize.height*0.3)
		numBg:setScale(0.7)
		numBg:setOpacity(155)
		local numTxt = cc.Label:createWithSystemFont(rewardData[i].num, "Helvetica", 24, cc.size(0.0,0))
		IconNode:addChild(numTxt)
		-- numTxt:setString("第"..i)
		numTxt:setColor(cc.c3b(167, 127, 55))
		numTxt:setPosition(0,  0 - self.itemBgSize.height * 0.3)
	end
	self.plateNum = num

	if self.newTypeBox then
		if GenTreasureBoxController.needGold and GenTreasureBoxController.needGold > 0 then
			self.needGold = GenTreasureBoxController.needGold
		else
			self.newTypeBox = false
		end
	end
	-- dump("GenTreasureBoxController.special is: "..tostring(GenTreasureBoxController.special))
	local special = GenTreasureBoxController.special == 1
	self.m_turnBgSprite1:setVisible(special)
	self.m_turnBgSprite2:setVisible(not special)

	self:setBoxNumText(true)
	self:setPlateRotation(0)
	self.turnRoundDirection = 1

	if self.firstIn then
		self:checkDayFirstTips()
		self.firstIn = false
	end
end

function GeneralTreasureBoxView:setPlateRotation(rotation)

	-- self.m_turnCenterNode:getRotation()
	self.m_turnCenterNode:setRotation(rotation)
	for i = 1, self.plateNum do
		self.plateNodeTbl[i]:setRotation(-rotation)
	end

	angle = rotation
end

function GeneralTreasureBoxView:update(dt)
	-- 0停止状态，1提速状态，2等待消息状态，3收尾状态
	if self.plateState > PLATE_TURN_STEP_0 then
		self:updatePlateTurn(dt)

		-- local opacity = 255
		-- if self.plateState < PLATE_TURN_STEP_END then
		-- 	local rotation = self.m_turnCenterNode:getRotation()
		-- 	opacity = rotation % 512
		-- end
		-- for i = 1, 4 do
		-- 	self["m_rotaLine"..i]:setOpacity(opacity)
		-- end

	end
	-- self.m_turn_light:setVisible(self.plateState > 0)
end


local acc = 20
local stop_acc = 40
local max_s = 500
function GeneralTreasureBoxView:updatePlateTurn(dt)

	-- if self.plateState == 1 then
	-- 	self.m_speed = self.m_speed + 0.5 * dt * acc * acc
	-- 	MyPrint("m_speed = " .. self.m_speed)
	-- 	if self.m_speed > max_s then
	-- 		self.m_speed = max_s
	-- 		self.plateState = 2
	-- 		MyPrint("state = 2")
	-- 		self:refreshRewardData()
	-- 	end
	-- elseif self.plateState == 2 then
	-- 	waittime = waittime + dt
	-- 	if waittime > 1 and self.getResult then
	-- 		self.plateState = 3
	-- 		MyPrint("state = 3")
	-- 	end
	-- elseif self.plateState == 3 then
	-- 	-- self.m_speed = self.m_speed - 0.5 * dt * stop_acc * stop_acc
	-- 	-- MyPrint("m_speed = " .. self.m_speed)
	-- 	-- if self.m_speed < 0 then
	-- 	-- 	self.m_speed = 0
	-- 	-- 	self.plateState = 0
	-- 	-- 	MyPrint("state = 0")
	-- 	-- end
	-- 	local curRotation = self.m_turnCenterNode:getRotation()
	-- 	local newRotaion = math.ceil(curRotation/360)*360 - curRotation + self.selectPlateAngle
	-- 	-- local new_speed = newRotaion/2
	-- 	self.m_speed = newRotaion
	-- 	self.plateState = 4
	-- 	self.speed_offset = (self.m_speed - newRotaion/2)
	-- 	self.m_speed = self.m_speed - self.speed_offset * dt
	-- 	dump(" self.m_speed is: ["..self.m_speed.."] and offset is: "..self.speed_offset)
	-- elseif self.plateState == 4 then
	-- 	if self.m_speed > 0 then
	-- 		self.m_speed = self.m_speed - self.speed_offset * dt
	-- 	else
	-- 		self:showPlateResult()
	-- 		return
	-- 	end
	-- end

	-- angle = angle + (dt * self.m_speed)
	-- self:setPlateRotation(angle)
	local maxSpeed = oneCircleRadius * 2
	local function handleTimeout(  )-- 超时处理
		self.plateState = PLATE_TURN_STEP_0
		self:setPlateRotation(0)
		LuaController:flyHint("", "", getLang("E100168"))
	end
	if self.plateState == PLATE_TURN_STEP_1 then
		if self.m_speed < maxSpeed then
			self.m_speed = self.m_speed + dt * maxSpeed
		else
			self.m_speed = maxSpeed
			self.plateState = PLATE_TURN_STEP_2
			self.turnDelayTime = 0
		end

	elseif self.plateState == PLATE_TURN_STEP_2 then
		if self.turnDelayTime > 1 then
			if self.getResult == true then
				self.plateState = PLATE_TURN_STEP_3
			elseif (not self:isBatchOpenOn()) and self.turnDelayTime > 10 then
				dump("serial open timeout+++")
				handleTimeout()
			elseif self:isBatchOpenOn() and self.turnDelayTime > 30 then 
				dump("batch open timeout+++")
				handleTimeout()
			end
		end
		self.turnDelayTime = self.turnDelayTime + dt
	elseif self.plateState == PLATE_TURN_STEP_3 then
		-- 自己计算速度
		local curRotation = self.m_turnCenterNode:getRotation()
		local distance = oneCircleDegree*2 - (curRotation - self.selectPlateAngle)*self.turnRoundDirection
		self.speed_offset = distance/2
		self.m_speed = distance
		-- s = 1/2*a*t*t
		self.plateState = PLATE_TURN_STEP_4
	elseif self.plateState == PLATE_TURN_STEP_4 then
		if self.m_speed > 0 then
			self.m_speed = self.m_speed - self.speed_offset * dt
		else
			-- local rotation = self.m_turnCenterNode:getRotation()%360
			-- local targetRoation = self.selectPlateAngle

			-- dump("rotation offset is: ["..(rotation - targetRoation).."]".."~~~~~~~~~~~~~~~~~~~rotation "..rotation.." targetRoation "..targetRoation)
			self:showPlateResult()
			return

		end
	else
		return
	end
	local rotation = self.m_turnCenterNode:getRotation()
	rotation = rotation + self.m_speed * dt * self.turnRoundDirection
	if rotation > oneCircleDegree then
		while (rotation > oneCircleDegree) do
			rotation = rotation - oneCircleDegree
		end
	elseif rotation < oneCircleDegree then
		while (rotation < 0) do
			rotation = rotation + oneCircleDegree
		end
	end
	self:setPlateRotation(rotation)
end

function GeneralTreasureBoxView:showFinalParticle()
	self.m_finalParticleNode:removeAllChildren(true)
    if nil~= self.m_finalParticleNode then
        for i=1,6 do
            -- local dic1 = CCDictionary:create()
            -- dic1:setObject(CCString:create(tostring("particle/Capacity_"..string.format(i))), "1")
            -- local particle1= LuaController:comFunc("createParticleForLua", dic1)
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/Capacity_"..i)
            if nil ~= particle1 then
              	-- particle1:setScale(0.5)
                self.m_finalParticleNode:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function GeneralTreasureBoxView:showPlateResult()
	self:setPlateRotation(self.selectPlateAngle)

	self:showParticle(self.m_bigPNode, "NorPaBig_")
	self:showParticle(self.m_smallPNode, "NorPaSma_")

	local function flyBoxReward(tipType)
		GenTreasureBoxController.showRewardTip(tipType)
	end

	flyBoxReward(self.rewardTipType)
	local delay1 = cc.DelayTime:create(2.7)
	local function showParticleEffect()
		local finalRewardId = CCCommonUtilsForLua:getPropById(self.itemId, "para3")
		if finalRewardId and finalRewardId ~= "" then
			self:showFinalParticle()
		end
	end
	local fun1 = cc.CallFunc:create(showParticleEffect)

	local delay2 = cc.DelayTime:create(0.3)
	local function turnEnded()
  		self:initPanelData()
  		self.plateState = PLATE_TURN_STEP_0
	  	self.m_clickBtn_Once:setEnabled(true)
	  	if self:isBatchOpenOn() then self.m_clickBtn_serial:setEnabled(true) end
	  	self:checkNeedTips()

	  	if self.autoOpenBox then
	  		self:startPanelRun()
	  	end
	end
	local fun2 = cc.CallFunc:create(turnEnded)
	local action = cc.Sequence:create(delay1, fun1, delay2, fun2)
    self.actionNode:runAction(action)
    self.plateState = PLATE_TURN_STEP_END
    waittime = 0
    self.getResult = false
    self.m_clickBtn_Quick:setVisible(false)
end


function GeneralTreasureBoxView:startPanelRun(itemNum)

	if self.plateState == PLATE_TURN_STEP_0 then
		local tinfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(self.itemId))
		if nil == tinfo or tinfo:call("getCNT") == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("164371"))
			return false
		end

		local limitUseLv = tinfo:getProperty("limitUseLv")
		local funCtr = FunBuildController:call("getInstance")
		local mainCityLv = funCtr:call("getMainCityLv")
		if limitUseLv > mainCityLv then
			LuaController:flyHint("", "", getLang("104917", limitUseLv, getLang("164518")))
			return false
		end

		if self.newTypeBox and self.curTypeIndex == 2 then
			-- 金币抽奖
			local curGold = GlobalDataCtr.getPlayerGold()
			if curGold < self.needGold then
				LuaController:flyHint("", "", getLang("104912"))
				if self.autoOpenBox then
					CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("164516"))
					self.autoOpenBox = false
				end
				return false
			end
		elseif GenTreasureBoxController.canLottery(self.itemId) == false then
			MyPrint(" canLottery = false")
			if self.newTypeBox and self.curTypeIndex == 1 then
				self:showBoxGetTip()
			else
				LuaController:flyHint("", "", getLang("164607"))
			end
			
			if self.autoOpenBox then
				CCCommonUtilsForLua:setButtonTitle(self.m_clickBtn_serial, getLang("164516"))
				self.autoOpenBox = false
			end
			return false
		end

		self.getResult = false
	 	-- 方案三，自己计算速度
	  	self.plateState = PLATE_TURN_STEP_1
	  	self.m_speed = 0
	  	self.m_clickBtn_Once:setEnabled(false)
	  	if self:isBatchOpenOn() then self.m_clickBtn_serial:setEnabled(false) end

		local cmd = GenTreasureUseItemCmd.create(self.itemId,itemNum)
		cmd:send()

		return true
	end
end

function GeneralTreasureBoxView:setBoxNumText(boxNum, keyNum)
	if boxNum then
		self.m_descKeyNum:setVisible(true)
		self.m_descKeyTxt:setVisible(true)
		self.m_descBoxTxt:setVisible(true)

		local num, keynum, keyId = GenTreasureBoxController.getItemCount(self.itemId)
		self.itemNum = num
		self.keyNum = keynum
		self.keyId = keyId
		MyPrint("num = " .. tostring(num) .. " key num = " .. tostring(keynum))
		self.m_descKeyTxt:setString(getLang("164513", ""))
		self.m_descBoxTxt:setString(getLang("164514", self.itemNum))

		if self.newTypeBox then
			self.m_newTypeNode:setVisible(true)
			local changeType = self.curTypeIndex
			for i = 1, 2 do
				self["m_typeBtnSpr"..i]:setVisible(i == changeType)
			end
			local strTbl = {getLang("164968"), getLang("164967")}
			self.m_typeTitle:setString(strTbl[changeType])
		else
			self.m_newTypeNode:setVisible(false)
		end

		if self.newTypeBox and self.curTypeIndex == 2 then
		-- if true then
			local curGold = GlobalDataCtr.getPlayerGold()
			local needGold = self.needGold
			self.m_descKeyNum:setString(curGold.."/"..needGold)
			if curGold >= needGold then
				self.m_descKeyNum:setColor(cc.c3b(159, 130, 82))
			else
				self.m_descKeyNum:setColor(cc.c3b(236, 39, 0))
			end
			self.m_descSpriteNode:removeAllChildren(true)
			-- local bg = CCLoadSprite:createSprite("Items_icon_kuang.png")
			-- self.m_descSpriteNode:addChild(bg)
			-- bg:setScale(0.5)
			-- local goldbg = CCLoadSprite:createSprite("UI_Glod_Coin.png")
			local goldbg = CCLoadSprite:createSprite("ui_gold.png")
			self.m_descSpriteNode:addChild(goldbg)
			self.m_getMoreBtn:setVisible(false)
			self.m_descSpriteNode:setPositionX(0- goldbg:getContentSize().width*0.5-5)
		else
			self.m_descKeyNum:setString(self.keyNum.."/1")
			if self.keyNum > 0 then
				self.m_descKeyNum:setColor(cc.c3b(159, 130, 82))
				self.m_getMoreBtn:setVisible(false)
			else
				self.m_descKeyNum:setColor(cc.c3b(236, 39, 0))
				self.m_getMoreBtn:setVisible(true)
				local posX = self.m_descKeyNum:getPositionX() + self.m_descKeyNum:getContentSize().width + 10
				self.m_getMoreBtn:setPositionX(posX)
			end

			self.m_descSpriteNode:removeAllChildren(true)
			local bg = CCLoadSprite:createSprite("Items_icon_kuang.png")
			self.m_descSpriteNode:addChild(bg)
			bg:setScale(0.5)
			CCCommonUtilsForLua:createGoodsIcon(keyId, self.m_descSpriteNode, CCSize(60, 60)) 
			self.m_descSpriteNode:setPositionX(-50)
		end

		local finalRewardId = CCCommonUtilsForLua:getPropById(self.itemId, "para3")
		if not finalRewardId or finalRewardId == "" then
			self.m_finalRewardBg:setVisible(false)
			self.m_finalRewardTxt:setVisible(false)
			self.m_finalRewardNode:setVisible(false)
		else
			local num = tonumber(CCCommonUtilsForLua:getPropById(self.itemId, "para2")) - GenTreasureBoxController.baodi_num
			self.m_finalRewardTxt:setString(getLang("164549", num))
			-- self.m_finalRewardTxt:setString("次数"..num)
			self.m_finalRewardNode:removeAllChildren(true)
			local bg = CCLoadSprite:createSprite("Items_icon_kuang.png")
			self.m_finalRewardNode:addChild(bg)
			local nodeSize = self.m_finalRewardNode:getContentSize()
			bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
			bg:setScale(0.5)
			CCCommonUtilsForLua:createGoodsIcon(GenTreasureBoxController.baodi_rewardId, self.m_finalRewardNode, CCSize(60, 60))	
			self.m_finalRewardBg:setVisible(true)
			self.m_finalRewardTxt:setVisible(true)
			self.m_finalRewardNode:setVisible(true)
		end
	else
		self.m_descKeyNum:setVisible(false)
		self.m_descKeyTxt:setVisible(false)
		self.m_descBoxTxt:setVisible(false)
		self.m_finalRewardTxt:setVisible(false)
		self.m_finalRewardNode:setVisible(false)
		self.keyId = nil
	end
end

function GeneralTreasureBoxView:onCheckTouchAngle(x, y)
	if self.touchDirection == -1 then
		if cc.pDistanceSQ(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 900 then
			-- 滑动长度超过30，开始判断方向
			local beganPos = self.m_turnNode:getParent():convertToNodeSpace(cc.p(self.touch_x, self.touch_y))
			local pos = self.m_turnNode:getParent():convertToNodeSpace(cc.p(x,y))
   			local contentSize = self.m_turnNode:getContentSize()
   			local scale = self.m_turnNode:getScale()
   			local halfWidth = contentSize.width * scale * 0.5
   			local halfHeight = contentSize.height * scale * 0.5

   			local offsetX = pos.x - beganPos.x 
			local offsetY = pos.y - beganPos.y
			if math.abs(offsetX) > math.abs(offsetY) then
				self.touchDirection = 1
				-- 横向移动, 根据y值判断方向
				if beganPos.y > halfHeight then
					self.turnRoundDirection = 1
				else
					self.turnRoundDirection = -1
				end
			else
				-- 纵向移动, 根据x值判断方向
				self.touchDirection = 2
				if beganPos.x < halfWidth then
					self.turnRoundDirection = 1
				else
					self.turnRoundDirection = -1
				end
			end
		end
	else
		local offset
		if self.touchDirection == 1 then
			offset = x - self.touch_x
		else
			offset = y - self.touch_y
		end
		local new_angle = (offset * 270 / 640) * self.turnRoundDirection

		angle = self.touch_angle + new_angle
		self:setPlateRotation(angle)
	end
end

function GeneralTreasureBoxView:onTouchBegan(x, y)
	-- touchType 1 为跳过按钮, 2圆盘滑动, -1 为无效操作, 3,点击物品进行显示
	self.touchType = 0
	-- self.touchPos = cc.p(x,y)
	self.touch_x = x
	self.touch_y = y
	self.touchDirection = -1  	-- 拖动方向值， 1横向， 2纵向
	if self.m_clickBtn_Quick:isVisible() and touchInside(self.m_clickBtn_Quick, x, y) then
		self.touchType = 1
		return true
	elseif self.newTypeBox and touchInside(self.m_changeTypeBtn, x, y) then
		self.touchType = 5
	elseif touchInside(self.m_finalRewardTouchNode, x, y) then
		self.touchType = 4
		local finalRewardId = CCCommonUtilsForLua:getPropById(self.itemId, "para3")
		if finalRewardId and finalRewardId ~= "" then
			-- local descNode = tolua.cast(self.descNode, "cc.Node")
			local descNode = self.descNode
			descNode:setVisible(true)
			local size = self.nodeccb:getContentSize()
			-- descNode:setPosition(size.width*0.5, size.height*0.2)
			descNode:setPosition(self.descNodeLowPos)
			local name = CCCommonUtilsForLua:getPropById(GenTreasureBoxController.baodi_rewardId, "name")
			local content = CCCommonUtilsForLua:getPropById(GenTreasureBoxController.baodi_rewardId, "description")
			callItSelfCallFunc(self.descNode, "setItemNameAndContent", getLang(name), getLang(content))
		end

	elseif touchInside(self.m_turnNode, x, y) then
		if self.plateState > 0 then
			return false
		end

		for i = 1, maxPlateNum do
			local plateNode = self.plateNodeTbl[i]:getChildByTag(1)
			if touchInside(plateNode, x, y) then
				self.touchType = 3
				-- local descNode = tolua.cast(self.descNode, "cc.Node")
				local descNode = self.descNode
				descNode:setVisible(true)
				local size = self.nodeccb:getContentSize()
				-- descNode:setPosition(size.width*0.5, size.height*0.5)
				descNode:setPosition(self.descNodeHightPos)
				local data = clone(GenTreasureBoxController.getReawrdData())
				local name = CCCommonUtilsForLua:getPropById(data[i].id, "name")
				local content = CCCommonUtilsForLua:getPropById(data[i].id, "description")
				callItSelfCallFunc(self.descNode, "setItemNameAndContent", getLang(name), getLang(content))

				self.touch_began = os.time()
				self.touch_angle = angle
				return true
			end
		end

		self.turnRoundDirection = 1   -- 转动方向
		self.touchType = 2
		self.touch_began = os.time()
		self.touch_angle = angle
	elseif self.keyId 
		and self.m_descSpriteNode:getChildByTag(GOODS_BG_TAG)
		and touchInside(self.m_descSpriteNode:getChildByTag(GOODS_BG_TAG), x, y) 
		then
		self.touchType = 4
		-- local descNode = tolua.cast(self.descNode, "cc.Node")
		local descNode = self.descNode
		descNode:setVisible(true)
		local size = self.nodeccb:getContentSize()
		-- descNode:setPosition(size.width*0.5, size.height*0.2)
		descNode:setPosition(self.descNodeLowPos)
		local name = CCCommonUtilsForLua:getPropById(tostring(self.keyId), "name")
		local content = CCCommonUtilsForLua:getPropById(tostring(self.keyId), "description")
		callItSelfCallFunc(self.descNode, "setItemNameAndContent", getLang(name), getLang(content))
	
	elseif self.m_getMoreBtn:isVisible() and touchInside(self.m_getMoreBtn, x, y) then
		self.touchType =  6
	end
	return true
end
function GeneralTreasureBoxView:onTouchMoved(x, y)
	if self.touchType == 1 then
		
	elseif self.touchType == 2 then
		-- local diff_x = self.touch_x - x
		-- local new_angle = (diff_x * 270 / 640)
		-- angle = self.touch_angle + new_angle
		-- self:setPlateRotation(angle)
		-- MyPrint("GeneralTreasureBoxView onTouchMoved----2 x = " .. x .. " y = " .. y .. " diff_x = " .. diff_x .. " new_angle = " .. new_angle)
		self:onCheckTouchAngle(x, y)
	elseif self.touchType == 3 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.touchType = 2
			-- local descNode = tolua.cast(self.descNode, "cc.Node")
			local descNode = self.descNode
			descNode:setVisible(false)
		end
	end
end
function GeneralTreasureBoxView:onTouchEnded(x, y)
	-- dump(" GeneralTreasureBoxView:onTouchEnded ~~~~~~~~~~~~~~BBBBBBBBBBBBBBBBBBBBBBBBBBBBBB~self.touchType is: "..tostring(self.touchType))
	if self.touchType == 1 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) <= 30 then
			self:onClickBtn_Quick()
		end
	elseif self.touchType == 2 then
		-- MyPrint("GeneralTreasureBoxView onTouchEnded----3 x = " .. x .. " y = " .. y .. " time = " .. (os.time() - self.touch_began))
		if self.touchDirection <= 0 then
			return
		end
		if (os.time() - self.touch_began) >= 1 then
			return
		end

		local offset
		if self.touchDirection == 1 then
			offset = x - self.touch_x
		else
			offset = y - self.touch_y
		end
		if math.abs(offset) >= 250 then
			if offset < 0 then
				self.turnRoundDirection = 0 - self.turnRoundDirection
			end
			self:startPanelRun()
		end

	elseif self.touchType == 3 
		or self.touchType == 4
		then
		-- local descNode = tolua.cast(self.descNode, "cc.Node")
		local descNode = self.descNode
		descNode:setVisible(false)
	elseif self.touchType == 5 and touchInside(self.m_changeTypeBtn, x, y) then
		self:changeBoxType()
	elseif self.touchType == 6 and touchInside(self.m_getMoreBtn, x, y) then
		if self.keyId and self.keyId ~= "" then
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self.keyId)))
		end
	end
end


function GeneralTreasureBoxView:showParticle(node, name)
	node:removeAllChildren(true)
    for i=1,3 do
        local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/"..name..i)
        if nil ~= particle1 then
            node:addChild(particle1)
            particle1:setPosition(CCPoint(0, 0))
        end
    end
end

function GeneralTreasureBoxView:changeBoxType()
	local changeType = nil
	-- dump(" GeneralTreasureBoxView:changeBoxType self.curTypeIndex is: "..tostring(self.curTypeIndex))
	if self.curTypeIndex == 1 then
		changeType = 2
	else
		changeType = 1
	end
	self.curTypeIndex = changeType
	self:setBoxNumText(true)

	self.m_titleParNode:removeAllChildren()
	for i = 1, 6 do
		local particle = ParticleController:call("createParticle", "Capacity_"..i, {0, 0})
		self.m_titleParNode:addChild(particle)
	end
	self.m_titleParNode:setScale(0.4)

	GenTreasureBoxController.setBoxType(changeType)
end

function GeneralTreasureBoxView:checkNeedTips()
  	-- 增加处理判断逻辑
  	-- 钥匙模式，且无钥匙提示是否转到钥匙模式
	local tinfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(self.itemId))
	if tinfo and tinfo:call("getCNT") > 0 then
	  	if self.newTypeBox then
			if self.curTypeIndex == 1 then
			  	local keyid = tonumber(CCCommonUtilsForLua:getPropById(self.itemId, "para4"))
			  	if keyid <= 0 then
			  		return true
			  	end

				local keyInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", keyid)
				local keyNum = keyInfo:comFunc("getCNT", 0):getValue()
				if keyNum <= 0 then
					self:showBoxGetTip()
				end
			end
		end
	elseif self.itemId == "210920" then
		-- 箱子不存在
		if CLuckdayController:call("getInstance"):call("checkLuckyDayType", 8) then
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			PopupViewController:addPopupView(ItemGetMethodView:create(tostring(self.itemId)))
		end
  	end
end

local strKey = "GeneralTreasureFirstBoxNeedTip"
function GeneralTreasureBoxView:checkDayFirstTips()

	local tinfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", tonumber(self.itemId))
	if tinfo and tinfo:call("getCNT") > 0 then
		if self.newTypeBox then
			if self.curTypeIndex == 1 then
			  	local keyid = tonumber(CCCommonUtilsForLua:getPropById(self.itemId, "para4"))
			  	if keyid <= 0 then
			  		return true
			  	end

				local keyInfo = callItSelfCallFunc(ToolController, "getToolInfoByIdForLua", keyid)
				local keyNum = keyInfo:comFunc("getCNT", 0):getValue()
				if keyNum <= 0 then
					local lastTime = tonumber(cc.UserDefault:getInstance():getStringForKey(strKey, "0"))
					if lastTime > 0 then
						local tomorrowTime = GlobalDataCtr.getTomorrowTime()
						if lastTime < tomorrowTime then
							self:showBoxGetTip()
					        cc.UserDefault:getInstance():setStringForKey(strKey, tostring(tomorrowTime+1))
						end
					else
						self:showBoxGetTip()
						local tomorrowTime = GlobalDataCtr.getTomorrowTime()
					    cc.UserDefault:getInstance():setStringForKey(strKey, tostring(tomorrowTime+1))
					end

				end
			end
		end
	end
end

function GeneralTreasureBoxView:showBoxGetTip()
	-- 钥匙不足，弹出提示
	local tips = getLang("E100270")
	local function confirmFunc()
        self:changeBoxType()
	end
    local view = YesNoDialog:show(tips, confirmFunc)
    YesNoDialog:showCancelButton(view)
end
