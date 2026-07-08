--2023春节主题页
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DIRECT = {
    UP = 1,
    DOWN = 2,
    LEFT = 3,
    RIGHT = 4
}
local PALYER_STATE ={
	IDLE = 1,
	WALK = 2
}

--格子路径节点
local GRID_NODE_INDEX = {1,3,5,6,7,9,11,15,18,20,22,24,26,27,28,30,32,36,39,41,45,46,47,48,49,51,52}
local MAX_POS = 52
local PLAYER_MOVE_TIME = 0.4
local specialGridArr = {}
local checkBldNodePos = {{3, 50},{-4,-15},{18,-16}}
local Utils = Drequire('game.formationTrain.utils.Utils')
local  SpringFestival2023Ctl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()
local  SpringFestival2023BPCtl = require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance()
local SpringFestival2023View = class("SpringFestival2023View", function( )
	  return PopupBaseView:create()
end)
function SpringFestival2023View:create(actCCBName)
	local view = SpringFestival2023View.new()
    CCLoadSprite:call("loadDynamicResourceByName", "SpringFestival2023_face")
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeSky_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Sky2024BP_face")
	CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
	local ret = SpringFestival2023Ctl:getConfig():checkUseNewActCfg()
	if ret and tonumber(ret) == 1 and actCCBName and actCCBName ~= "" then
		Drequire("game.SpringFestival2023.".. actCCBName .."_ui"):create(view, 1)
	else
		Drequire("game.SpringFestival2023.SpringFestival2023View_ui"):create(view, 1)
	end
	if view:initNode() then return view end
end
function  SpringFestival2023View:ctor()
   self.isEnter = false
   self.curPosIndex = 1
   self.config = SpringFestival2023Ctl:getConfig()
   self.time = 0
   self.iconAni = {}--子活动特效，子活动开启显示
   self.checkUseNewActCfg = false
   self.lock = false
   self.check = false
   self.data = nil
   self.bldSpineTab = {}
   self:freshActCfg()
end

function SpringFestival2023View:freshActCfg()
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self.checkUseNewActCfg = true
		MAX_POS = 33
		for i = 1, MAX_POS, 1 do
			GRID_NODE_INDEX[i] = i
		end
	end
end

function SpringFestival2023View:afterUseSpecItemRet()
	if self.refreshPlayerTip then
		self:refreshPlayerTip()
	end
end

function SpringFestival2023View:initNode( ) 
	registerTouchHandler(self)
	gNotifierCenter:listen("MSG_COMMON_TASK_CHANGE", self.changeTask, self)
	gNotifierCenter:listen("msg_SpringFestival2023_Dice", self.playDiceAni, self)
	gNotifierCenter:listen("msg_SpringFestival2023_refresh", self.refreshUI, self)
	gNotifierCenter:listen("msg_SpringFestival2023_play_get_score", self.playerFlyScore, self)
	gNotifierCenter:listen("msg_ThemeSky_AftherUseSpecItem", self.afterUseSpecItemRet, self)
	gNotifierCenter:listen("msg_ThemeSky_checkGodGuide", self.showGodGuideStep3View, self)
	gNotifierCenter:listen("msg_SpringFestival2023_dataRefresh", self.reRequestData, self)
	
	self.isDayFirstEnter = SpringFestival2023Ctl:isDayFirstEnter()
	self:initDiceTableview()
	
	self:generateGridPos()
	self:initScrollView()
    self:initSpine()
	self:setActUI()
	self:setActUIEx()
    self:setGridIcon()
	--活动倒计时
	local et = ActivityController.getInstance():getActRangeTime( self.config:getActId())
	if et then
		et = et - GlobalDataCtr.timeZone*60*60
	    utils.attachCDForLabel( self.ui.m_lblTime, et)
	end
	local name = SpringFestival2023BPCtl:getActName()
	self.ui.m_lbBP:setString(name)
	self:checkGodSeat()
	return true
end
-- 领取每日奖励 刷新主界面
function SpringFestival2023View:reRequestData()
	SpringFestival2023Ctl:reqUIData()
end

function SpringFestival2023View:showGodGuideStep3View()
	local NewYearGiftbagThree = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagThree")
    local view = NewYearGiftbagThree:create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function SpringFestival2023View:setGridIcon()
	--地格格子
	local ret = self.config:checkUseNewActCfg()
	for i=1,MAX_POS do
		local config =  self.config:getGridConfig(i)
		if config and not string.isNilOrEmpty(config.icon) then
			local iconPic = string.split(config.icon,"|")
			for j,v in ipairs(iconPic) do
				local tileName = v..".png"
				local icon = CCLoadSprite:createSprite(tileName)
				if ret and tonumber(ret) == 1 then
					self.ui["m_node"..i]:addChild(icon)
				else
					self.ui.m_nodeTileIcon:addChild(icon)
					local posX,posY = self:getPosByIdx(i)
					icon:setPosition(ccp(posX+3,posY-4))		
					if j > 1 then
						icon:setPosition(ccp(posX,posY +20))
					end
				end
				specialGridArr[i] = icon
			end
		end
	end
end

function SpringFestival2023View:setActUIEx()
	local ret  = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self.ui.m_BgSkyNode:stopAllActions()
		for i = 1, 3 do
			self.ui["m_bldAniNode"..i]:removeAllChildren()
			local bldSpine = utils.createSpine("sk_SpringFestivalThemeSky_bld"..i,"animation","sk_SpringFestivalThemeSky_bld"..i)
			self.ui["m_bldAniNode"..i]:addChild(bldSpine)
		end

		local bgSize = self.ui.m_bgPic:getContentSize()
		local winSize = getWinSize()
		bgSize = self.ui.m_bgPic:getContentSize()

		local moveBy = cc.MoveBy:create(28, ccp(-bgSize.width, 0))
		local func = function()
			self.ui.m_BgSkyNode:setPosition(cc.p(0, 0)) 
		end
		local repeatForever = cc.RepeatForever:create(cc.Sequence:create(moveBy, cc.CallFunc:create(func)))
		self.ui.m_BgSkyNode:runAction(repeatForever)

		local x, y = self.ui.m_nodeAct3:getPosition()
		self.ui.m_nodeAct3:setPosition(cc.p(x, y + 20))
	else
		for i = 1, 3 do
			self.ui["m_bldAniNode"..i]:removeAllChildren()
			local bldSpine = utils.createSpine("SpringFestival2023_bld"..i,"animation","sk_SpringFestival2023_bld"..i)
			self.ui["m_bldAniNode"..i]:addChild(bldSpine)
			if bldSpine then
				self.ui["m_bldAniNode"..i]:addChild(bldSpine)
				self.bldSpineTab[i] = bldSpine
				local pos = checkBldNodePos[i]
				local curBldPosX, curBldPosY = self.ui["m_bldAniNode"..i]:getPosition()
				self.ui["m_bldAniNode"..i]:setPosition(cc.p(curBldPosX + pos[1], curBldPosY + pos[2]))
				--local state,time = SpringFestival2023Ctl:getConfigState(self.subConfigs[i])
				-- if state == 1 then
				-- 	if i == 2 then
				-- 		self.bldSpineTab[i]:setAnimation(0,"tiaoyue", true)
				-- 	elseif i == 3 then
				-- 		self.bldSpineTab[i]:setAnimation(0,"anim", true)
				-- 	end
				-- 	--self:playOpenSubActSpine(i)
				-- else
				-- 	if i == 2 then
				-- 		self.bldSpineTab[i]:setAnimation(0,"dj", true)
				-- 	elseif i == 3 then
				-- 		self.bldSpineTab[i]:setAnimation(0,"idle", true)
				-- 	end
				-- end
			end
		end
	end
end

function SpringFestival2023View:setActUI()
	self.subConfigs = self.config:getActConfigs()
	local ret = self.config:checkUseNewActCfg()
	local timeDialog = "105801"
	local mapStatus = ret and tonumber(ret) == 1 -- 是否隐藏普通地格 解决地格遮挡问题
	self.ui.m_nodeTile:setVisible(mapStatus)
	--子活动已开启显示特效
	for i,v in ipairs( self.subConfigs) do
		self.ui["m_lbActName"..i]:setString(getLang(v.activity_name))
		local state,time = SpringFestival2023Ctl:getConfigState(v)
	    if self.iconAni[i] then
			self.iconAni[i]:setVisible(state == 1)
		elseif state == 1 then
			if ret and tonumber(ret) == 1 then
				if self.ui["m_bCloud"..i] then
					self.ui["m_bCloud"..i]:setVisible(false)
					local animaObj = utils.createSpine( "sk_OpenCloud","", "sk_OpenCloud" )
					if animaObj then
						self.ui["m_bldCloudNode"..i]:addChild(animaObj)
						animaObj:registerSpineEventHandler(function(event) 
							animaObj:setVisible(false)
						end, spEventType.SP_ANIMATION_COMPLETE)
						--self.diceAni = animaObj
					end
				end
			else
				-- local params = {}
				-- params.tblParticles = {"newyear_rukou_diandian.plist"}
				-- params.tblPositions = {cc.p(0,0)}
				-- params.isCreateNewParNode = true
				-- local par = createParticlesNode(params)
				-- self.ui["m_nodeAct"..i]:addChild(par)
			end
		end
		self:checksubActRedTip(v)
		local lbTime = self.ui["m_lbTime"..i]
		if state == 0 then
			--没开始
			timeDialog = "561005"
		elseif state == 1 then
			--进行中
			timeDialog = "561006"
		end
		if time ~= nil  and getTimeStamp() < time then
			utils.attachCDForLabel( lbTime, tonumber(time),{{func = function ()
				  self:refreshIcon(v)
			end}},nil,nil,timeDialog)
		end
    end
end
-- 设置每日奖励状态
function SpringFestival2023View:setDailyRewardState()
    local data = SpringFestival2023Ctl:getData()
    local score = math.min(tonumber(data.dailyScore), tonumber(data.dailyTargetScore))
    self.ui.m_lbTodayPoints1:setString(score)
    self.ui.m_lbTodayPoints2:setString("/" .. data.dailyTargetScore)
    local width = self.ui.m_lbTodayPoints1:getContentSize().width + self.ui.m_lbTodayPoints2:getContentSize().width
    self.ui.m_lbTodayPoints1:setPositionX(-width/2)
    self.ui.m_lbTodayPoints2:setPositionX(self.ui.m_lbTodayPoints1:getPositionX() + self.ui.m_lbTodayPoints1:getContentSize().width)
    if score < tonumber(data.dailyTargetScore) then
        self.ui.m_lbTodayPoints1:setColor(cc.c3b(255, 0, 0))
    else
        self.ui.m_lbTodayPoints1:setColor(cc.c3b(207, 174, 114))
    end

    local status = data.dailyRewardState == "1" and true or false
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spTodyBtn, status)
    self.ui.m_dailyScoreNode:setVisible(not status)
    self.ui.m_lbDailyRewardTime:setVisible(status)
	self.ui.m_dayTipBG:setVisible(not status and score == data.dailyTargetScore)
	if not self.m_entryId and status then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onTimer(dt) end, 1, false)
		self:onTimer()
	end
end

function SpringFestival2023View:onTimer()
    local curTime = GlobalData:call("getTimeStamp")
	local tomorrowTime = GlobalDataCtr.getTomorrowTime() + 3
	if not self.tomorrowTime then
		self.tomorrowTime = tomorrowTime
	else
		if self.tomorrowTime < tomorrowTime then
			-- 隔天，重新整理数据
			self.tomorrowTime = tomorrowTime
			self:getScheduler():unscheduleScriptEntry(self.m_entryId)
			ToolController:resetSellTimesByDayChange()
			SpringFestival2023Ctl:reqUIData()
			return
		end
	end
	local time = format_time(tomorrowTime - curTime)
	self.ui.m_lbDailyRewardTime:setString(time)
end

function SpringFestival2023View:initDiceTableview()
	TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.SpringFestival2023.SpringFestival2023DiceCell", 0, 5,"SpringFestival2023DiceCell")
	self.ui.m_nodeTableView:registerScriptHandler(function(tab, cell) 
		self:tableCellDiceTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_nodeTableView:setDelegate()
	self.ui.m_nodeItems:setVisible(false)
	self.ui.m_nodeTableView:registerScriptHandler(function(table, idx) return self:cellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
end
function SpringFestival2023View:refreshDiceTB()
	local itemData,allNum = SpringFestival2023Ctl:getDiceItems()
	TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", itemData)
	
	self.ui.m_lbItemsNum:setString("x"..allNum)
	self.ui.m_sprRed:setVisible(allNum > 0)
end

function SpringFestival2023View:cellSizeForTable(table, idx)
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		return 50, 50
	end
	return 55, 55
end

function SpringFestival2023View:tableCellDiceTouched(tab, cell)
	if not cell then
        return
    end
	if self.lock then
		return
	end
	local idx = cell:getIdx() + 1
	local itemDatas = SpringFestival2023Ctl:getDiceItems()
	local itemData = itemDatas[idx]
	if not itemData then
		return
	end
	local cnt = getToolCount(itemData.itemId)
	if cnt <= 0 then
		return
	end
	local data = SpringFestival2023Ctl:getData()
	if data.eventId ~= "0" then
		local isFinish = tonumber(data.taskObj.state or 0) > 0
	    local dialog = isFinish and "52665623" or "52665631"
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(dialog))
	    return
	end
	self.ui.m_nodeItems:setVisible(false)
	self.ui.m_btnPlay:setEnabled(false)
	self.ui.m_btnReward:setEnabled(false)
	SpringFestival2023Ctl:reqDice(itemData.itemId)
	self.isEnter = true
end
function SpringFestival2023View:initSpine()
	local ret = self.config:checkUseNewActCfg()
	self.playerAni = {}
	local function createPlayerSpine(state,spineName, aniScaleNum)
		  local ani = utils.createSpine( spineName,"")

		  if ani then
			--阴影
			ani:setScale(aniScaleNum)
			if aniScaleNum then
			 	self.ui.m_nodePlayerAni:setScale(aniScaleNum)
			end
			 self.ui.m_nodePlayerAni:addChild(ani)
			 ani:setVisible(false)
			 self.playerAni[state]= ani

		  end
	end
	local shadowSpr = CCLoadSprite:createSprite("yz_0_.png")
	self.ui.m_nodePlayerAni:addChild(shadowSpr)
	--人物待机动作spine
	if self.checkUseNewActCfg then
		createPlayerSpine(PALYER_STATE.IDLE,"ThemeSky_walk", 0.6)
		createPlayerSpine(PALYER_STATE.WALK,"ThemeSky_walk", 0.6)
		self.ui.m_btnPlayerTip:setPositionY(self.ui.m_btnPlayerTip:getPositionY() + 130)
	else
		createPlayerSpine(PALYER_STATE.IDLE,"SpringFestival2023_lion",0.9)
		--人物走动作spine
		createPlayerSpine(PALYER_STATE.WALK,"SpringFestival2023_lion_walk",0.9)
	end
	self.playerAni[PALYER_STATE.WALK]:setScale(0.9)
	self.ui.m_btnPlayerTip:setZOrder(1)

	--logo
	local aniLogo = nil
	if self.checkUseNewActCfg then
		aniLogo = utils.createSpine("sk_SpringFestivalThemeSky_logo","animation","sk_SpringFestivalThemeSky_logo")
	end
	if aniLogo then
		self.ui.m_nodeLogoAni:addChild(aniLogo)
		if self.checkUseNewActCfg then
			local x, y = aniLogo:getPosition()
			aniLogo:setPosition(cc.p(x + 42, y + 6))
		end
	end

	-- --4个灯
	-- if not ret or tonumber(ret) ~= 1 then
	-- 	for i=1,4 do
	-- 		local ani = utils.createSpine( "SpringFestival2023_deng","animation")
	-- 		if ani then
	-- 			self.ui["m_nodeDeng"..i]:addChild(ani)
	-- 		end
	-- 	end
	-- end
	--每日首次进入主题页界面播放光标
	if self.isDayFirstEnter then
		local aniGuangbiao = utils.createSpine( "SpringFestival2023_guangbiao","2_loop")
		local ret = self.config:checkUseNewActCfg()
		if ret and tonumber(ret) == 1 then
			aniGuangbiao = utils.createSpine( "sk_ThemeSky_playTip","","sk_ThemeSky_playTip")
		end
		if aniGuangbiao then
			self.ui.m_nodeGo:addChild(aniGuangbiao)
			aniGuangbiao:setPositionY(50)
			local function playResult ()
				aniGuangbiao:setVisible(false)
			end
			runTimeDelayFunc(self, playResult, 5)
		end
	end

	if not self.checkUseNewActCfg then
		--骰子
		self.btnAni = utils.createSpine("SpringFestival2023_btn","ani_1","sk_SpringFestival2023_btn")
		self.ui.m_goAniNode:addChild(self.btnAni)
		self.btnAni:registerSpineEventHandler(function(event) 
			self.btnAni:setAnimation(0, "ani_1", true)
		end, spEventType.SP_ANIMATION_COMPLETE)
		self.ui.m_btnPlaySpr:setVisible(false)
		-- self.btnAni:setPosition(ccp(0,5))
	end
end

function SpringFestival2023View:checkGodSeat()
	local config = self.subConfigs[3]
	if not config then return end
	local state,time = SpringFestival2023Ctl:getConfigState(config)
	local ccud = cc.UserDefault:getInstance()
	local key = "GodSeatStep_"..PlayerInfoController:getUid()
	local stepIndex = ccud:getIntegerForKey(key)
	if stepIndex == 2 then
		self:checkGuide()
	else
		if state == 1 then
			self:jumpAct(config)
		end
	end
end

--检测是否播放引导对话
function SpringFestival2023View:checkGuide()
	--主题页开始引导播放
	if not self.config then
		self.config = SpringFestival2023Ctl:getConfig()
	end
	local actID = self.config:getActId()
	local et = ActivityController.getInstance():getActRangeTime(actID)
	local now = getWorldTime()
	local guideIdArr = self.config:getActGuideId() -- 引导para4空值兼容
	if guideIdArr and guideIdArr[1] and guideIdArr[2] then
		local guideId = guideIdArr[1]
		--最后一天播放结束引导，否则播开启引导
		if now >= et-24*3600 and now <  et then
			guideId = guideIdArr[2]
		end
		if not SpringFestival2023Ctl:getLocalisPlayGuide(guideId) then
			SpringFestival2023Ctl:setLocalisPlayGuide(guideId,true)
			return
		end
	end
		
	
	--子活动引导检测
	if not self.subConfigs then
		self.subConfigs = self.config:getActConfigs()
	end
	for i,config in ipairs( self.subConfigs) do
		local now = getTimeStamp()
	    local startTime = SpringFestival2023Ctl:getTime(config.start)
	    local endTime = config["guide_end"] and SpringFestival2023Ctl:getTime(config["guide_end"])
		 or  SpringFestival2023Ctl:getTime(config["end"])
		if startTime <= now and now < endTime then
			--活动中，没播放过子活动的引导
			if not SpringFestival2023Ctl:getLocalisPlayGuide(config.id) then
				SpringFestival2023Ctl:setLocalisPlayGuide(config.id,true)
				break
            end
        end
	end

end
--子活动入口图标，当子活动处于开启状态，每日首次进入主题页界面入口上方有红点提示（当日点击一次后不再展示）
function SpringFestival2023View:checksubActRedTip(config)
	-- 后期优化，策划要求屏蔽子活动入口气泡 2025.1.2
	-- local pos = config.position
	-- local state = SpringFestival2023Ctl:getConfigState(config)
	-- local is = SpringFestival2023Ctl:getLocalIsDayEnterSubAct(config.activity_id)
	-- local ret = self.config:checkUseNewActCfg()
	-- if ret and tonumber(ret) == 1 then
	-- 	self.ui["m_sprTipRed"..pos]:setVisible(false)
	-- else
	-- 	self.ui["m_sprTipRed"..pos]:setVisible(state == 1 and is == true)
	-- end
end
function SpringFestival2023View:initScrollView()
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_BOTH)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(scrollView)
	self.ui.m_nodeUI:removeFromParent()
    scrollView:addChild(self.ui.m_nodeUI)
	self.ui.m_nodeUI:setAnchorPoint(0,0)
	local contentSize = self.ui.m_nodeUI:getContentSize()
    scrollView:setContentSize(contentSize)
	local y =  viewSize.height - contentSize.height + 200
	y = math.min(y,0)
	if y < 0 then
		y = y - 100
	end
	scrollView:setContentOffset(cc.p(0, y))
	self.scrollView = scrollView
end
function SpringFestival2023View:generateGridPos()
	if not self.gridPos then
		self.gridPos = {}
	end
	if not self.direct then
		self.direct = {}
	end
	for i=1,#GRID_NODE_INDEX-1 do
		--生成位置，这里主要是想少拼点格子,在每个格子的方向
		local first = i
		local endIdx = i+1
		local firstPosIdx = GRID_NODE_INDEX[first]
		local endPosIdx = GRID_NODE_INDEX[endIdx]
		local firstPosX,firstPosY =  self.ui["m_node"..firstPosIdx]:getPosition()
		local endPosX,endPosY = self.ui["m_node"..endPosIdx]:getPosition()
		local direct = self:getDirect(ccp(firstPosX,firstPosY),ccp(endPosX,endPosY))
        if  firstPosIdx < endPosIdx then
			for j=firstPosIdx,endPosIdx do
				local t = (j - firstPosIdx)/(endPosIdx-firstPosIdx)
				local x = firstPosX + (endPosX - firstPosX)*t
				local y = firstPosY + (endPosY - firstPosY)*t
				if not self.gridPos[j] then
					self.gridPos[j] = ccp(x,y)
				end
				if not self.direct[j] then
					self.direct[j] = direct
				end
			end
		end
    end
end
--方向4个
function SpringFestival2023View:getDirect(firstPos,endPos)
	local dx = endPos.x - firstPos.x
    local dy = endPos.y - firstPos.y
	local PI = math.pi
	local value = (math.atan2(dy, dx) *180/PI + 360) % 360
	local direct 
   
    if (value >= 0 and value < 90) then
        --向右
        direct = DIRECT.UP
    elseif value >= 90 and value < 180 then
        --向上
        direct = DIRECT.LEFT
    elseif value >= 180 and value < 270 then
        --向左
        direct = DIRECT.DOWN
    else
        --向下
        direct = DIRECT.RIGHT
    end
    return direct
end
function SpringFestival2023View:getPosByIdx(posIdx)
	return self.gridPos[posIdx].x, self.gridPos[posIdx].y or 0,0
end
function SpringFestival2023View:setPlayerDirectAndPos(direct,state,pos)
	
	local directTemp={"5","3","5","3"}
	local directTempFlipx={"1","-1","-1","1"}
	local stateName = {"dj_","walk_"}
	local ani = self.playerAni[state]
	--上dj_5,下dj_3x轴翻转,左dj_5x轴翻转，右dj_3
	--上walk_5,下walk_3x轴翻转,左walk_5x轴翻转，右walk_3
	local aniName = stateName[state]..directTemp[direct]
	
	local isFlipX = directTempFlipx[direct]
	for k,v in pairs(PALYER_STATE) do
		if self.playerAni[v] then
			self.playerAni[v]:setVisible(v == state)
		end
	end
	
	if ani then
		if not self.curDirect then
			self.curDirect = {}
		end
		if self.curDirect[state] ~= direct then
			self.curDirect[state] = direct
			ani:setAnimation(0, aniName,true)
		    ani:setScaleX(isFlipX * math.abs(ani:getScale()))
		end
	end
	self.ui.m_nodePlayerAni:setPosition(pos)
end
function SpringFestival2023View:getDirectByPosIdx(posIdx)
	return self.direct[posIdx] or DIRECT.UP
end
function SpringFestival2023View:playDiceAni()
	if not self.diceAni then
		local animaObj = utils.createSpine( 'SpringFestival2023_dice' )
		if self.checkUseNewActCfg then
			animaObj = utils.createSpine( "sk_Throll" ,"","sk_Throll")
		end
		if animaObj then
			self.ui.m_nodeDiceAni:addChild(animaObj)
            animaObj:registerSpineEventHandler(function(event) 
				animaObj:setVisible(false)
			end, spEventType.SP_ANIMATION_COMPLETE)
			self.diceAni = animaObj
		end
	end
   if self.diceAni then
		self.lock = true
		local function playResult ()
			  if self.checkUseNewActCfg then
				  self:startJumpMove()
			  else
				  self:startMove()
			  end
		end
	    runTimeDelayFunc(self, playResult, 1)
		self.diceAni:setVisible(true)
        local showNum = SpringFestival2023Ctl:getData().rollNum
        self.diceAni:setAnimation(0, "animation_" .. showNum, false)
	end
end

function SpringFestival2023View:startJumpMove()
	if self.curTileGuang then
		self.curTileGuang:setVisible(false)
		self.curTileGuang:removeFromParent()
	end
	local stepNum = SpringFestival2023Ctl:getData().rollNum
	local directTemp={"5","3","5","3"}
	local directTempFlipx={"1","-1","-1","1"}
	local stateName = {"walk_","walk_"}
	local startPos = self.curPosIndex
	local nextPosIndex = self.curPosIndex
	local shakeFloorIndex = nextPosIndex + 1
	for i= 1, stepNum, 1 do
		local curPos = self.gridPos[nextPosIndex]
		nextPosIndex = nextPosIndex + 1
		if nextPosIndex > MAX_POS then
			nextPosIndex = 1
		end
		local nextPos = self.gridPos[nextPosIndex]
		local jumpFunc = function()
			local bezierconfig = {}
			bezierconfig[1] = curPos
			bezierconfig[3] = nextPos
			local bPosX = curPos.x
			local bPosY = curPos.y
			
			if nextPos.x > curPos.x then
				bPosX = curPos.x + (nextPos.x - curPos.x)/2
			else
				bPosX = curPos.x + (curPos.x - nextPos.x)/2
			end

			if nextPos.y > curPos.y then
				bPosY = nextPos.y
			else
				bPosY = curPos.y
			end
			bezierconfig[2] = cc.p(bPosX, bPosY)
			local bezierAction = cc.BezierTo:create(0.6, bezierconfig)
			bezierAction = tolua.cast(bezierAction, "cc.ActionInterval")
			self.curPosIndex = nextPosIndex
			local checkFunc = function()
				local data = SpringFestival2023Ctl:getData()
				local endFloorIndex = startPos + stepNum + 1
				if endFloorIndex > MAX_POS then
					endFloorIndex = endFloorIndex - MAX_POS
				end
				if shakeFloorIndex > MAX_POS then
					shakeFloorIndex = shakeFloorIndex - MAX_POS
				end
				if data.eventId ~= "0" and shakeFloorIndex == endFloorIndex then
					self:refreshPlayerTip()
					SpringFestival2023Ctl:showEventView()
					self.lock = false
				elseif data.mulMark == 1 and  shakeFloorIndex == endFloorIndex then
					SpringFestival2023Ctl:showEvent2View()
					self.lock = false
				else
					if shakeFloorIndex == endFloorIndex then
					--获得积分动画
						gNotifierCenter:trigger("msg_SpringFestival2023_play_get_score")
						self.lock = false
					end
					--有弹奖励
					if data.rewardArray and next(data.rewardArray) then
						createTableFlyReward(data.rewardArray)
						data.rewardArray ={}
					end
					if data.extraReward and shakeFloorIndex == endFloorIndex then
						createTableFlyReward(data.extraReward)
						data.extraReward = {}
					end
					if data.rewardPassArray and next(data.rewardPassArray) then
						local index = 1
						for k, v in pairs(data.rewardPassArray) do
							if tonumber(k) == shakeFloorIndex - 1 then
								createTableFlyReward(v)
								table.remove(data.rewardPassArray, index)
							end
							local index = index + 1 
						end
					end
				end
				self.ui.m_btnPlay:setEnabled(true)
				self.ui.m_btnReward:setEnabled(true)
			end
			local action1 = cc.Sequence:create(bezierAction, cc.CallFunc:create(checkFunc))
			self.ui.m_nodePlayerAni:runAction(action1)
		end

		local dirTurnFunc = function()
			local direct = self:getDirect(curPos, nextPos)
			local aniName = stateName[PALYER_STATE.WALK]..directTemp[direct]
			local isFlipX = directTempFlipx[direct]
			if not self.curDirect then
				self.curDirect = {}
			end
			local state = PALYER_STATE.WALK
			
			if self.curDirect[PALYER_STATE.WALK] ~= direct then
				self.curDirect[PALYER_STATE.WALK] = direct
				local ani = self.playerAni[PALYER_STATE.IDLE]
				ani:setAnimation(0, aniName, true)
				ani:setScaleX(isFlipX * math.abs(ani:getScale()))
			end

			local data = SpringFestival2023Ctl:getData()
			if table.isNilOrEmpty(data) then
				return
			end
			if data.freeCount then
				self.ui.m_itemCount:setString(data.freeCount.."/"..self.config:getDayMaxDice())
			end
		end

		local floorShakeFunc = function()
			local index = shakeFloorIndex
			if index <= 0 then
				index = 1
			end
			if shakeFloorIndex > MAX_POS then
				shakeFloorIndex = 1
				index = 1
			end
			local node = self.ui["m_node"..index]

			local shakeAction = cc.Sequence:create(cc.DelayTime:create(0.6), cc.MoveBy:create(0.1, cc.p(0,-10)), cc.MoveBy:create(0.1, cc.p(0,10)))
			node:runAction(shakeAction)
			shakeFloorIndex = shakeFloorIndex + 1
		end

		local playCurTipFunc = function()
			if self.curTileGuang and nextPosIndex + 1 == shakeFloorIndex then
				local tileGuang = utils.createSpine( "sk_ThemeSky_playFloorTip","","sk_ThemeSky_playFloorTip")
				if tileGuang then
					self.ui["m_node"..nextPosIndex]:addChild(tileGuang)
					self.curTileGuang = tileGuang
				end
				self:refreshDiceTB()
			end
		end

		local action = cc.Sequence:create(cc.DelayTime:create(0.8*(i - 1)),cc.CallFunc:create(dirTurnFunc), cc.CallFunc:create(jumpFunc),cc.CallFunc:create(floorShakeFunc), cc.DelayTime:create(0.6),cc.CallFunc:create(playCurTipFunc))
		self.ui.m_nodePlayerAni:runAction(action)
		self.isEnter = true
	end
end

function SpringFestival2023View:startMove()
	if self.curTileGuang then
		self.curTileGuang:setVisible(false)
	end
	self.time = 0
	scheduleUpdate(self,self.updateMove)
	local showNum = SpringFestival2023Ctl:getData().rollNum
	self.endPosIndex = (showNum + self.curPosIndex - 1)% MAX_POS + 1
end
function SpringFestival2023View:endMove()
	if self.diceAni then
		self.diceAni:setVisible(false)
	end
	local posX,posY = self:getPosByIdx(self.curPosIndex)
	local direct = self:getDirectByPosIdx(self.curPosIndex)
	self:setPlayerDirectAndPos(direct,PALYER_STATE.IDLE,ccp(posX,posY))
	unscheduleUpdate(self)
	--弹出触发事件界面
	local data = SpringFestival2023Ctl:getData()
	if data.eventId ~= "0" then
		SpringFestival2023Ctl:showEventView()
	else
		if data.mulMark and data.mulMark == 1 then
			SpringFestival2023Ctl:showEvent2View()
			self.lock = false
		else
			--获得积分动画
			gNotifierCenter:trigger("msg_SpringFestival2023_play_get_score")
			--有弹奖励
			if data.rewardArray then
				createTableFlyReward(data.rewardArray)
				data.rewardArray ={}
			end
			-- 额外奖励
			if data.extraReward then
				createTableFlyReward(data.extraReward)
				data.extraReward = {}
			end
		end
			
	end
	self.ui.m_btnPlay:setEnabled(true)
	self.ui.m_btnReward:setEnabled(true)
	if self.curTileGuang then
		self.curTileGuang:setVisible(true)
		self.curTileGuang:setPosition(ccp(posX,posY))
	end
	self.data = nil
	self.check = false
	self.lock = false -- 点击状态刷新
	self:refreshUI()
end
function SpringFestival2023View:updateMove(dt)
	if self.curPosIndex == self.endPosIndex then
		--移动结束
		self:endMove()
		return
	end
	local nextPosIndex = (self.curPosIndex + 1 -1)% MAX_POS + 1
	local curX,curY = self:getPosByIdx(self.curPosIndex)
	local nextX,nextY = self:getPosByIdx(nextPosIndex) 
	self:checkPassEvent(nextPosIndex)
	
	self.time =  self.time + dt
	local t = self.time/PLAYER_MOVE_TIME
	if t > 1 then
	   --当前格子移动结束
	   self.curPosIndex = nextPosIndex
	   self.time = 0
       return
    end
    t = math.min(t, 1)
    t = math.max(t, 0)
	local xMove = (nextX - curX) * t
    local yMove = (nextY - curY) * t
    local posX = curX + xMove
    local posY = curY + yMove
	local lastPosX, lastPosY = self.ui.m_nodePlayerAni:getPosition()
	local direct = self:getDirect(ccp(lastPosX,lastPosY),ccp(posX,posY))
	self:setPlayerDirectAndPos(direct,PALYER_STATE.WALK,ccp(posX,posY))
end

function SpringFestival2023View:checkPassEvent(nextPosIndex)
	local data = self.data
	if data and data.rewardPassArray and next(data.rewardPassArray) and not self.check then
		local index = 1
		for k, v in pairs(data.rewardPassArray) do
			if tonumber(k) == nextPosIndex then
				createTableFlyReward(v)
				self.check = true
				table.remove(data.rewardPassArray, index)
			end
			local index = index + 1 
		end
	end
	if data.extraReward then
		data.extraReward = {}
	end
end

function SpringFestival2023View:jumpAct(config)
	local actId = config.activity_id
	if config.gotype then
	   CCCommonUtilsForLua.jumpToTarget(config.gotype,config.gotype_para)
	else
	   ActivityController.getInstance():openActUI(actId)
	end
    SpringFestival2023Ctl:setLocalDayEnterSubActTime(actId)
	self:checksubActRedTip(config)
	LogController:postEventLog("BI_THEMEPAGE2023_HIT_SUBACTIVITY",{actId = actId})
 end
function SpringFestival2023View:onClickBtnJump(pSender, event)
	if self.lock then
		return
	end
	local tag = pSender:getTag()
	
	if tag < 1 or tag > #self.subConfigs then
		return
	end
	local config = self.subConfigs[tag]
	local state,time = SpringFestival2023Ctl:getConfigState(config)
	--活动没开始
	local now = getWorldTime()
	if state == 0 then
		--没开始
		LuaController:flyHint("", "", getLang("52247058")) 
	elseif state == 1 then
		--活动进行中,特殊判断配置的活动开关没开的情况弹以下提示
		if not isFunOpenByKey(config["function"]) then
			--52665632=活动正在部分王国测试中，我们将尽快为您所在的王国开启此活动，敬请期待！
			LuaController:flyHint("", "", getLang("52665632")) 
			return
		end
		self:jumpAct(config)
	else
		--活动结束 `		
		LuaController:flyHint("", "", getLang("52247059")) 
	end
end

function SpringFestival2023View:onClickPlay()
	if self.lock then
		return
	end
	-- local ret = self.config:checkUseNewActCfg()
	local data = SpringFestival2023Ctl:getData()
	if data.freeCount <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711429"))
		return
	end
	if data.eventId ~= "0" then
		local isFinish = tonumber(data.taskObj.state or 0) > 0
	    local dialog = isFinish and "52665623" or "52665631"
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(dialog))
		return
	end
	--按钮
	if not self.btnAni then
		if self.checkUseNewActCfg then
			local aniBtn = utils.createSpine( "RamadanTheme2024_btn","")
			if aniBtn then
				self.ui.m_nodeGo:addChild(aniBtn)
				self.btnAni = aniBtn
				aniBtn:registerSpineEventHandler(function(event) 
					self.ui.m_btnPlaySpr:setVisible(true)
				end, spEventType.SP_ANIMATION_COMPLETE)
			end	
		end
	end
    if self.btnAni then
		if self.checkUseNewActCfg then
			self.btnAni:setAnimation(0, "animation",false)
		else
			self.btnAni:setAnimation(0, "ani_2",false)
		end
	end
	self.ui.m_btnPlaySpr:setVisible(false)
	self.ui.m_btnPlay:setEnabled(false)
	self.ui.m_btnReward:setEnabled(false)
	self.isEnter = true
	--随机步数包括（体力+随机步数的道具），优先消耗体力
	local randomItemId = self.config:getRandomItemId()
	local randomItemCnt = getToolCount(randomItemId)
	if randomItemCnt > 0 and data.freeCount - randomItemCnt <=0 then
       --只剩下随机步数的道具时
	   SpringFestival2023Ctl:reqDice(randomItemId)
	   return 
	end
	--消耗体力
	SpringFestival2023Ctl:reqDice()
end

function SpringFestival2023View:refreshSkyUI(data)
	if not self.isEnter then
		self.curPosIndex = tonumber(data.nowGrid)
		--self:refreshPlayerTip()
	end
	local posX,posY = self:getPosByIdx(self.curPosIndex)
	local direct = self:getDirectByPosIdx(self.curPosIndex)
	self:setPlayerDirectAndPos(direct,PALYER_STATE.IDLE,ccp(posX,posY))
	self:refreshPlayerTip()
	if not self.curTileGuang then
		local tileGuang = utils.createSpine( "sk_ThemeSky_playFloorTip","","sk_ThemeSky_playFloorTip")
		if tileGuang then
			self.ui["m_node"..self.curPosIndex]:addChild(tileGuang)
			self.curTileGuang = tileGuang
		end
	end
	-- if self.curTileGuang then
	-- 	--self.curTileGuang:setPosition(ccp(posX,posY))
	-- end
end

function SpringFestival2023View:refreshUI()
	local data = SpringFestival2023Ctl:getData()
	self.data = data
	if table.isNilOrEmpty(data) then
		return
	end
	self.ui.m_itemCount:setString(data.freeCount.."/"..self.config:getDayMaxDice())
	local restoreTime = SpringFestival2023Ctl:getRestoreTime()
	--utils.attachCDForLabel( self.ui.m_itemTip, restoreTime,nil,nil,nil,"52665622")
	--预防后端给的nowGrid可能会超过MAX_POS
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self:refreshSkyUI(data)
	else
		self.curPosIndex = (tonumber(data.nowGrid or 1)-1)%MAX_POS + 1
		local posX,posY = self:getPosByIdx(self.curPosIndex)
		local direct = self:getDirectByPosIdx(self.curPosIndex)
		self:setPlayerDirectAndPos(direct,PALYER_STATE.IDLE,ccp(posX,posY))
		self:refreshPlayerTip()
		if not self.curTileGuang then
			local tileGuang = utils.createSpine( "SpringFestival2023_guang","animation")
			if tileGuang then
				self.ui.m_nodeTileIcon:addChild(tileGuang)
				self.curTileGuang = tileGuang
			end
		end
		if self.curTileGuang then
			self.curTileGuang:setPosition(ccp(posX,posY))
		end
	end
	self:refreshDiceTB()
	self:setDailyRewardState()
	--bp入口红点
	local isBpRed = SpringFestival2023BPCtl:getRedVisible()
	self.ui.m_sprRedBP:setVisible(isBpRed == true)
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self:handleEvent2Data()
	end
end

function SpringFestival2023View:refreshPlayerTip()
	--进行中的事件
	self.ui.m_btnPlayerTip:setZOrder(1)
	local data = SpringFestival2023Ctl:getData()
	self.ui.m_btnPlayerTip:setVisible(data.eventId ~= "0" )
	if data.eventId ~= "0" then
		local isFinish = tonumber(data.taskObj.state or 0) > 0
	    local tipPic = isFinish and "xinniandafuweng08.png" or "xinniandafuweng07.png"
		if self.checkUseNewActCfg then
			tipPic = isFinish and "rewardTip.png" or "taskTip.png"
		end
		self.ui.m_tipSpr:setVisible(true)
	    self.ui.m_tipSpr:setSpriteFrame(CCLoadSprite:call("getSF",tipPic))
	    self.ui.m_tipSpr:stopAllActions()
		self.ui.m_tipSpr:setPosition(ccp(15,20))
		--播放摇晃动画
		local shake = CCShake:call("createWithStrength", 0.5, 5,4)
		local delay = cc.DelayTime:create(3)
		local callFunc = cc.CallFunc:create(function ()
			  self.ui.m_tipSpr:setPosition(ccp(15,20))
		end)
		local sequence = cc.Sequence:create(shake,delay,callFunc)
		local repeatA = cc.RepeatForever:create(sequence)
		self.ui.m_tipSpr:stopAllActions()
	    self.ui.m_tipSpr:runAction(repeatA)
		self.ui.m_tipSpr:setScale(0.8)
	end
end
function SpringFestival2023View:playerFlyScore(starWorldPos)
	local data = SpringFestival2023Ctl:getData()
	if not starWorldPos then
        local realSize = cc.Director:getInstance():getIFWinSize()
        starWorldPos = cc.p(realSize.width/2,realSize.height/2)
    end
   
    local node = self:getNumber(data.getScore)
	self.ui.m_nodeScore:addChild(node)
    
    local startPos = self.ui.m_nodeScore:convertToNodeSpace(starWorldPos) 
    node:setVisible(true)
    node:setPosition(startPos)
    
    local dis = cc.pGetDistance(cc.p(0, 0), startPos) 
    local time = dis/500
	local scaleTo = cc.ScaleTo:create(0.2,2)
	local delay = cc.DelayTime:create(0.1)
	local scaleTo1 = cc.ScaleTo:create(time,0.5)
    local moveto = cc.MoveTo:create(time, cc.p(0,0))
	local spwan = cc.Spawn:create(scaleTo1,moveto)
    local callFunc = cc.CallFunc:create(function ( ... )
          node:removeFromParent()
    end)
    node:stopAllActions()
    node:runAction(cc.Sequence:create(scaleTo,delay,spwan,callFunc))
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self:handleEvent2Data()
	end
end

function SpringFestival2023View:handleEvent2Data()
	local value = cc.UserDefault:getInstance():getBoolForKey("SkyEvent2_value", false)
	if value then
		cc.UserDefault:getInstance():setBoolForKey("SkyEvent2_value", false)
		cc.UserDefault:getInstance():flush()
	end	
end

function SpringFestival2023View:getNumber(num)
	local node = cc.Node:create()
    num = tonumber(num)
	if num <= 0 then
		return node
	end
    local numTbl = {}
    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    table.insert(numTbl,"add")
    for k=#numTbl, 1, -1 do
        local picName = string.format("pve_blue_yellow_%s.png", numTbl[k])
        local spr = CCLoadSprite:call("createSprite", picName) 
       -- spr:setScale(0.8)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    return node,40 * #numTbl
end
--弹出领奖界面
function SpringFestival2023View:onClickBtnReward()
	if not self.lock then
    	require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance():showPopView()
	end
end

function SpringFestival2023View:onClickPlayerTip()
	SpringFestival2023Ctl:showEventView()
	self.isEnter = true
end
function SpringFestival2023View:onClickHelp()
	local desc = self.config:getActDesc()
    local params = {}
	params.title = getLang("672870")
    params.info = desc
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)

	-- local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc)
	-- PopupViewController:addPopupView(view)
end
function SpringFestival2023View:onClickMoreItem()
	local is = self.ui.m_nodeItems:isVisible()
	self.ui.m_nodeItems:setVisible(not is)
end

function SpringFestival2023View:onBtnDailyRewardClick()
	local data = SpringFestival2023Ctl:getData()
	local status = data.dailyRewardState == "1" and true or false
	if status then
		return
	end
    local view = Drequire("game.SpringFestival2023.SpringFestivalRewardlView"):create(self)
    PopupViewController:addPopupView(view)
end

function SpringFestival2023View:onTouchBegan(x, y)	
	for i=1,3 do
		if self.subConfigs[i] then
			self.ui["m_nodeActName"..i]:setVisible(true)
			local childTab = self.ui["m_nodeActName"..i]:getChildren()
			for i = 1, #childTab do
				if childTab[i]:getOpacity() ~= 255 then
					childTab[i]:setOpacity(255)
				end
			end
		end
	end

	for k = 1, 52 do
		local config =  self.config:getGridConfig(k)
		if specialGridArr[k] and isTouchInside(specialGridArr[k], x,y) and config.gridTitle and config.gridDesc then
			if self.descNode then
				self.descNode:removeFromParent()
				self.descNode=nil 
			end
			self.descNode = CommonItemDescNode:call("create", getLang(config.gridTitle), getLang(config.gridDesc), false)
			local curView = PopupViewController:call("getCurrentPopupView")
			if curView then 
				local newPos = curView:convertToNodeSpace(cc.p(x, y))
				curView:addChild(self.descNode)
				local size = self.descNode:getContentSize()
				local winSize = curView:getContentSize()
				if newPos.x < size.width *0.5+10 then
					newPos.x = size.width *0.5+10
				elseif newPos.x > winSize.width - size.width *0.5-10 then
					newPos.x = winSize.width - size.width *0.5-10
				end
				newPos.y = newPos.y + size.height * 0.5
				if newPos.y > winSize.height - size.height *0.5-90 then
					newPos.y = winSize.height - size.height *0.5-90
				end
				self.descNode:setPosition(newPos)
			end
		end
	end
    return true
end

function SpringFestival2023View:onTouchEnded(x, y)
   for i=1,3 do
	  	self.ui["m_nodeActName"..i]:setVisible(false)
   end
   local is = self.ui.m_nodeItems:isVisible()
   if is then
	  self.ui.m_nodeItems:setVisible(false)
   end
   if self.descNode then
		self.descNode:setVisible(false)
   end
end

function SpringFestival2023View:changeTask(taskData)
	for i,v in ipairs( taskData) do
		if  not table.isNilOrEmpty(self.config:getTaskConfig(v.taskId)) then
			SpringFestival2023Ctl:reqUIData()
			break
		end
	end
end
function SpringFestival2023View:onEnter( )
	SpringFestival2023Ctl:reqUIData()
	local name = self.config:getActName()
	self.ui.m_titleTxt:setString(name)
	self:showBldTips()
end
function SpringFestival2023View:onExit( )
end
function SpringFestival2023View:onCleanup()
	gNotifierCenter:ignore("msg_SpringFestival2023_Dice", self.playDiceAni, self)
	gNotifierCenter:ignore("msg_SpringFestival2023_refresh", self.refreshUI, self)
	gNotifierCenter:ignore("msg_SpringFestival2023_play_get_score", self.playerFlyScore, self)
	gNotifierCenter:ignore("MSG_COMMON_TASK_CHANGE", self.changeTask, self)
	gNotifierCenter:ignore("msg_SpringFestival2023_useSpecItem", self.afterUseSpecItemRet, self)
	gNotifierCenter:ignore("msg_ThemeSky_checkGodGuide", self.showGodGuideStep3View, self)
	gNotifierCenter:ignore("msg_SpringFestival2023_dataRefresh", self.reRequestData, self)
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
	unscheduleUpdate(self)
end

function SpringFestival2023View:showBldTips()

	local function runAction(sp)
		sp:stopAllActions()
		sp:setVisible(true)
		local fadeIn = cc.FadeIn:create(0.5)
		local fadeOut = cc.FadeOut:create(0.5)
		local seq = cc.Sequence:create(fadeIn, fadeOut)
		local repeatAction = cc.Repeat:create(seq,3)
		local chTab = sp:getChildren()
		local cb = function()
			for i = 1, #chTab do 
				chTab[i]:setOpacity(255)
			end	
		end
		local action = cc.Sequence:create(repeatAction, cc.CallFunc:create(cb))
		for i = 1, #chTab do
			chTab[i]:runAction(action:clone())
		end
	end
	local subConfigs = self.config:getActConfigs()
	for i, v in ipairs(subConfigs) do
		local state, _ = SpringFestival2023Ctl:getConfigState(v)
		if state == 1 then
			runAction(self.ui["m_nodeActName"..i])
		end
 	end
end

return SpringFestival2023View