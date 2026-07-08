local CivilizedBusinessGroupSingleTaskCell = class("CivilizedBusinessGroupSingleTaskCell",
	function()
		return cc.Layer:create()
	end
)

local colorArr = {
	{cc.c3b(236,220,170), cc.c3b(184,172,132), cc.c3b(218,165,32)}, -- 未置灰
	{cc.c3b(222,222,222), cc.c3b(126,126,126), cc.c3b(222,222,222)}  -- 置灰
}

function CivilizedBusinessGroupSingleTaskCell:create(idx)
	local cell = CivilizedBusinessGroupSingleTaskCell.new()
	Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSingleTaskCell_ui"):create(cell)

	self.cbgCtrl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()

	return cell
end

function CivilizedBusinessGroupSingleTaskCell:refreshCell(info, idx)
	self.info = info 
	self.ui.m_lblIndex:setString(idx+1)
	self.ui.m_layerNoTaskInfo:setVisible(false)
	self.ui.m_layerTaskInfo:setVisible(false)
	self.ui.m_layerTaskDetail:setVisible(true)
	self.ui.m_btnGetTask:setVisible(false)
	self.ui.m_btnGetReward:setVisible(false)
	self.ui.m_lblTaskCondition:setString("")
	self.ui.m_lblTaskTime:setString("")
	self.ui.m_lblTaskProcess:setString(getLang("663510", "0%"))
	self.ui.m_title:setString(getLang(self.info.name))
	self.ui.m_lblTaskDes:setString(getLang(self.info.text, self.info.time))
	self.ui.m_lblTaskTime:setPositionY(50)
	self.m_gotoStatus = 0 --特殊任务按钮状态
	if self.info.isCur == self.cbgCtrl.m_period.past then
		self:setGray(false)
		self.ui.m_lblTaskCondition:setString(getLang("107517"))
		self.ui.m_lblTaskProcess:setString(getLang("663510", "100%"))
	elseif self.info.isCur == self.cbgCtrl.m_period.now then
		self:setGray(false)
		self:update(1)
	else
		self:setGray(true)
		self.ui.m_lblTaskCondition:setString(getLang("624234"))
	end

	-- self.rewardId = "249319"
	self.rewardId = self.info.reward
	self:setRewardIcon()

	if self.info.isSpecial == 0 then
		self.ui.m_layerTaskInfo:setVisible(true)
	else
		if self.info.isCur == self.cbgCtrl.m_period.future then -- 特殊任务未开始
			self.ui.m_lblIndex:setString("?")
			self.ui.m_title:setString(getLang("624205"))
			self.ui.m_lblTaskDes:setString("")
			self.ui.m_layerTaskDetail:setVisible(false)
		else
			if self.info.openFinal and self.info.openFinal == "0" then -- 特殊任务未领取
				self.ui.m_layerNoTaskInfo:setVisible(true)
			else
				self.ui.m_layerTaskInfo:setVisible(true)
			end
		end
	end
end

function CivilizedBusinessGroupSingleTaskCell:setGray(isGray)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spr1, isGray)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spr2, isGray)
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spr3, isGray)
	
	local colorConfig = colorArr[1]
	if isGray then
		colorConfig = colorArr[2]
	else
		colorConfig = colorArr[1]
	end

	self.ui.m_title:setColor(colorConfig[1])
	self.ui.m_lblTaskDes:setColor(colorConfig[2])
	self.ui.m_lblTaskProcess:setColor(colorConfig[2])
	self.ui.m_lblTaskCondition:setColor(colorConfig[2])
	self.ui.m_lblTaskTime:setColor(colorConfig[2])
	self.ui.m_lblIndex:setColor(colorConfig[3])
end

function CivilizedBusinessGroupSingleTaskCell:onClickGetTask()
	if self.m_gotoStatus == 2 then --放弃任务
		local function confirm()
			self.cbgCtrl:requestGetNextLink()
		end
		YesNoDialog:show(_lang("624233"), confirm)
	else -- 前往
		CCSafeNotificationCenter:postNotification("MsgCivilizedBusinessGroupCloseSingleTaskView")

		if self.info.task_go_type and  self.info.task_go then
			PopupViewController:call("removeAllPopupView")
			CCCommonUtilsForLua.jumpToTarget(self.info.task_go_type, self.info.task_go)
		end
	end
end

function CivilizedBusinessGroupSingleTaskCell:onClickGetReward()
	self.cbgCtrl:requestGetTaskReward(true)
end

function CivilizedBusinessGroupSingleTaskCell:onClickGoToSpecial()
	local view = Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSpecialTaskView"):create(self.info)
	PopupViewController:addPopupView(view)
end

function CivilizedBusinessGroupSingleTaskCell:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:setRewardIcon()
	end
end

function CivilizedBusinessGroupSingleTaskCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function CivilizedBusinessGroupSingleTaskCell:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end

	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function CivilizedBusinessGroupSingleTaskCell:update(dt)
	if self.info.taskBeginTime and self.info.taskEnd then
		local total = tonumber(self.info.taskEnd) - tonumber(self.info.taskBeginTime)
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = math.max(0, tonumber(self.info.taskEnd) - now)

		-- 普通任务
		if timeLeft > 0 then
			local str = "624202"
			self.ui.m_lblTaskTime:setString(getLang(str, CC_SECTOA(timeLeft/1000)))
			local percent = math.floor((total - timeLeft)*1000/total)/10
			percent = math.max(0, percent)
			percent = math.min(100, percent)
			self.ui.m_lblTaskProcess:setString(getLang("663510", percent .. "%"))
		else
			self.ui.m_lblTaskTime:setString("")
			self.ui.m_btnGetReward:setVisible(true)
			self.ui.m_lblTaskProcess:setString(getLang("663510", "100%"))
		end

		-- 特殊任务
		if self.info.isSpecial == 1 then
			self.ui.m_lblTaskProcess:setString(getLang("663510", self.info.taskValue .. "/" .. self.info.configValue ))
			if self.info.taskValue >= self.info.configValue then --完成任务
				self.ui.m_btnGetTask:setVisible(false)
				self.ui.m_btnGetReward:setVisible(true)
			else --未完成
				self.ui.m_btnGetTask:setVisible(true)
				self.ui.m_btnGetReward:setVisible(false)
				self.ui.m_lblTaskTime:setPositionY(70)
				if timeLeft > 0 then
					-- 前往
					self.m_gotoStatus = 1
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("4249717"))
				else
					-- 放弃任务
					self.m_gotoStatus = 2
					self.ui.m_lblTaskTime:setString(getLang("624209"))
					CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("624208"))
				end
			end
		end
	end
end

function CivilizedBusinessGroupSingleTaskCell:setRewardIcon()
    self.ui.m_listNode:removeAllChildren()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    local count = #rwdData
	if count == 0 then
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	end
    
    local function createGoodsIcon(itemId,num,type)        
        local node = cc.Node:create()
        local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
        node:addChild(spr_bg)
        local goodsNode = cc.Node:create()
        node:addChild(goodsNode)
        local itemData = {}
        if tonumber(type) == RewardTypeConfig.R_EQUIP then
            itemData.type = 1 --装备
        elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
            itemData.type = 2 --龙技能
        else
            itemData.type = 0 --道具
        end
		itemData.itemId = itemId
		itemData.desScale = 1
		itemData.num = num
        LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
            
        local label_spr = CCLoadSprite:createSprite("frame_03.png")
        label_spr:setFlipX(true)   
        label_spr:setAnchorPoint(ccp(1,0))
        label_spr:setPosition(ccp(45,-45))
        CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
        node:addChild(label_spr)

        local label1 = CCLabelIF:call("create","")
        label1:call("setString",tostring(num))
        label1:call("setFontSize",20)
        label1:setAnchorPoint(ccp(1,0))
        label1:setPosition(ccp(43,-45))
        node:addChild(label1)
        return node
    end

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)

    local dis_x = 30
    local dis_y = 30
    for k,v in pairs(rwdData or {}) do
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        scrollView:addChild(node)
        node:setPositionX(dis_x)
        node:setScale(0.6)
        node:setPositionY(dis_y)
        dis_x = dis_x + 65   
    end

    scrollView:setContentSize(cc.size(dis_x, viewSize.height))
    scrollView:setContentOffset(cc.p(0, 0))
end

return CivilizedBusinessGroupSingleTaskCell