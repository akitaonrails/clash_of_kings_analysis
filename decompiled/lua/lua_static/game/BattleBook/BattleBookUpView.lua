--战技书 创建激活升级界面
local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")
local BattleBookUpView = class("BattleBookUpView", function( )
	  return PopupBaseView:create()
end)
local BattleBookSkillBall = class("BattleBookUpView",cc.Node)


local UI_STATE = {
	NOT_CREATE = 1,--没创建
	UP_BASE = 2,--普通升级
	UP_ADVANCE = 3, --升级进阶
	GENERATION_ACTIVE = 4 --激活战技页
}
local UI_PAGE = {
	DEFAULT = 1,--战技1页
	PAGE_2 = 2,--战技2页
}

local isPlayAction = false 
function BattleBookUpView:create(bookUuid)
	local view = BattleBookUpView.new()
	Drequire("game.BattleBook.BattleBookUpView_ui"):create(view, 1)
	if view:initView(bookUuid) then return view end
end

function BattleBookUpView:initView(bookUuid) 

	self.isPowerUpdate = false
	self.old_power = 0
	
	self:initNode(bookUuid)

	cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
    
	
    -- local function onNodeEvent( event )
	-- 	if event == "enter" then
	-- 		self:onEnter()
	--     elseif event == "exit" then
	-- 		self:onExit()
	--     end
	-- end
	-- self:registerScriptHandler(onNodeEvent)

	self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(self.ui.m_listNode:getContentSize())
	self.ui.m_listNode:addChild(self.scrollView)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setContentSize(self.ui.m_listNode:getContentSize())
	self.scrollView:setDelegate()
	self.scrollView:setPosition(cc.p(0, 0))
	self.scrollView:setAnchorPoint(cc.p(0, 0))
     
	self:initCResponseHandler()
    
	local startPosX,startPosY = self.ui.m_powerAniNode:getPosition()
	local endPosX,endPosY = self.ui.m_pNodePEnd :getPosition()
	self.points,self.beziercofig =  utils.calculateCurvedBezier(ccp(startPosX,startPosY + 50),ccp(endPosX,endPosY),2,3)
	return true
end

function BattleBookUpView:initNode(bookUuid) 
    self.bookUuid = bookUuid
	self.ballNode = {}
	self.curWearType = BattleBookConst.WEARTYPE.HERO --1 英雄佩戴 2阵法佩戴
	self.config = BattleBookCtl:getConfig()
    self.curBallIdx = 1
	self.bookInfo = BattleBookCtl:getBookInfoByUuid(bookUuid)
	self.aymyType = bookUuid ~= "" and tonumber(self.bookInfo.armyType) or 1
	self.maxGeneration = self.config:getMaxGeneration()

	self.curPageIdx = 1
	self.onKeyLevelUpItemEnough = false
	self.prePageIdx = self.curPageIdx
	self:refreshView()
	--self.ui.m_titleTxt:setString(bookUuid ~= "" and self.bookInfo.bookName or getLang("362020"))
	--添加选择技能球的spine
	BattleBookCtl:addSpine("BattleBookSelect","xuanzhong",self.ui.m_nodeBallSelect)
	--添加灯spine
	BattleBookCtl:addSpine("BattleBookDeng","deng_glow",self.ui.m_nodeDeng)
	BattleBookCtl:addSpine("BattleBookDeng","star_glow",self.ui.m_nodeDeng)
	--箭头spine
	BattleBookCtl:addSpine("BattleBookArrowR","animation",self.ui.m_pArrow)
	
	if  self.bookUuid == "" then
		--没有创建战技书，弹出选择兵种界面
		local function playEnd()
			self:onClickChangeArmy()
		end
		--延时弹出倒计时
		runTimeDelayFunc(self, playEnd, 0.1)
	end
    return true
end


function BattleBookUpView:updatedDrectUpNode(str)
		self.ui.m_directUpNode:removeAllChildren()
    
		local function cbFun ()
			 if not self.onKeyLevelUpItemEnough then
					if self.m_bookItemId then
						self:showItemBuy(self.m_bookItemId)
					else
						LuaController:flyHint("", "", getLang("683373")) 
					end
					return
			 end

			local function callfunc()
				BattleBookCtl:reqOneKeyLevelUpData(self.bookUuid, self.curPageIdx)
			end  
			 YesNoDialogExp(getLang("53109802"), getLang("53109817"), callfunc, {itemCostStr=str})
			-- local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
			-- local view = YesNoDialog3.create("", getLang("53109817"), callfunc, {oneBtnOK = false})  	
			-- PopupViewController:addPopupView(view)
		end

		local canUpFunc = function()
			  local uiState = self:getUIState()
			  return uiState ~= UI_STATE.NOT_CREATE and uiState ~= UI_STATE.GENERATION_ACTIVE
		end 
	node = Drequire("game.CommonPopup.DirectUpNode"):create({directCostStr = str,confirmFunc = cbFun ,canUpFunc = canUpFunc})
	node:setTag(1)
	self.ui.m_directUpNode:addChild(node)
	node:refreshItem()

end 

function BattleBookUpView:refreshOneKeyLevelUpNode()
	self.m_bookItemId = nil
	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[self.curBallIdx]
	self.ui.m_directUpNode:setVisible(true)
	local ret = CCCommonUtilsForLua:getPropByIdGroup("data_config","tactics_book_config","k14")
	local uiState = self:getUIState()

	 
      
	if not ret or ret == "" or uiState == UI_STATE.NOT_CREATE or uiState == UI_STATE.UP_ADVANCE then
		self.ui.m_directUpNode:setVisible(false)
	else
         
		local isAllMax = true 
		for  k, v in pairs(baseConfigs)  do 
			local curLv =  self.bookInfo and self.bookInfo.levels[tonumber(v.index)] or 0
			local nextlv = math.min(tonumber(v.maxLv),curLv+1)
			if v.skillType == "1" and  (not (curLv and nextlv and tonumber(curLv) >= tonumber(nextlv)))   then
				isAllMax = false 
				break
			end 
		end 
		
		
		self.ui.m_directUpNode:setVisible(false)
	
		local info = string.split(ret, "|")
		local maxIdx = #info

		local data = info[self.curPageIdx]
		if data and  (not isAllMax)  and  self.curPageIdx <= maxIdx then
				self.ui.m_directUpNode:setVisible(true)
			self:updatedDrectUpNode(data)
			local itemInfo = string.split(data, ";")
			local itemId = itemInfo[1]
			local itemUseNum = itemInfo[2]
			local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
			if tinfo then
				self.m_bookItemId = itemId
				local count = tinfo:call("getCNT")
				self.ui.m_itemNumTxt:setString(itemUseNum.." / "..count)
				if tonumber(count) >= tonumber(itemUseNum) then
					self.ui.m_itemNumTxt:setColor(cc.c3b(182, 158, 119))
					self.onKeyLevelUpItemEnough = true
				else
					self.ui.m_itemNumTxt:setColor(cc.c3b(255, 0, 0))
					self.onKeyLevelUpItemEnough = false
				end
			end
		end
		
	end
end

function BattleBookUpView:refreshUI(uuid)
	if uuid then
		self.bookUuid = uuid
		self.bookInfo = BattleBookCtl:getBookInfoByUuid(uuid)
		self.aymyType = self.bookInfo.armyType
	end

	self.isPowerUpdate = true 
	self:refreshPage(self.curPageIdx)
	self:refreshOneKeyLevelUpNode()
	self.upgrading = false
end

function BattleBookUpView:addAndUpdatePower(node, powerNum, lbColor)
    local bg = node:getChildByTag(1)
    if not bg then
        local bgframe = cc.SpriteFrameCache:getInstance():getSpriteFrame("Common666_zhandoulidi.png")
        bg = cc.Sprite:createWithSpriteFrame(bgframe)
        node:addChild(bg,1,1)
    end
    local iconScale = 0.7
    local icon = node:getChildByTag(2)
    if not icon then
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("Common666_zhandouli.png")
        icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setScale(iconScale)
        icon:setAnchorPoint(0,0.5)
        node:addChild(icon,1,2)
    end
    local label = node:getChildByTag(3)
    if not label then
        label = cc.Label:createWithSystemFont(CC_CMDITOA(powerNum), "Helvetica", 18, cc.size(0.0,0))
        label:setColor(lbColor or cc.c3b(240,218,96))
        label:setAnchorPoint(1,0.5)
        node:addChild(label,1,3)
    end

    label:setString(CC_CMDITOA(powerNum))
    local iconSizeW = icon and icon:getContentSize().width * iconScale or 0
    local lbWidth = label and label:getContentSize().width or 0
    local totalWidth = iconSizeW + 10 + lbWidth
    label:setPosition(totalWidth*0.5,0)
    icon:setPosition(-totalWidth*0.5,0)

    return node
end

function BattleBookUpView:refreshPage(page)
	self.ui.m_titleTxt:setString(self.config:getBookTitleDesc(page))
	local armyIcon = BattleBookCtl:getAymySelectIconByType(self.aymyType)
	self.ui.m_sprArmy:setSpriteFrame(CCLoadSprite:call("getSF",armyIcon.."2.png"))
    local baseConfigs = self.config:getBaseConfigsByArmy(page,self.aymyType)
	local power = 0
	for i,v in ipairs( baseConfigs) do
		if not self.ballNode[i] then
			local skillBall = BattleBookSkillBall:create(v,function (idx)
				self:clickBall(idx)
			end)
			skillBall.posIdx = i
			self.ui.m_nodeBall:addChild(skillBall)
			skillBall:setPosition(self.ui["m_node"..i]:getPosition())
			skillBall:setScale(self.ui["m_node"..i]:getScale())
			self.ballNode[i] = skillBall
		end
		local level = self.bookInfo and self.bookInfo.levels[tonumber(v.index)] or 0 
		self.ballNode[i]:refreshBall(v,level)

		--单个战技球战斗力
		power = power + BattleBookCtl:getTacticsBookPower(v.id, tostring(level))
	end

	local addPowerNum = power - self.old_power
    self.old_power = power
	--全部战技球总战力
	-- self.ui.m_lblPower:setString(CC_CMDITOA(power))
	self:addAndUpdatePower(self.ui.m_nodePower,power)
	self.ui.m_nodePower:setVisible(power > 0)
	-- self.ui.m_nodePower:setPositionX(320 - (40+self.ui.m_lblPower:getContentSize().width)/2)
   
	if self.isPowerUpdate and addPowerNum >0 then
		self.isPowerUpdate = false
		self:addPowerAni(addPowerNum)
	end 
	-- 设置守城
	local uiState = self:getUIState()
	local showGuard = CCCommonUtilsForLua:isFunOpenByKey("battle_book_guard_ui")  and uiState ~= UI_STATE.NOT_CREATE and page == UI_PAGE.DEFAULT
	self.ui.m_Guard:setVisible(showGuard)
	self.ui.m_pageNode:setVisible(self.maxGeneration > 1 and uiState ~= UI_STATE.NOT_CREATE)
	self.ui.m_pageProDesc:setString(string.format("%d/%d",page,self.maxGeneration))
	if not self.pageProDescPosY then
		self.pageProDescPosY = self.ui.m_pageProDesc:getPositionY()
	end
	local posY = showGuard and self.pageProDescPosY or self.pageProDescPosY+30
	self.ui.m_pageProDesc:setPositionY(posY)

	self:setBallSelectSpinePos(self.curBallIdx)
    self:refreshDownUI(self.curBallIdx)
	if self.bookInfo then
		-- 守城
		if self.bookInfo.state == "1" and self.bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then
			self.ui.m_guardLabel:setString(getLang('361087'))--守城使用中
		else
			self.ui.m_guardLabel:setString(getLang('361086'))--设置守城
		end
		--创建战技书后放电流等特效
		self:setActivateSpine()
	end
end

function BattleBookUpView:refreshDownUI(ballIdx)

    --刷新属性
    local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[ballIdx]
	self.ui.m_nodeEffectBase:setVisible(baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE)
	self.ui.m_nodeEffectAdvance:setVisible(baseConfig.skillType == BattleBookConst.SKILLTYPE.UPGRADE)
	self.ui.m_scale9Spritebg1:setVisible(baseConfig.skillType == BattleBookConst.SKILLTYPE.UPGRADE)
	self.ui.m_scale9Spritebg2:setVisible(baseConfig.skillType ~= BattleBookConst.SKILLTYPE.UPGRADE)
	local curLv =  self.bookInfo and self.bookInfo.levels[tonumber(baseConfig.index)] or 0
	self.ui.m_lbDesc:setString(getLang(baseConfig.desc))
    if baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE then
		self:refreshBase(baseConfig,curLv)
	elseif baseConfig.skillType == BattleBookConst.SKILLTYPE.UPGRADE then
        self:refreshUpgrade(baseConfig,curLv)
	end
    --刷新底部按钮状态
    local uiState = self:getUIState()	
	local buttonTitle = ""
	local tipDesc = ""
	local isMaxLv = false
    self.ui.m_lbMax:setVisible(false)
	local isUseItemVisible =  false
	if uiState == UI_STATE.NOT_CREATE then
		--没有创建
		buttonTitle = "361002"--创建战技书
		isUseItemVisible = true
	elseif uiState == UI_STATE.GENERATION_ACTIVE then
		buttonTitle = "364523"--激活战技页
		isUseItemVisible = true
	elseif uiState == UI_STATE.UP_BASE then
		buttonTitle = "361004"--361004=升级
		isUseItemVisible = curLv < tonumber(baseConfig.maxLv)
		isMaxLv = curLv >= tonumber(baseConfig.maxLv)
	else
		buttonTitle = "361003"--361003=升级战技
	   local isBtnEnabled,_,activateLV = self:getIsAdvanceActivate(baseConfig,curLv)
	   isMaxLv = curLv >= tonumber(baseConfig.maxLv)
	   if not isMaxLv then
		  tipDesc = getLang("361023",activateLV)--361023=每个基础技能达到{0}级可激活
	   end
	   self.ui.m_btn:setEnabled(isBtnEnabled)
	end
	self.ui.m_nodeUse:setVisible(isUseItemVisible)
	self.ui.m_lbMax:setVisible( isMaxLv)
    self.ui.m_lbTip:setString(tipDesc)
	self.ui.m_btn:setVisible(not isMaxLv)
    
	if isUseItemVisible then
		self:refreshItem()
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang(buttonTitle))
	-- 战技激活
	local isActivateShow = baseConfig.skillType == BattleBookConst.SKILLTYPE.UPGRADE and uiState ~= UI_STATE.NOT_CREATE and uiState ~= UI_STATE.GENERATION_ACTIVE
	local isActivateId = "146314"
	if isActivateShow then
		local effectIndex = self.bookInfo and self.bookInfo.effectIndex or "6"
		local effectState = effectIndex ~= baseConfig.index
		self.ui.m_btnActivate:setEnabled(effectIndex ~= baseConfig.index) 
		isActivateId = effectState and isActivateId or "350278"
	end
	self.ui.m_btn:setPositionX(isActivateShow and 170 or 320)
	self.ui.m_btnActivate:setPositionX(isMaxLv and 320 or 470)
	self.ui.m_btnActivate:setVisible(isActivateShow) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnActivate, getLang(isActivateId))
end
function BattleBookUpView:setActivateSpine()
	local showState = self:updateDianSpine(true)
	if not showState then 
		return 
	end

	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[6]
	local curLv =  self.bookInfo and self.bookInfo.levels[tonumber(baseConfig.index)] or 0
	local posIdx = {}
	if curLv == 0 then
		local _ ,posdata= self:getIsAdvanceActivate(baseConfig,curLv)
		for i,v in ipairs(posdata) do
			posIdx[i] = self.ballNode[v].posIdx
		end
	else
		--进阶技能等级>0 时，全部显示
		posIdx = {1,2,3,4,5}
	end
	if  #posIdx > 0 and not self.liuguangSpine then
		self.liuguangSpine = BattleBookCtl:addSpine("BBLiuguang","",self.ui.m_nodeBall)
		self.liuguangSpine:setPosition(self.ui.m_node6:getPosition())
	end
	if self.liuguangSpine then
		self.liuguangSpine:setVisible(#posIdx > 0)
		local liuguangName =  #posIdx == 5 and "liuguang_3" or "liuguang_2"
		self.liuguangSpine:setAnimation(0, liuguangName, true)
	end
	--创建电流特效
	if  #posIdx > 0 then
		local dianliuName = {"dianliu1","dianliu3","dianliu4","dianliu5","dianliu2"}
		for i,v in ipairs(posIdx) do
			if not self["dianliuSpine"..v] then
				self["dianliuSpine"..v] = BattleBookCtl:addSpine("BattleBookDian",dianliuName[v],self.ui.m_nodeDianSpine)
			end
		end
	end
	for i=1,5 do
		if self["dianliuSpine"..i] then
			self["dianliuSpine"..i]:setVisible(table.contains(posIdx,i))
		end
	end
end
function BattleBookUpView:refreshBase(baseConfig,curLv)
	local upConfig = self.config:getUpConfigByLv(baseConfig.id,curLv) 
	
	local nextlv = math.min(tonumber(baseConfig.maxLv),curLv+1)
	local nextConfig = self.config:getUpConfigByLv(baseConfig.id,nextlv) 
	local nextDesc = self.config:getEffectConfig(nextConfig)
	
	local curDesc = self.config:getEffectConfig(upConfig)
	self.ui.m_baseLv:setString("Lv."..curLv)
	self.ui.m_baseLvNext:setString("Lv."..nextlv)
	self.ui.m_lbEffect:setString(nextDesc.dialog)
	self.ui.m_baseValue:setString(curDesc and curDesc.value or 0)
	self.ui.m_baseValueNext:setString(nextDesc.value)
    
    
	if isPlayAction then 
		CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_baseLvNext,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_baseLvNext))
		CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_baseValueNext,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_baseValueNext))
		isPlayAction = false
	end 
	
end

function BattleBookUpView:refreshUpgrade(baseConfig,curLv)
	local curConfig = self.config:getUpConfigByLv(baseConfig.id,curLv) 
	local desc = self.config:getEffectConfig(curConfig,self.curWearType)
	self.ui.m_lblv:setString(curLv)
	self.ui.m_lbUpDesc:setString(desc.dialog)
	for i=1,2 do
		self.ui["m_btnWear"..i]:setEnabled(i~=self.curWearType)
	end
end

function BattleBookUpView:refreshItem()
	local use = 0
	local itemId =""
	local uiState = self:getUIState()	
    if self.bookUuid ~= "" then
		if uiState == UI_STATE.GENERATION_ACTIVE then
			local itemData = self.config:getActivateCfgByGeneration(self.curPageIdx)
			use = itemData.use
			itemId = itemData.itemId
		else
			--升级
			local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
			local baseConfig = baseConfigs[self.curBallIdx]
			local itemId1,use1 = self:getUpUse(baseConfig)
			use = use1
			itemId = itemId1
		end
	else
		 itemId = self.config:getCreateBookItem()
		 use  = self.config:getCreateBookUse()
	end
	self.ui.m_nodeItem:removeAllChildren()
	local itemData = {type=0,itemId=itemId}
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 50, nil, nil, nil, true)
	self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
	local cnt = getToolCount(itemId)
	self.ui.m_lbUse:setString(CC_ITOA_2K(cnt).."/"..CC_CMDITOA(use))
    self.useItemId = itemId
	
	self.ui.m_btn:setEnabled(getToolCount(itemId) >= use)
	local color = getToolCount(itemId) >= use and ccc3(255,255,255) or ccc3(255,0,0)
	self.ui.m_lbUse:setColor(color)
	
end
function BattleBookUpView:getUpUse(baseConfig)
	local curLv = self.bookInfo.levels[tonumber(baseConfig.index)]
	local nextlv = math.min(tonumber(baseConfig.maxLv),curLv+1)
	local nextConfig = self.config:getUpConfigByLv(baseConfig.id,nextlv) 
	local item = string.split(nextConfig.itemStr,";")
	return item[1],tonumber(item[2])
end
function BattleBookUpView:getIsAdvanceActivate(baseConfig,curLv)
	local nextlv = math.min(tonumber(baseConfig.maxLv),curLv+1)
	local nextConfig = self.config:getUpConfigByLv(baseConfig.id,nextlv) 
	local activateLV = 0
	local posidx = {}--已达到激活等级基础技能index
	local allCount = 0--已达到激活等级基础技能要求总数量
	if nextConfig.levelConds then  -- 1;10|2;10|3;10|4;10|5;10
		local levelConds = string.splitNSep(nextConfig.levelConds,"|;")
		allCount = #levelConds
		activateLV = levelConds[1][2]
		for i,v in ipairs(levelConds) do
			local index = tonumber(v[1])
			local ballIndex = index
			if tonumber(baseConfig.generation) > 1 then
				ballIndex = index + (tonumber(baseConfig.generation) - 1) * 6
			end
			local lv = tonumber(v[2])
			if self.bookInfo and self.bookInfo.levels[ballIndex] >= lv then
				table.insert(posidx,index)
			end
		end
	end
	return #posidx == allCount,posidx,activateLV
end
function BattleBookUpView:getUIState()
	if self.bookUuid == "" then
		return UI_STATE.NOT_CREATE
	else
		if self.curPageIdx > UI_PAGE.DEFAULT and self.bookInfo then 
			local curActivatesState = BattleBookCtl:getActivateState(self.bookInfo, self.curPageIdx)
			if not curActivatesState then
				return UI_STATE.GENERATION_ACTIVE
			end
		end

		local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
		local baseConfig = baseConfigs[ self.curBallIdx]
		return  baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE and UI_STATE.UP_BASE or UI_STATE.UP_ADVANCE
	end
end
---播放旋转动画 转到1号位值-----------------------------
function BattleBookUpView:playAction(clickBallIdx)
    local ANGLE = BattleBookConst.BALL_POS_DU
	local SCALE = BattleBookConst.BALL_SCALE
	local LEN = 5
	--ANGLE = {270,180,130,50,0}
	local targetPos = 1
	local clickPos = self.ballNode[clickBallIdx].posIdx
	-- 逆时针:1 顺时针:-1
	local direct =  math.abs(ANGLE[clickPos] - 270) <180 and 1 or -1
	local tap = math.abs(targetPos - clickPos)
	tap = (direct*tap + LEN)%LEN
	if tap ==0 then return end
	local allTime = tap * 0.3
	self.ui.m_nodeDianSpine:setVisible(false)
	for i=1,LEN do
		local ball = self.ballNode[i]
		local startIdx =  ball.posIdx
		local startAngle = ANGLE[ball.posIdx]
		--更新球的位置
		local endIdx = ball.posIdx - tap * direct
		if endIdx <= 0 then
		   endIdx = endIdx + LEN
		elseif endIdx > LEN then
		   endIdx = endIdx - LEN
		end
		ball.posIdx = endIdx
        local endAngle = ANGLE[endIdx] 
		local sub = startAngle - endAngle
	    if direct == 1 then
			--逆时针
			endAngle =  sub > 0 and endAngle +360  or endAngle
		elseif direct == -1 then
			--顺时针
			startAngle = sub > 0 and startAngle or startAngle +360
		end
		local startTime = WorldController:call("getTime")
		
        local action =   cc.ActionFloat:create(allTime,startAngle,endAngle,function ( angle )
			local t = (WorldController:call("getTime") -  startTime)/1000/allTime
		    local scale = SCALE[startIdx] + (SCALE[endIdx] - SCALE[startIdx]) * t
             self:setPositionByAngle(angle,ball,scale)
             if endAngle == angle then
				ball:setBallEnabled(true)
				ball:setScale( self.ui["m_node"..ball.posIdx]:getScale())
				--旋转结束
				self.ui.m_nodeDianSpine:setVisible(i == LEN) 
				if i == LEN then
					self:setActivateSpine()
				end
			end
			if clickPos == startIdx then
				--更新点击的球的选择特效位置
				self:setBallSelectSpinePos(clickBallIdx)
			end
         end)
		 ball:stopAllActions()
		 ball:runAction(action)
		 ball:setBallEnabled(false)
	end
end
function BattleBookUpView:setPositionByAngle( angle ,ball,scale)
	--转成弧度
	local x1,y1 = self.ui.m_zhongxin:getPosition()
	local A = BattleBookConst.AR
	local B = BattleBookConst.BR
	local pi = math.pi
	local value = angle*pi/180
	local x =  x1 + A * math.cos(value)
	local y = y1 + B * math.sin(value)
	ball:setPosition(ccp(x,y))
	ball:setScale(scale)
end
function BattleBookUpView:setBallSelectSpinePos(clickBallIdx)
	local ball = self.ballNode[clickBallIdx]
    if not ball then return end
	self.ui.m_nodeBallSelect:setPosition(ball:getPosition())
	self.ui.m_nodeBallSelect:setScale( clickBallIdx < 6 and ball:getScale() or BattleBookConst.BALL_SCALE[clickBallIdx])
end
----------------------------------------------
function BattleBookUpView:clickBall(ballIdx)
	if ballIdx == self.curBallIdx then
		return
	end
	self.curBallIdx = ballIdx
	self:refreshDownUI(ballIdx)
	self:setBallSelectSpinePos(ballIdx)
	if ballIdx == 6 then
		return
	end
	--播动画
	self:playAction(ballIdx)
end

function BattleBookUpView:onClickAdd()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.useItemId)
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--9461440=今日礼包已购买完
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461440"))
	end
end

function BattleBookUpView:onClickChangeArmy()
	local function playEnd()
		self:updateDianSpine(false)
	end
	local view = Drequire("game.BattleBook.BattleBookSelectArmy"):create( self.aymyType,function (armyType)
		  if self.bookUuid ~= "" then
			--策划要求spine重新恢复一下
		    self.ui.m_nodeDianSpine:setVisible(false)
	        runTimeDelayFunc(self, playEnd, 0.2)
			return
		  end
		  self.aymyType = armyType
		  self:refreshPage(self.curPageIdx)
		 
	end,self.bookUuid)
	PopupViewController:addPopupView(view)
end
function BattleBookUpView:onClickBtnWear(pSender, event)
	local tag = pSender:getTag()
	if tag == self.curWearType then
		return
	end
	self.curWearType = tag
    self:refreshDownUI(self.curBallIdx)
end


function BattleBookUpView:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 2
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 
		if not tolua.isnull(self) then
			local state = self:getUIState()
			local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
			local baseConfig = baseConfigs[self.curBallIdx]
			local ballIndex = tonumber(baseConfig.index)
			if state == UI_STATE.UP_BASE then
				self.upgrading = true
				BattleBookCtl:reqUP(self.bookUuid,ballIndex)
			--	self.mCResponse:refreshRequestNum()
			    isPlayAction = true
			else 
				self.mCResponse.m_touchIdx = 0
			end 
		end
	end 


	params.longPress_data.requestCallback = callBack
	--params.continuou_data.offest = ccp(0,0)
	params.clickBtn = self.ui.m_btn
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 



function BattleBookUpView:onClickBtnAttr()
	--跳转属性界面
	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[self.curBallIdx]
	local view = Drequire("game.BattleBook.BattleBookAttrView"):create(baseConfig,self.curWearType)
    PopupViewController:addPopupView(view)
end
function BattleBookUpView:onClickAllAttr()
	local view = Drequire("game.BattleBook.BattleBookAllAttrView"):create(self.bookInfo,self.aymyType)
    PopupViewController:addPopupView(view)
end
function BattleBookUpView:onClickBtn()
	local state = self:getUIState()
	self.ui.m_btn:setEnabled(false)
	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[self.curBallIdx]
	local ballIndex = tonumber(baseConfig.index)
	if state == UI_STATE.NOT_CREATE then
		local len = #BattleBookCtl:getCreateBookUuid()
		BattleBookCtl:reqCreateBook(self.curPageIdx,self.aymyType,getLang("361001").. len + 1)
	elseif state == UI_STATE.UP_BASE then
		self:onCResponseFunction("refreshClickNum")
		self.upgrading = true
		isPlayAction = true 
		BattleBookCtl:reqUP(self.bookUuid,ballIndex)
	elseif state == UI_STATE.UP_ADVANCE then
		BattleBookCtl:reqAdvanceUP(self.bookUuid,ballIndex)
	elseif state == UI_STATE.GENERATION_ACTIVE then
		BattleBookCtl:reqActivateSkill(self.bookUuid,self.curPageIdx)
	end
end
function BattleBookUpView:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("361007"))
	PopupViewController:addPopupView(view)
end
-- 设置守城
function BattleBookUpView:onClickSetGuard()
	local state = self.bookInfo.state
	local dialog = getLang('361084') -- 默认空闲 --是否将此阵法设置为守城阵法
	local operType = 1 
	if self.bookInfo.onType == BattleBookConst.WEARTYPE.HERO then
		local name = ""
		if string.isNilOrEmpty(self.bookInfo.on) == false then
			name  = getLang(CCCommonUtilsForLua:getPropByIdGroup("general_base",self.bookInfo.on, "name"))
		end
		YesNoDialog:show(getLang('361080', name)) -- 已穿请卸
		return
	elseif self.bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then
		if state == "0" then 
			local guardUuid = BattleBookCtl:getGuardBookUuid()
			if not string.isNilOrEmpty(guardUuid) then
				dialog = getLang('361082') --设置将替换原有
			end
		elseif state == "1" then -- 守城中
			operType = 2
			dialog = getLang('361085') --是否取消此阵法为守城阵法
		elseif state == "2" then -- 出征中
			YesNoDialog:show(getLang('361081'))
			return
		end
	end

	local function confirmFunc()
		BattleBookCtl:reqOperateGuard(self.bookUuid, operType) 
	end
	YesNoDialog:show(dialog, confirmFunc)
end
-- 战技激活/取消
function BattleBookUpView:onClickBtnActivate()
	local setAngelKey = getLang("361083")
	local function confirmFunc()
		local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
		local baseConfig = baseConfigs[self.curBallIdx]
		local ballIdx = tonumber(baseConfig.index)
		BattleBookCtl:reqSetEffectiveIndex(self.bookUuid, ballIdx) 
	end
	YesNoDialog:show(setAngelKey, confirmFunc)
end
function BattleBookUpView:onPaySuccess()
	self:refreshItem()
	self:refreshOneKeyLevelUpNode()
end
function BattleBookUpView:onEnter( )
    BattleBookCtl:getEvent('msg_BattleBook_refresh'):add(self.refreshUI,self)
	self:setTitleName(getLang("362020"))
	registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
    
    self:onCResponseFunction("onEnter")
    
	--self.ui.m_lb2:setString("Lv."..getLang("102203"))

	self.touchLayer:setTouchEnabled(true)
end

function BattleBookUpView:onExit( )
	self.touchLayer:setTouchEnabled(false)
	BattleBookCtl:getEvent('msg_BattleBook_refresh'):remove(self.refreshUI,self)
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
   
	self:onCResponseFunction("onExit")
	
end

function BattleBookUpView:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end 
function BattleBookUpView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()

	if  self.ui.m_btn:isEnabled() and  isTouchInside(self.ui.m_btn, x, y) then 
		self:onCResponseFunction("openCResponseHandler")
	elseif isTouchInside(self.ui.m_listNode, x, y) then
		self.touchType = 1
	end
	return true
end

function BattleBookUpView:onTouchEnded( x, y )




	if self.touchType == 1 then 
		if isTouchInside(self.ui.m_listNode, x, y) == false then
			return 
		end
		local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
		if angle > -150 and angle < -30 then
			return
		end
		if angle > 30 and angle < 150 then
			return
		end
		if os.time() - self.startTime > 1 then
			return
		end
		local winsize = getWinSize()
		if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
			return
		end
		if x - self.startTouchPt.x > 0 then
			self:changePage(false)
		else
			self:changePage(true)
		end
	end 

	self:onCResponseFunction("closeCResponseHandler")
 
	
end


function BattleBookUpView:initSpine(jsonName,atlasName,action,pNode)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
     
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0,action , true)--初始状态都是待机
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 

function BattleBookUpView:addPowerAni(powerNum)
    self.ui.m_lbAddPower:setString("+"..CC_CMDITOA(powerNum))
    self.ui.m_powerAniNode:setVisible(true)

    self:addAni(self.ui.m_powerAni,"king_biography_powerup",false,true,function()
        self.ui.m_powerAniNode:setVisible(false)
    end)
    if self.mCResponse and self.mCResponse:getLongPressState() then
        return
    end
    self:createParticle()
end

function BattleBookUpView:addAni(node,name,loop,isRemove,cbfun)
    if isRemove then
        node:removeAllChildren()
    end
    local aniObj = AvatarController:getInstance():createNodeByAvatarConfig(name, 0, 0, loop)
    if aniObj and aniObj.animationObj then
        node:addChild(aniObj)
        local function CallBack(event)
            node:removeChild(aniObj)
            if cbfun then cbfun() end
        end
        aniObj.animationObj:registerSpineEventHandler(CallBack,spEventType.SP_ANIMATION_COMPLETE)
    end
end
function BattleBookUpView:createParticle()
    self.addPowerNum = 0
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."king_zhandoulitisheng_lizi.plist")
	 particle:setScale(1)
    if not particle then
        return
    end

	
    particle:setPosition(self.points[1])
    self.ui.m_pLayerMain:addChild(particle)
    
   

    local forward = cc.BezierTo:create(0.8, self.beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    particle:runAction(cc.Sequence:create(forward, cc.CallFunc:create(function ()
       self.ui.m_pLayerMain:removeChild(particle)
       self:addAni(self.ui.m_pNodePEnd,"king_biography_powerup_baodian",false,false)
    end), cc.RemoveSelf:create()))
end
-- 翻页
function BattleBookUpView:changePage( be_plus )
	local state = self:getUIState()
	if state == UI_STATE.NOT_CREATE or self.maxGeneration == 1 then 
		return
	end

	if be_plus == true then
		if self.curPageIdx >= self.maxGeneration then 
			return
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx + 1
	else
		if self.curPageIdx <= 1 then
		 	return 
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx - 1
	end
	self:refreshView()
end
function BattleBookUpView:refreshView()
	self:refreshPageView()
	self:updateArrow()
	self:refreshOneKeyLevelUpNode()

end
function BattleBookUpView:refreshPageView(  )
	if self.prePageIdx ~= self.curPageIdx then
		local dis = -640
		if self.curPageIdx < self.prePageIdx then
			dis = 640
		end
		if self.curPageIdx == self.maxGeneration and self.prePageIdx == 1 then
			dis = 640
		elseif self.curPageIdx == 1 and self.prePageIdx == self.maxGeneration then
			dis = -640
		end
		local posy = self.ui.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.ui.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)
		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.ui.m_listNode:setPositionX(0)
			self.prePageIdx = self.curPageIdx
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
end

function BattleBookUpView:refreshScrollView(  )
	self:refreshPage(self.curPageIdx)
end

function BattleBookUpView:onLeftBtnClick()
	self.prePageIdx = self.curPageIdx
    if self.curPageIdx > 1 then
        self.curPageIdx = self.curPageIdx - 1
	else
		self.curPageIdx = self.maxGeneration
    end
	self:refreshView()
end

function BattleBookUpView:onRightBtnClick()
	self.prePageIdx = self.curPageIdx
	if self.curPageIdx < self.maxGeneration then 
        self.curPageIdx = self.curPageIdx + 1
	else
		self.curPageIdx = 1
    end
	self:refreshView()
end

function BattleBookUpView:updateArrow()
    self.ui.m_leftArrow:setVisible(true)
    -- 战技页未激活显示spine
	local arrowSpShow = false
	local uiState = self:getUIState()
	if self.curPageIdx < self.maxGeneration then
		local allActived = true
		for index = self.curPageIdx, self.maxGeneration-1 do
			local nextPageIdx = index + 1
			local nextActiveState = BattleBookCtl:getActivateState(self.bookInfo, nextPageIdx)
			if not nextActiveState then
				allActived = false
			end
		end
		if uiState == UI_STATE.NOT_CREATE or (not allActived) then
			arrowSpShow = true
		end
	end
	self.ui.m_rightArrowSp:setVisible(arrowSpShow)
	self.ui.m_rightArrow:setVisible(not arrowSpShow)
end
function BattleBookUpView:updateDianSpine(refreshLiuguang)
    local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
	local baseConfig = baseConfigs[6]
	-- 已激活显示闪电
	local effectIndex = self.bookInfo and self.bookInfo.effectIndex or "6"
	local showState = effectIndex == baseConfig.index
	self.ui.m_nodeDianSpine:setVisible(showState)

	if refreshLiuguang and self.liuguangSpine then 
		self.liuguangSpine:setVisible(showState)
	end
	return showState
end

function BattleBookUpView:showItemBuy(id)
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(id)
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--9461440=今日礼包已购买完
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461440"))
	end
end

function BattleBookUpView:onClickLevelupAllBtn()
	if not self.onKeyLevelUpItemEnough then
		if self.m_bookItemId then
			self:showItemBuy(self.m_bookItemId)
		else
			LuaController:flyHint("", "", getLang("683373")) 
		end
		return
	end
	local function callfunc()
		BattleBookCtl:reqOneKeyLevelUpData(self.bookUuid, self.curPageIdx)
	end  
	local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
	local view = YesNoDialog3.create("", getLang("360141"), callfunc, {oneBtnOK = false})  	
	PopupViewController:addPopupView(view)
end


--BattleBookSkillBall-------------
function BattleBookSkillBall:create(baseConfig,callBack)
	local view = BattleBookSkillBall.new()
	utils.getExtendClass( "Template_ui" ):create(view,"BattleBookSkillBall.ccbi",0,nil,true,{"onClickBall"})
	if view:initNode(baseConfig,callBack) then return view end
end

function BattleBookSkillBall:initNode(baseConfig,callBack)
	
	self.callBack = callBack
	local progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite("zhanjishu13.png"))
	progressBar:setType(kCCProgressTimerTypeRadial)
	progressBar:setPercentage(0)
	progressBar:setRotation(-90)
	self.ui.m_nodePro:addChild(progressBar)
	self.progressBar = progressBar
	self.curPro = 0
	return true
end
function BattleBookSkillBall:refreshBall(baseConfig,level)
	self.ui.m_nodePro:setVisible( baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE)
	self.ui.m_proLiang:setVisible( baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE)
	local index = tonumber(baseConfig.index)
	if tonumber(baseConfig.generation) > 1 then
		index = (index - (tonumber(baseConfig.generation) - 1) * 6) 
	end
	self.ballIdx = index
    self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", baseConfig.icon..".png"))
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon,level == 0)
	self.ui.m_lbName:setString(getLang(baseConfig.name))

	if baseConfig.skillType == BattleBookConst.SKILLTYPE.BASE then
		local pro =string.format("%.2f", BattleBookCtl:getBallPro(level,baseConfig) *100)
        pro = math.min(100,pro)
        --local pro = 20
        self.progressBar:setPercentage(pro)
		-- if self.curPro ~= pro then
		--    self:playAction(self.curPro,pro)
		--    self.curPro = pro
		-- end
	end
end
function BattleBookSkillBall:playAction(startPro,endPro)
	local time = math.abs( endPro - startPro ) * 0.05
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
		  self.progressBar:setPercentage(pro)
	end)
	self.progressBar:stopAllActions()
	self.progressBar:runAction(action)
end
function BattleBookSkillBall:onClickBall()
	if self.callBack then
		self.callBack(self.ballIdx)
	end
end
function BattleBookSkillBall:setBallEnabled(is)
	self.ui.m_btnBall:setEnabled(is)
end
return BattleBookUpView
