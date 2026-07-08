--[[ 
	领主试炼界面
 ]]
local FestivalActivitiesBattlePassView = class("FestivalActivitiesBattlePassView", function() return PopupBaseView:create() end)
local default_ccb_ui = "game.activity.BattlePassNew.FestivalActivitiesBattlePassView_ui"

function FestivalActivitiesBattlePassView:create(actId, ccb_ui)
	local view = FestivalActivitiesBattlePassView.new()
    Drequire(default_ccb_ui):create(view, 5)
    if view:initView(actId) then
        return view
    end	
end

function FestivalActivitiesBattlePassView:initView(actId)	
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("doResourceByCommonIndex",3, true)
	registerTouchHandler(self)
	self:setTouchEnabled(true)
	self.actId = actId
	
	self.controller = require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
	self.controller:reqData(self.actId)
	self.curTag = -1
	self.taskBtnArr = {"m_btnDayTask","m_btnTask"}--,"m_btnReward"}
	self.taskBtnArrowArr = {"m_btnDayTaskArrow","m_btnTaskArrow"}--,"m_btnReward"}
	self.taskBtnBgArr = {"BTN_yeqian01.png","BTN_yeqian02.png"}
	self.leftTime = self.controller:getActivityLeftTime()

	self.ui.m_rootnode:setPositionY(-self.ui.m_rootnode:getContentSize().height)
	self.ui.m_tableViewProgress:setBounceable(false)
	self.ui.m_topRewardNode:setZOrder(1)
	self.ui.m_midNode:setZOrder(2)
	self.itemIdTbl = {}
	self.ui.m_downBtn:setZOrder(1)

	self:initBoxItemData()
	local castle_id = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "battlePass_avatar", "k7") or ""
	if castle_id == "" then
		self.ui.m_showAvatarNode:setVisible(false)
	else
		local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",castle_id,"icon")..".png"
		local spr = CCLoadSprite:createSprite(iconName,RewardTypeConfig.R_GOODS)
		self.ui.m_avatarIcon:addChild(spr)
		local params = {}
		params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
		params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
		params.isCreateNewParNode = true
		params.scale =1
		self.ui.m_avatarIcon:addChild(createParticlesNode(params))
	end

	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_nodeButton:setPositionY(Cocos_iPhoneXBottomSpace)
		self.ui.m_nodeBtn2:setPositionY(self.ui.m_nodeBtn2:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_nodeBtn1:setPositionY(self.ui.m_nodeBtn1:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_tableViewTask:setPositionY(self.ui.m_tableViewTask:getPositionY() + Cocos_iPhoneXBottomSpace) 
		self.ui.m_downBtn:setPositionY(self.ui.m_downBtn:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_taskBg:setPositionY(self.ui.m_taskBg:getPositionY() + Cocos_iPhoneXBottomSpace)
	end
	return true
end

-- 更新顶部
function FestivalActivitiesBattlePassView:refreshFloor( data )
	local level = tolua.cast(data,"CCInteger"):getValue()
	level = (math.floor((level + 5) / 5)) * 5
	
	if level > #self.controller.levelData then
		level = #self.controller.levelData
	elseif level < 5 then
		level = 5
	end
	self.ui.m_maxLevelDesL:setString(getLang("350291",self.controller.levelData[level].level))
	self:refreshMaxLevelItem(self.controller.levelData[level])
end

function FestivalActivitiesBattlePassView:refreshUI( dict )
	self.ui:setTableViewDataSource("m_tableViewProgress",  self.controller.levelData)
	--滚动到当前等级
    self:onSlideFirstCanRewardFloor()
	self:refreshTaskUI(self.curTag, false)
	self.ui.m_sprFree:setVisible(not self.controller.isVipUnlock)
	self.ui.m_sprPay:setVisible( self.controller.isVipUnlock)
    self.ui.m_lbLevel:setString(self.controller.level)

    local exp = 0
    for i = #self.controller.levelData, 1, -1 do
         if self.controller.level >= self.controller.levelData[i].level then
            exp = exp + self.controller.levelData[i].curLevelPoint
            break
        end
    end
    self.ui.m_exbarL:setString(exp + self.controller.exp)
    self.ui.m_exbarL:enableShadow(cc.c3b(0,0,0), cc.size(0,-2), 1)
    if #self.controller.levelData > (self.controller.level + 1) and self.controller.level > 0 then
		local nowCost = self.controller.levelData[self.controller.level].curLevelPoint
		local nextCost = self.controller.levelData[self.controller.level + 1].curLevelPoint
		local up = exp + self.controller.exp - nowCost;
		local down = nextCost - nowCost;
		local prencent = up / down
		prencent = prencent < 0 and 0 or prencent
		self.ui.m_expBar:setScaleX(math.min(1, prencent))
    end
    if #self.controller.levelData == self.controller.level then
		self.ui.m_expBar:setScaleX(1)
    end
    
    --self.ui.m_lbMoney:setString(self.controller.vipPrice)
    self.ui.m_btnActivate:setEnabled(not self.controller.isVipUnlock)
	--self.ui.m_lbMoney:setVisible(not self.controller.isVipUnlock)
    if self.controller.isVipUnlock  then
        self.ui.m_nodeEffect:removeAllChildren()   
	    local params = {}
		params.tblParticles = {"zhaiyue_guang1.plist"}
		params.tblPositions = {cc.p(0,0)}
		params.isCreateNewParNode = true
		self.ui.m_nodeEffect:addChild(createParticlesNode(params))	
		self.ui.m_lbActivite:setString(getLang("350292"))
    end
	---小红点
	for i=1,2 do
		local _count = self.controller:getCanGetRewardCount(i)
		self.ui["m_redDotNode"..i]:setVisible(_count > 0)
		self.ui["m_redDotLabel"..i]:setString(_count)
	end
	
	--刷新 vip解锁
	self.ui.m_btnLevelup:setEnabled(self.controller.level <= self.controller.maxLevel)
    self:updateBoxItemData()
end

function FestivalActivitiesBattlePassView:refreshVip(ref)
	local id = ref and ref:getCString()
	Dprint("refreshVip--",self.controller.exchangeId,id)
	if id and id == self.controller.exchangeId then
		self.controller.isVipUnlock = true
		self:refreshUI(nil)
		self.controller:reqData(self.actId)
	end

	if id and (id == "764080" or id == "764082") then
		self:updateBoxItemData()
	end
end

function FestivalActivitiesBattlePassView:showScoreFlyAni(dict)
	local data = dictToLuaTable(dict)
	local startPos = cc.p(data.startX,data.startY)
	self.ui.m_effectNode:setZOrder(999)
	self.ui.m_effectNode:removeAllChildren()
	
	local aniNode = cc.Node:create()
    self.ui.m_effectNode:addChild(aniNode)
    local fromPos = self.ui.m_effectNode:convertToNodeSpace(startPos)
    local toPos = cc.p(0,0)
    local moveto = cc.MoveTo:create(0.4, toPos)
    aniNode:setPosition(fromPos)
    local params = {}
    params.isCreateNewParNode = true
    params.tblParticles = {"ying_expF_3_gold.plist"}
    aniNode:addChild(createParticlesNode(params))
    local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
    aniNode:runAction(action)
end

function FestivalActivitiesBattlePassView:refreshTaskUI(tag,state)
	if tag < 1 or tag > 3 then return end
	for i=1, #self.taskBtnArr do
		local name = self.taskBtnArr[i]
		local arrowName = self.taskBtnArrowArr[i]
		if i ~= tag then
			CCCommonUtilsForLua:call("setButtonSprite", self.ui[name], self.taskBtnBgArr[2])
			self.ui[arrowName]:setVisible(true)
		else
			CCCommonUtilsForLua:call("setButtonSprite", self.ui[name], self.taskBtnBgArr[1])
			self.ui[arrowName]:setVisible(false)
		end
	end

	self.ui.m_tableViewTask:setVisible(tag ~= 3)

	local type = tostring(tag)
	--dump(self.controller.taskData[type],"FestivalActivitiesBattlePassView:refreshTaskUI")
	self.ui:setTableViewDataSource("m_tableViewTask", self.controller.taskData[type])
    if state then
		self:onSlide(tag)
    end
end

function FestivalActivitiesBattlePassView:onClickActivateBtn( ... )
	local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPayView"):create(self.controller)
	PopupViewController:addPopupView(view)     
end

-- 点击打开宝箱
function FestivalActivitiesBattlePassView:onClickLevelupBtn( ... )
	local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassBoxView"):create(self.actId)
	PopupViewController:addPopupInView(view)
end

-- 点击返回
function FestivalActivitiesBattlePassView:onClickBtnBack()
	PopupViewController:call("goBackPopupView")
end

function FestivalActivitiesBattlePassView:onClickTaskBtn(pSender, event)
	local tag = pSender:getTag()
	Dprint("onClickTaskBtn-----",tag,self.curTag)
	if tag < 1 or tag > 3 then return end

	self:refreshTaskUI(tag,true)
	self.curTag = tag 
end

function FestivalActivitiesBattlePassView:onClickPayBtn( )
	--dump("FestivalActivitiesBattlePassView:onClickPayBtn----")
	if self.controller.isVipUnlock then
		return
	end
	local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPayView"):create(self.controller)
	PopupViewController:addPopupView(view)
end

--预览
function FestivalActivitiesBattlePassView:onClickPreviewBtn( )
    local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPreView"):create(self.actId)
    PopupViewController:addPopupView(view)
end

--下拉
function FestivalActivitiesBattlePassView:onClickDownBtn()
	Dprint("FestivalActivitiesBattlePassView-----",tag,self.curTag)
	if self.ui.m_rootnode:getPositionY() == 0 then
		self:onSlide(self.curTag)
		for i=1, #self.taskBtnArr do
			local name = self.taskBtnArr[i]
			local arrowName = self.taskBtnArrowArr[i]
			CCCommonUtilsForLua:call("setButtonSprite", self.ui[name], self.taskBtnBgArr[2])
			self.ui[arrowName]:setVisible(true)
		end
	end
end

function FestivalActivitiesBattlePassView:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActivitiesBattlePass_refresh")
	registerScriptObserver(self, self.refreshFloor, "FestivalActivitiesBattlePass_floor")
	registerScriptObserver(self, self.showScoreFlyAni, "FestivalActivitiesBattlePass_flyAction")
	registerScriptObserver(self, self.refreshVip, PAYMENT_COMMAND_RETURN)
	self:updateBoxItemData()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
	end, 1, false))
	self:onUpdateTime(0)
end

function FestivalActivitiesBattlePassView:onExit()	
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_refresh")
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_floor")
    unregisterScriptObserver(self, "FestivalActivitiesBattlePass_flyAction")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function FestivalActivitiesBattlePassView:onUpdateTime(dt)
	if self.leftTime > 0 then
		self.leftTime =  self.leftTime - dt
		self.ui.m_lbTime:setString(getLang("4249502",CC_SECTOA(self.leftTime)))
	else
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
		self.ui.m_lbTime:setString("")
	end
end

function FestivalActivitiesBattlePassView:onClickDetailBtn()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("350253"))
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesBattlePassView:onSlide(tag)
	local name = self.taskBtnArr[tag]
	local arrowName = self.taskBtnArrowArr[tag]
	self.ui.m_rootnode:stopAllActions()
	if self.ui.m_rootnode:getPositionY() ~= 0 then
		local toPos = cc.p(self.ui.m_rootnode:getPositionX(),0)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_rootnode:runAction(moveto)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui[name], self.taskBtnBgArr[1])
		self.ui[arrowName]:setVisible(false)
	elseif self.curTag == tag then
		self.ui.m_rootnode:setPositionY(-1)
		local toPos = cc.p(self.ui.m_rootnode:getPositionX(),-self.ui.m_rootnode:getContentSize().height)
		local moveto = cc.MoveTo:create(0.4, toPos)
		self.ui.m_rootnode:runAction(moveto)
		CCCommonUtilsForLua:call("setButtonSprite", self.ui[name], self.taskBtnBgArr[2])
		self.ui[arrowName]:setVisible(true)
		self.curTag = -1;
	end
end

function FestivalActivitiesBattlePassView:refreshMaxLevelItem( info )
   	--奖励item
	local function createItem( data,parentNode )  
    	parentNode:removeAllChildren()      
		if data then
			local node = cc.Node:create()
			parentNode:addChild(node)
			local itemData = {}
			itemData.type =  data.type
			itemData.itemId = data.itemId
			itemData.num  = data.itemNum
			itemData.hot = data.hot

			local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
			parentNode:addChild(itemNumLabel)
			itemNumLabel:setAnchorPoint(1, 0.5)
			itemNumLabel:setPosition(cc.p(68,-30))

			LibaoCommonFunc.createItemInfoShow(itemData, node, 78, nil, itemNumLabel, nil, true)
			local frame = CCLoadSprite:call("getSF", self:getItemBg(itemData.itemId,itemData.type))
			if frame then
				node:getChildByTag(GOODS_BG_TAG):setSpriteFrame(frame)
				node:getChildByTag(GOODS_BG_TAG):setScale(1)
				node:getChildByTag(GOODS_BG_TAG):setPositionY(-15)
			end

			-- --特效
			if itemData.hot then
				local params = {}
				params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
				params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
				params.isCreateNewParNode = true
				params.scale =1
				parentNode:addChild(createParticlesNode(params))
			end
		end
	end
	createItem(info.freeReward,self.ui.m_leftNode)
	createItem(info.payReward,self.ui.m_rightNode)     
end

function FestivalActivitiesBattlePassView:getItemBg(itemId,type)
    local color = self.controller:getItemColor(itemId,type) 
 	local image = {"BG_Guozhan_item_1.png","BG_Guozhan_item_2.png","BG_Guozhan_item_3.png","BG_Guozhan_item_4.png", "BG_Guozhan_item_5.png","BG_Guozhan_item_6.png"}
	return image[color+1] ==nil and "BG_Guozhan_item_1.png" or image[color+1]
end

function FestivalActivitiesBattlePassView:onTouchBegan(x, y)
    if touchInside(self.ui.m_taskBg, x, y) and self.ui.m_rootnode:getPositionY() == 0 then
        self.ui.m_tableViewProgress:setTouchEnabled(false)
        return true
    end
    return false
end

function FestivalActivitiesBattlePassView:onTouchMoved(x, y)
end

function FestivalActivitiesBattlePassView:onTouchEnded(x, y)
	self.ui.m_tableViewProgress:setTouchEnabled(true)
end

function FestivalActivitiesBattlePassView:onSlideFirstCanRewardFloor()
    local offest = self.ui.m_tableViewProgress:getContentOffset()
    local level = self.controller.level
	for i=1, #self.controller.levelData do
		if self.controller.level >= self.controller.levelData[i].level then
		   if (self.controller.levelData[i].freeState > 0 and self.controller.levelData[i].freeState == 1 ) or (self.controller.levelData[i].payState >0 and self.controller.levelData[i].payState == 1) then
				level = self.controller.levelData[i].level
				break
		   end
	   end
	end
	Dprint('FestivalActivitiesBattlePassView:onSlideFirstCanRewardFloor', self.controller.level, level)
    level = level - 1
	level = level < 0 and 0 or level
	local y = self.ui.m_tableViewProgress:getViewSize().height - self.ui.m_tableViewProgress:getContentSize().height 
	y = y + level * 169    
    self.ui.m_tableViewProgress:setContentOffset(cc.p(offest.x, y))
end

function FestivalActivitiesBattlePassView:initBoxItemData( ... )
	self.itemIdTbl = {}
	if self.controller.openBoxCfg then
		local cost = self.controller.openBoxCfg.cost
		local costArr = string.split(cost, "|")
		for i = 1, #costArr do
			local itemArr = string.split(costArr[i], ";")
			if #itemArr > 1 then
				self.itemIdTbl[#self.itemIdTbl + 1] = itemArr[1]
			end
		end
		self:updateBoxItemData()
	end
end

function FestivalActivitiesBattlePassView:updateBoxItemData( ... )
	if #self.itemIdTbl < 2 then
		return
 	end
	self.ui.m_boxNumL:setString(self:getItemNumById(self.itemIdTbl[1]))
	self.ui.m_keyNumL:setString(self:getItemNumById(self.itemIdTbl[2]))
end

function FestivalActivitiesBattlePassView:getItemNumById( itemId )
	local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId)) --//获取新手迁城道具
	local itemNum = info ==nil and 0  or info:call("getCNT")
	return itemNum
end

function FestivalActivitiesBattlePassView:onClickShowAvatar()
	local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create()
	PopupViewController:addPopupView(view)
end

return FestivalActivitiesBattlePassView