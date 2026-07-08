ActivityBlessingBuyDialog = class("ActivityBlessingBuyDialog", 
	function() 
		return PopupBaseView:call("create")
	end
)

ActivityBlessingBuyDialog.__index = ActivityBlessingBuyDialog

function ActivityBlessingBuyDialog:create(actId, params)
    local ret = ActivityBlessingBuyDialog.new()
	local _uiPath = params.ccbi or "game.civilization.BlessingNew.ActivityBlessingBuyDialog_ui"
	self.actBlessingCtl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
	self.actId = actId
    Drequire(_uiPath):create(ret, 1)
    if ret:initView(params) == false then
        return nil
    end
    return ret
end

function ActivityBlessingBuyDialog:initView(params)
	self.m_minNum = 1
	self.m_curNum = self.m_minNum
	self.m_maxNum = params.maxLevel - params.curLevel
	self.m_maxLevel = params.maxLevel
	self.m_minLevel = params.curLevel
	self.unlockBP1 = params.unlockBP1
	self.unlockBP2 = params.unlockBP2
	self.m_arrLevelInfo = params.levelInfo
	if self.m_maxNum <= 0 then
		self.m_maxNum = 0
		self.m_curNum = 0
		self.ui.m_btnBuy:setEnabled(false)
	end

	self:initUI()

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true;
end

function ActivityBlessingBuyDialog:initUI()

	self.ui.m_lblTitle:setString(getLang("52689935"))
	self:initSlider()
	self:initEditBox()

	if self.m_moneyIcon and self.m_moneyIcon ~="" then
	   local moneySpr = CCLoadSprite:createSprite(self.m_moneyIcon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	    self.ui.m_nodeCost:addChild(moneySpr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", moneySpr, 45, true)
	end
end

function ActivityBlessingBuyDialog:initSlider()
	--滑动条
	local thunmImg = CCLoadSprite:createSprite(self.progress1 or "huadongtiao1.png")
	local progImg = CCLoadSprite:createSprite(self.progress2 or "huadongtiao2.png") 
	local bgImg =  CCLoadSprite:createSprite(self.progress3 or  "huadongtiao3.png") 
	bgImg:setContentSize(self.ui.m_nodeBar:getContentSize())
	bgImg:setVisible(false)
	self.m_controlSlider = cc.ControlSlider:create(bgImg, progImg, thunmImg)

	if self.progress1 and self.progress1 == "icon_03_1.png" then --因图片还有再其他地方使用 这里临时处理 后面注意不要发生这种问题
		thunmImg:setPositionY(thunmImg:getPositionY()-4)
	end 

	self.m_controlSlider:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_controlSlider:setPosition(CCPoint(self.ui.m_nodeBar:getContentSize().width / 2,self.ui.m_nodeBar:getContentSize().height / 2))
	self.m_controlSlider:setEnabled( true )
	self.m_controlSlider:setMinimumValue(self.m_curNum)
	self.m_controlSlider:setMaximumValue(self.m_maxNum)
	--注册
  	local function valueChanged(pSender)
	    if nil == pSender then
	        return
	    end           
	    local pControl = pSender
	    local changedInt = math.ceil(pControl:getValue())
	    self.m_editBox:setText(tostring(changedInt));
	    self.m_curNum = changedInt
		local buyLevel = self.m_curNum + self.m_minLevel
		self:updateRewardInfo(buyLevel)
	end
	self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256) 
	self.ui.m_nodeBar:addChild(self.m_controlSlider)
end

function ActivityBlessingBuyDialog:initEditBox()
	--文本框
	local img = CCLoadSprite:call("createScale9Sprite", self.editImage or "frame_text2.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(self.ui.m_nodeEdit:getContentSize(), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_nodeEdit:getContentSize().width / 2,self.ui.m_nodeEdit:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(22)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.m_editBox:setPlaceHolder(tostring(self.m_curNum))
	if self.m_maxNum <= 0 then
		self.m_editBox:setPlaceHolder("0")
	end

	self:updateRewardInfo(self.m_minLevel + 1)

	self.m_editLastTime = "0"--控制数字输出
	local function editCB (strEventName, pSender)
		if tostring(pSender) == "began" then
		elseif tostring(pSender) == "ended" then
		elseif tostring(pSender) == "return" then
			if self.m_editBox:getText() ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
			end
		elseif tostring(pSender) == "changed" then
			if string.len(self.m_editBox:getText()) > 0 and tonumber(self.m_editBox:getText()) == nil then
				self.m_editBox:setText(self.m_editLastTime)
			end
			self.m_editLastTime = self.m_editBox:getText()
			if tonumber(self.m_editBox:getText()) ~= nil then
				local num = tonumber(self.m_editBox:getText())
				num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
				self.m_curNum = num
				self.m_controlSlider:setValue(self.m_curNum)
			end
		end
	end
	self.m_editBox:registerScriptEditBoxHandler(editCB)
	self.ui.m_nodeEdit:addChild(self.m_editBox)
end

function ActivityBlessingBuyDialog:onEnter()
end

function ActivityBlessingBuyDialog:onExit()
end

function ActivityBlessingBuyDialog:onTouchBegan(x, y)
	if x < 1 and y < 1 then
		return false
	end
	return true
end

function ActivityBlessingBuyDialog:onTouchMoved(x, y)
end

function ActivityBlessingBuyDialog:onTouchEnded(x, y)
	if touchInside(self.ui.m_touchNode, x, y) == false then
		self.m_editBox:unregisterScriptEditBoxHandler()
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")		
	end
end

function ActivityBlessingBuyDialog:onBtnBuyClick()
	self.m_editBox:unregisterScriptEditBoxHandler()

	CCSafeNotificationCenter:postNotification("MsgActivityBlessingBuyLevel", CCInteger:create(self.m_curNum))

	self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

function ActivityBlessingBuyDialog:onBtnSubClick()
	local sliderValue = self.m_controlSlider:getValue() - 1
	sliderValue = math.max(self.m_minNum, sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
end

function ActivityBlessingBuyDialog:onBtnAddClick()
	local sliderValue = self.m_controlSlider:getValue() + 1
	sliderValue = math.min(self.m_maxNum,sliderValue)
	self.m_curNum = sliderValue
	self.m_controlSlider:setValue(sliderValue)
end

function ActivityBlessingBuyDialog:onClosed()
	self:call("closeSelf")
end

function ActivityBlessingBuyDialog:updateRewardInfo(tagLevel)
	local params = self:getRewardArr(tagLevel) or {}
	local allRewards = {}
	for i = 1, #params.arrRwd do
		local rwd = GlobalData:call("getCachedRewardData", params.arrRwd[i])
		local rwdData = arrayToLuaTable(rwd) or {}
		for j = 1, #rwdData do
			rwdData[j]["group"] = 3
			rwdData[j]["unlock"] = true
			rwdData[j]["receives"] = ActivityBlessingRewardStatus.REWARD_STATUS_NO

			local isFind = false
			--遍历总列表，相同的道具数量相加
			for k = 1, #allRewards do
				if next(allRewards[k].value) and allRewards[k].value.id == rwdData[j].value.id then
					isFind = true
					allRewards[k].value.num = tostring(tonumber(allRewards[k].value.num) + tonumber(rwdData[j].value.num))
					break
				end
			end

			if not isFind then
				rwdData[j]["view"] = self.ui.m_nodeList
				table.insert(allRewards, rwdData[j])
			end
		end
	end
	self.ui:setTableViewDataSource("m_tableView", allRewards)

	self.ui.m_lblCost:setString(tostring(params.needGold))
	self.ui.m_lblDesc:setString(getLang("52689936", tostring(tagLevel)))
	if params.needGold <= GlobalDataCtr.getPlayerGold() then
		self.ui.m_lblCost:setColor(cc.c3b(255, 255, 0))
		self.ui.m_btnBuy:setEnabled(true)
	else
		self.ui.m_lblCost:setColor(cc.c3b(255, 0, 0))
		self.ui.m_btnBuy:setEnabled(false)
	end
end

function ActivityBlessingBuyDialog:getRewardArr(tagLevel)
	local params = {arrRwd = {}, needGold = 0}
	for i = self.m_minLevel + 1, tagLevel do
		local info = self.m_arrLevelInfo[i]
		if info then
			params.needGold = params.needGold + info.need_gold

			--第1档奖励加到列表中
			table.insert(params.arrRwd, info.freeReward)

			--第2档奖励解锁的话加到列表中
			if self.unlockBP1 then
				table.insert(params.arrRwd, info.payReward)
			end

			--第3档奖励解锁的话加到列表中
			if self.unlockBP2 then
				table.insert(params.arrRwd, info.superPayReward)
			end
		end
	end
	return params
end

return ActivityBlessingBuyDialog