-- 57715元宵花灯
local FestivalLanternView = class("FestivalLanternView", 
    function() 
        return cc.Layer:create()
    end
)

FestivalLanternView.__index =  FestivalLanternView

function FestivalLanternView:create(viewSize)
    local view = FestivalLanternView.new()
    Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

function FestivalLanternView:ctor()
    self.ctrl = require("game.FestivalActivities.FestivalLantern.FestivalLanternController"):getInstance()
end

function FestivalLanternView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "57715_face")
    
	self.ui.m_lblNum4:setString("0")
	self.rewardsPos = {}
	self.skipAnim = false
	local childTable = self.ui.m_rewards:getChildren()
    for i = 1,#childTable do
		childTable[i]:setVisible(false)
		local cname = childTable[i]:getEditorName()
		local posx,posy = childTable[i]:getPosition()
		self.rewardsPos[cname] = ccp(posx, posy)
		self.ui["m_haveLabel"..i]:setString(getLang("9461652"))
		self.ui["m_haveNode"..i]:setVisible(false)
	end 
	self:playAniIdle()
	self:initRewards()	

	self.ui.m_skipanimTxt:setString(getLang("176871"))
	self.ui.m_skipAnimIcon:setVisible(self.skipAnim)
	local sserverId = PlayerInfoController:getSelfServerId()
    LogController:sendBiEvent("FestivalLanternViewEnter", {serverId = sserverId, uid = PlayerInfoController:getUid(), time=getTimeStamp()}) 
    return true
end

function FestivalLanternView:updateTime()
	if not self.ctrl.actEndTime then return end
	local leftTime = self.ctrl.actEndTime - getWorldTime()
	if leftTime > 0 then
		self.ui.m_lblTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lblTime:setString(getLang("41576280"))
	end
end

function FestivalLanternView:onEnter()
	registerScriptObserver(self, self.updateRwds, MSG_GET_REWARD_DETAIL_BACK)
    registerScriptObserver(self, self.updateView, "FestivalLantern:update")
	registerScriptObserver(self, self.getRewardBack, "FestivalLantern:reward")
	registerScriptObserver(self, self.getTaskBack, "FestivalLantern:task")
    self.ctrl:reqData()
	if self.entry then
		unCommonScheduleScriptFunc(self.entry)
  		self.entry = nil
  	end
	self.entry = commonScheduleScriptFunc(self, self.updateTime, 1)
end

function FestivalLanternView:onExit()
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    unregisterScriptObserver(self, "FestivalLantern:update")
	unregisterScriptObserver(self, "FestivalLantern:reward")
	unregisterScriptObserver(self, "FestivalLantern:task")
	if self.entry then
		unCommonScheduleScriptFunc(self.entry)
  		self.entry = nil
  	end
end
-- 刷新背包道具数量
function FestivalLanternView:refreshLblCount(params)
	if params and params.reward and params.reward[1] then
		local value = params.reward[1].value
		local info = ToolController:call("getToolInfoByIdForLua", tonumber(value.itemId))
		if info then
			info:call("setCNT", atoi(value.count))
		end
	end
end

function FestivalLanternView:updateView(dict)
	local tbl = dictToLuaTable(dict)
	local itemIcon = CCCommonUtilsForLua:call("getIcon", tostring(self.ctrl.costItemId))
	self.ui.m_sprGood1:setSpriteFrame(utils.getSafeSpriteFrame(itemIcon,"a_null.png"))
	self.ui.m_sprGood2:setSpriteFrame(utils.getSafeSpriteFrame(itemIcon,"a_null.png"))
	local params = tbl.params
	self:refreshLblCount(params)
	local count = self:getItemNumById(self.ctrl.costItemId)
	self.ui.m_lblNum1:setString("X"..self.ctrl.costItemNum)
	self.ui.m_lblNum4:setString(tostring(count))
	self.ui.m_btnThrow:setEnabled(true)
	self.ui.m_btnPreview:setVisible(not table.isNilOrEmpty(self.ctrl.rewardConfig))
	self:initRewards()	
end

function FestivalLanternView:initRewards()
	if table.isNilOrEmpty(self.ctrl.rewardList) then 
		return
	end
	--奖励物品
	for index = 1, 9 do
		self:updRewardsByIdx(index)
	end
end

function FestivalLanternView:updRewardsByIdx(index)
	if table.isNilOrEmpty(self.ctrl.rewardList) then 
		return
	end
	local showIdx = index-1
	local cData = self.ctrl.rewardList[showIdx] or {}
	local node = self.ui["m_reward"..index]
	--node:setVisible(cData.isReceived == "0")
	node:setVisible(true)
	self.ui["m_haveNode"..index]:setVisible(false)
	if not table.isNilOrEmpty(cData) then
		local rewardId = cData.rewardId
		local reward = GlobalData:call("getCachedRewardData", rewardId)
		local rewardData = arrayToLuaTable(reward)
		if rewardData[1] then
			local itemId = rewardData[1].value.id
			local itemNum = rewardData[1].value.num
			local iconStr = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
			local iconNode = self.ui["m_iconNode"..index]
			local iconSize = itemId == "36012940" and 128 or 95
			if cData.rewardType == "S" then
				self.ui["m_haveNode"..index]:setVisible(cData.isReceived ~= "0")
				self.ui["m_haveNode"..index]:setPosition(ccp(0,20))
				self.sRewardIdx = index
				iconSize = 95 * 1.5
				local x,y = node:getPosition()
				local iconSprSF = CCLoadSprite:call("getSF", iconStr)
				self.ui.m_mItemSpr:setSpriteFrame(iconSprSF)
				CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_mItemSpr, iconSize , true)
				self.ui.m_mItemSpr:setPosition(ccp(x,y+10))
			end
			iconNode:removeAllChildren()
			iconNode:setPosition(ccp(0,10))
			local itemData = {type = 0,itemId = itemId}
			LibaoCommonFunc.createItemInfoShow(itemData, iconNode, iconSize, nil, nil, nil, true)
			local itemBg = iconNode:getChildByTag(GOODS_BG_TAG)
			if itemBg then
				itemBg:setVisible( false )
			end
			self.ui["m_lbNum"..index]:setString(tostring(itemNum))
		end
	end
end

function FestivalLanternView:updateRwds(ref) 
	local rewardId = ""
    if ref then rewardId = ref:getCString() end
	--奖励物品
	for index = 1, 9 do
		local showIdx = index-1
		local cData = self.ctrl.rewardList[showIdx] or {}
		if not table.isNilOrEmpty(cData) and cData.rewardId == rewardId then
			self:updRewardsByIdx(index)
			break
		end
	end
end

function FestivalLanternView:getTaskBack(dict)
	local tbl = dictToLuaTable(dict)
	local taskList = tbl.tasks
	local view = Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternTaskView"):create(taskList)
	PopupViewController:call("addPopupView", view)
end

function FestivalLanternView:getRewardBack(dict)
	local tbl = dictToLuaTable(dict)
	local params = tbl.params
	local okFunc = function ()
		if params and params.rewardType ~= "C" then
			self.ctrl:reqData()
		else
			local count = self:getItemNumById(self.ctrl.costItemId)
			self.ui.m_lblNum4:setString(tostring(count))
		end
		self.ui.m_btnThrow:setEnabled(true)
		self.ui.m_endQuanSpr:setVisible(false)
		self.ui.m_endQuanSprUn:setVisible(false)
		self:playAniIdle()
	end
	params.okFunc = okFunc
	params.isAllReceived = self:checkAllReceived()
	self.reward = params
	local function finishFunc(params)
		self.ui.m_mItemSpr:setVisible(false)
		local view = Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternSuccess"):create(params)
		PopupViewController:call("addPopupView", view)
	end
	if not self.reward then return end
	if not self:checkAllReceived() then
		local endIndex = string.isNilOrEmpty(self.reward.showIdx) == false and (atoi(self.reward.showIdx) + 1) or -1
		local endPos = self:getRewardPosByIndex(endIndex)
		self.endPos = endPos
		local function animCompleteHandlerHitEnd(eIdx)
			self.ui.m_aniNode:setVisible(false)
			self.ui.m_endQuanSpr:setVisible(eIdx ~= -1)
			self.ui.m_endQuanSprUn:setVisible(eIdx == -1)
		end
		local function animCompleteHandlerHit()
			if not endPos then 
				return
			end
			local showResultTime = endIndex == -1 and (self.shineFlyTime+0.2) or 1.8
			if endIndex == -1 then -- 没套中
				self.ui.m_endQuanSprUn:setPosition(cc.p(self.endPos.x, self.endPos.y))
				animCompleteHandlerHitEnd(endIndex)
			else -- 套中
				if not self.skipAnim then
					local hitEndPos = cc.p(self.endPos.x-3, self.endPos.y-20)
					self.ui.m_endQuanSpr:setPosition(hitEndPos)
					self.ui.m_aniNode:setPosition(hitEndPos)
					self:playAni(self.ui.m_aniNode, "sk_57715_tqmingzhong", "57715_tqmingzhong", "animation", false, function() 
						animCompleteHandlerHitEnd(endIndex)
						if params and params.rewardType == "S" then
							showResultTime = showResultTime + 0.3
							self:playItemMove(self.sRewardIdx)
						end
					end, 0.5)
					runTimeDelayFunc(self, function() 
						finishFunc(self.reward)
					end, showResultTime)
				else
					local hitEndPos = cc.p(self.endPos.x-3, self.endPos.y-20)
					self.ui.m_endQuanSpr:setPosition(hitEndPos)
					self.ui.m_aniNode:setPosition(hitEndPos)
					animCompleteHandlerHitEnd(endIndex)
					finishFunc(self.reward)
				end
			end
			
		end
		--self:playShineAndFly(endIndex, self.endPos, animCompleteHandlerHit)
		if not self.skipAnim then
			self:playShineAndFly(endIndex, self.endPos, animCompleteHandlerHit)
		else
			self.shineFlyTime = 0
			animCompleteHandlerHit()
		end
	else
		finishFunc(params)
	end
end

function FestivalLanternView:playItemMove(index)
	self.ui.m_mItemSpr:setVisible(true)
	self.ui.m_mItemSpr:stopAllActions()
	local node = self.ui["m_reward"..index]
	--node:setVisible(false)
	local moveTo = cc.MoveTo:create(0.3, cc.p(0, -400))
	local scaleTo  = cc.ScaleTo:create(0.3, 1.5, 1.5)
	local spawn = cc.Spawn:create(moveTo, scaleTo)
	local x,y = node:getPosition()
	self.ui.m_mItemSpr:setPosition(ccp(x,y+10))
	self.ui.m_mItemSpr:runAction(spawn)
end

function FestivalLanternView:getItemNumById(itemId)
	local info = ToolController:call("getToolInfoByIdForLua",atoi(itemId))
	local count = info ==nil and 0 or info:call("getCNT")
	return count
end

function FestivalLanternView:getRewardPosByIndex(index)
	local node = self.ui["m_reward"..index]
	if node then
		local x,y = node:getPosition()
		return ccp(x,y)
	else
		local pos = self:getThrowOutPos(index)
		return pos
	end
end

function FestivalLanternView:getThrowOutPos(targetIndex)
	local pType = math.random(1,3)
	local pos = ccp(0,0)
	if pType == 1 then
		local y = math.random(120,145)
		pos = ccp(math.random(-310,310), -y)
	else
		local x = math.random(260,310)
		x = pType == 2 and x or -x
		pos = ccp(x, -math.random(142,535))
	end
	return pos
end

function FestivalLanternView:playAni(pNode,atlasName,jsonName,aniName,loopState,callBack,scaleNum)
	local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
		pNode:addChild(animationObj)
        animationObj:setAnimation(0, aniName, loopState)
		if scaleNum then
			animationObj:setScale(scaleNum)
		end
		if callBack then
			animationObj:registerSpineEventHandler(callBack, spEventType.SP_ANIMATION_COMPLETE)
		end
	end
end

function FestivalLanternView:playAniIdle()
	local x,y = self.ui.m_btnsNode:getPosition()
	self.ui.m_aniNode:setPosition(cc.p(x,y+105))
	self.ui.m_aniNode:removeAllChildren()
	self.ui.m_aniNode:setVisible(true)
	self:playAni(self.ui.m_aniNode, "sk_57715_taoquan", "57715_taoquan", "daiji", true)
end

function FestivalLanternView:playShineAndFly(endIndex, endPoint, cbHit)
	self.ui.m_aniNode:removeAllChildren()
	self.shineFlyTime = 0
	self:playAni(self.ui.m_aniNode, "sk_57715_taoquan", "57715_taoquan", "baodian", false)
	local function animCompleteHandlerFly()
		self:playAni(self.ui.m_aniNode, "sk_57715_taoquan", "57715_taoquan", "fly", true)
		local x,y = self.ui.m_btnsNode:getPosition()
		local startPoint = ccp(x,y)
		local angle = cc.pGetAngle(startPoint, endPoint)
		local t_angle = math.radian2angle(angle)
		local useTime = (math.ceil(endIndex/3) + 1)*-0.1 + 0.6
		self.shineFlyTime = 0.35 + useTime
		local moveTo = cc.MoveTo:create(useTime, endPoint)
		local ac = cc.Spawn:create(moveTo,cc.RotateTo:create(useTime, t_angle))
		local callFunc = cc.CallFunc:create(function()
			self.ui.m_aniNode:setRotation(0)
			cbHit()
		end)
		local sequence = cc.Sequence:create(ac,callFunc)
		self.ui.m_aniNode:runAction(sequence)
	end
	runTimeDelayFunc(self, function() 
		animCompleteHandlerFly()
	end, 0.35)
end

function FestivalLanternView:onClickBtnThrow(pSender)
	local count = self:getItemNumById(self.ctrl.costItemId)
	if count < atoi(self.ctrl.costItemNum) then
		LuaController:flyHint("", "", getLang("52665592"))
		return
	end
	self.ui.m_btnThrow:setEnabled(false)
	self.ctrl:reqGetReward()
end

-- 详情页
function FestivalLanternView:onClickBtnTip()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("52665591")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FestivalLanternView:onPreviewClick() 
	local MAX_RATE = 1000000 
    local params = {}
    params.title = getLang('101553')
    params.rwdData = {}
	local function getReward(id)
        local reward = GlobalData:call("getCachedRewardData", id)
        local rewardData = arrayToLuaTable(reward)
        return rewardData
    end
    for i,v in ipairs(self.ctrl.rewardConfig or {}) do
		local rewardData = getReward(v.rewardId)
		if not table.isNilOrEmpty(rewardData) then  
			local count = #rewardData
			for _,rewardInfo in pairs(rewardData) do
				local power = atoi(v.probability) / count
				rewardInfo.value.rate = 100 * power / MAX_RATE
				table.insert( params.rwdData,rewardInfo)
			end
		end
    end

	--local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create({params})
	local view = Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternRewardView"):create({params})
    PopupViewController:addPopupView(view)
end

function FestivalLanternView:checkAllReceived() 
	local rewardList = self.ctrl.rewardList
	if table.isNilOrEmpty(self.ctrl.rewardList) then return false end
	local isAllReceived = true
	for index, value in ipairs(self.ctrl.rewardList) do
		if value.isReceived == "0" then
			isAllReceived = false
			break
		end
	end
	return isAllReceived
end

function FestivalLanternView:onSkipAnim()
	self.skipAnim = not self.skipAnim
  	self.ui.m_skipAnimIcon:setVisible(self.skipAnim)
end

function FestivalLanternView:onAddResBtnClick()
	print("my log onAddResBtnClick")
	self.ctrl:getTasks()
end

return FestivalLanternView