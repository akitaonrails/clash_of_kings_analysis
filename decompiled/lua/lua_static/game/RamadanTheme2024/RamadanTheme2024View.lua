--十周年斋月主题页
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
local Utils = Drequire('game.formationTrain.utils.Utils')
local RamadanTheme2024Ctl = require("game.RamadanTheme2024.RamadanTheme2024Ctl").getInstance()
local RamadanTheme2024BPCtl = require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance()

local checkBldNodePos = {{0, 50},{-10,0},{-70,-155},{10,10}}
--local checkBldNodePos = {{1, -20},{-10,0},{-35,-71},{17,-50}}
local specialGridArr = {}
local RamadanTheme2024View = class("RamadanTheme2024View", function( )
	  return PopupBaseView:create()
end)
function RamadanTheme2024View:create(actCCBName)
	local view = RamadanTheme2024View.new()
    -- CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Anniversary10Years_face")
	local ret = RamadanTheme2024Ctl:getConfig():checkUseNewActCfg()
	if ret and tonumber(ret) == 1 and actCCBName then
		--Drequire("game.RamadanTheme2024.Anniversary10View_ui"):create(view, 1)
		Drequire("game.RamadanTheme2024."..actCCBName .."_ui"):create(view, 1)
		--Drequire("game.RamadanTheme2024.DoubleFestival2024View_ui"):create(view, 1)
	else
		Drequire("game.RamadanTheme2024.RamadanTheme2024View_ui"):create(view, 1)
	end
	if view:initNode() then return view end
end
function  RamadanTheme2024View:ctor()
   self.curPosIndex = 1
   self.config = RamadanTheme2024Ctl:getConfig()
   self.subConfigs = self.config:getActConfigs()
   self.time = 0
   self.iconAni = {}--子活动特效，子活动开启显示
   self.checkUseNewActCfg = false
   self.lock = false
   self.bldSpineTab = {}
   self.data = nil
   self.check = false
   self.bldTopTipPosList = {}
   self.bldTopTipNamePosList = {}
   self:freshActCfg()
end

function RamadanTheme2024View:freshActCfg()
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self.checkUseNewActCfg = true
		for i = 1, MAX_POS, 1 do
			GRID_NODE_INDEX[i] = i
		end
	end
end

function RamadanTheme2024View:initNode( ) 
	registerTouchHandler(self)
	gNotifierCenter:listen("MSG_COMMON_TASK_CHANGE", self.changeTask, self)
	gNotifierCenter:listen("msg_RamadanTheme2024_Dice", self.playDiceAni, self)
	gNotifierCenter:listen("msg_RamadanTheme2024_refresh", self.refreshUI, self)
	gNotifierCenter:listen("msg_RamadanTheme2024_play_get_score", self.playerFlyScore, self)
	self.isDayFirstEnter = RamadanTheme2024Ctl:isDayFirstEnter()
	self:initDiceTableview()
	self:generateGridPos()
	self:initScrollView()
    self:initSpine()
	self:setActUI()
	self:setActUIEx()
    self:setGridIcon()
	--self:initLightSpine()
	self:initFireWorks()
	self:initAudiance()
	--活动倒计时
	local et = ActivityController.getInstance():getActRangeTime( self.config:getActId())
	if et then
		et = et - GlobalDataCtr.timeZone*60*60
	    utils.attachCDForLabel( self.ui.m_lblTime, et)
	end
	self.ui.m_nodeScore:setVisible(RamadanTheme2024BPCtl:isOpen())
	local name = RamadanTheme2024BPCtl:getActName()
	self.ui.m_lbBP:setString(name)
	
	self:checkGuide()
	self:freshSoliderAction()
	return true
end  

function RamadanTheme2024View:freshSoliderAction()
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		self.ui.SoliderPos1:stopAllActions()
		self.ui.SoliderPos2:stopAllActions()
		local starPosX, startPosY = self.ui.SoliderPos1:getPosition()
		local endPosX, endPosY = self.ui.SoliderPos2:getPosition()
		local SoliderFrontSpine = utils.createSpine( "Solider_front","animation","sk_Solider_front")
		local SoliderBackSpine = utils.createSpine( "Solider_back","animation","sk_Solider_back")
		self.ui.SoliderPos1:addChild(SoliderFrontSpine)
		self.ui.SoliderPos1:addChild(SoliderBackSpine)
		SoliderBackSpine:setVisible(false)

		local moveTo1 = cc.MoveTo:create(8, cc.p(endPosX, endPosY))
		local moveTo2 = cc.MoveTo:create(8, cc.p(starPosX, startPosY))

		local action = cc.Sequence:create(moveTo1, cc.CallFunc:create(function ()
			SoliderBackSpine:setVisible(true)
			SoliderFrontSpine:setVisible(false)
		end), moveTo2, cc.CallFunc:create(function ()
			SoliderBackSpine:setVisible(false)
			SoliderFrontSpine:setVisible(true)
		end))

		self.ui.SoliderPos1:runAction(cc.RepeatForever:create(action))
	end
end

function RamadanTheme2024View:setGridIcon()
    local ret = self.config:checkUseNewActCfg()
    --地格格子
    for i=1,MAX_POS do
        local config =  self.config:getGridConfig(i)
        if config and not string.isNilOrEmpty(config.icon) then
            local iconPic = string.split(config.icon,"|")
            for j,v in ipairs(iconPic) do
                local tileName = v..".png"
                local icon = CCLoadSprite:createSprite(tileName)
                if ret and tonumber(ret) == 1 then
                    self.ui["m_node"..i]:addChild(icon)
                    self.ui["m_node"..i]:setVisible(true)
                    specialGridArr[i] = icon
                else
                    self.ui.m_nodeTileIcon:addChild(icon)
                    local posX,posY = self:getPosByIdx(i)
                    icon:setPosition(ccp(posX,posY))
                    if j > 1 then
                        icon:setPosition(ccp(posX,posY +20))
                    end
                end
            end
        end
    end
end
function RamadanTheme2024View:setActUI()
	local timeDialog = "105801"
	--子活动已开启显示特效
	for i,v in pairs( self.subConfigs) do
		if not self.ui["m_lbActName"..i] then break end
		self.ui["m_lbActName"..i]:setString(getLang(v.activity_name))
		local state,time = RamadanTheme2024Ctl:getConfigState(v)
	    if self.iconAni[i] then
			self.iconAni[i]:setVisible(state == 1)
		elseif state == 1 then
			local params = {}
			params.tblParticles = {"newyear_rukou_diandian.plist"}
			params.tblPositions = {cc.p(0,0)}
			params.isCreateNewParNode = true
			local par = createParticlesNode(params)
			if not self.checkUseNewActCfg then
				self.ui["m_nodeAct"..i]:addChild(par)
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

function RamadanTheme2024View:initFireWorks()
	local ret  = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		local spine = utils.createSpine("sk_fireFlower","animation","sk_fireFlower")
		self.ui.fireWorksNode:addChild(spine)
	end
end

function RamadanTheme2024View:initAudiance()
	if self.checkUseNewActCfg then
		local nodeVec = self.ui.m_audianceNode:getChildren()
		for i = 1, #nodeVec do
			local index = math.random(1,3)
			local d = math.random(1,2)
			if index == 1 then d = 1 end
			local spine = utils.createSpine("Audiance","Npc0"..index.."_dj0"..d,"sk_Audiance")
			spine:setScale(0.8)
			spine:setTimeScale(1.2)
			nodeVec[i]:addChild(spine)
			if (i > 4 and i < 10) or ( i > 16 and i < 20) then
				spine:setScaleX(-1)
			end
		end
	end
end

function RamadanTheme2024View:setActUIEx()
	local ret  = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		for i = 1, 4 do
			self.ui["m_bldAniNode"..i]:removeAllChildren()
			self.ui["m_nodeActName"..i]:setVisible(false)
			local nodeActX, nodeActY = self.ui["m_nodeAct"..i]:getPosition()
			local tipX, tipY = self.ui["m_topNodeActName"..i]:getPosition()
			self.bldTopTipPosList[i] = {nodeActX, nodeActY}
			self.bldTopTipNamePosList[i] = {tipX, tipY}
			local bldSpine = utils.createSpine("sk_Anni_Theme_bld"..i,"animation","sk_Anni_Theme_bld"..i)
			if bldSpine then
				self.ui["m_bldAniNode"..i]:addChild(bldSpine)
				self.bldSpineTab[i] = bldSpine
				local pos = checkBldNodePos[i]
				local curBldPosX, curBldPosY = self.ui["m_bldAniNode"..i]:getPosition()
				self.ui["m_bldAniNode"..i]:setPosition(cc.p(curBldPosX + pos[1], curBldPosY + pos[2]))
				local state,time = RamadanTheme2024Ctl:getConfigState(self.subConfigs[i])
				if state == 1 then
					
					if i == 2 then
						self.bldSpineTab[i]:setAnimation(0,"tiaoyue", true)
					elseif i == 3 or i == 4 then
						self.bldSpineTab[i]:setAnimation(0,"anim", true)
					end
				else
					if i == 2 then
						self.bldSpineTab[i]:setAnimation(0,"dj", true)
					elseif i == 3 or i == 4 then
						self.bldSpineTab[i]:setAnimation(0,"idle", true)
					end
				end
			end
		end
		self:setTopActUIEx()
	end
end

function RamadanTheme2024View:playOpenSubActSpine(index)
	local spine = utils.createSpine("sk_OpenSubAct","animation","sk_OpenSubAct")
	spine:registerSpineEventHandler(function(event)
		self.ui["m_bldAniSubNode"..index]:removeAllChildren()
	end, spEventType.SP_ANIMATION_COMPLETE)
	self.ui["m_bldAniSubNode"..index]:addChild(spine)
end

function RamadanTheme2024View:setTopActUIEx()
	self.ui.m_bldAniNode1:setVisible(false)
	--self.ui.m_bldAniNode4:setVisible(false)
	self.ui.m_bldAniTopNode1:setVisible(true)
	local spine = utils.createSpine("sk_Anni_Theme_bld1","animation","sk_Anni_Theme_bld1")
	self.ui.m_bldAniTopNode1:addChild(spine)
	local curBldPosX, curBldPosY = self.ui.m_bldAniTopNode1:getPosition()
	self.ui.m_bldAniTopNode1:setPosition(cc.p(curBldPosX + checkBldNodePos[1][1], curBldPosY + checkBldNodePos[1][2]))
end

function RamadanTheme2024View:initDiceTableview()
	TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.RamadanTheme2024.RamadanTheme2024DiceCell", 0, 5,"RamadanTheme2024DiceCell")
	self.ui.m_nodeTableView:registerScriptHandler(function(tab, cell) 
		self:tableCellDiceTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_nodeTableView:setDelegate()
	self.ui.m_nodeItems:setVisible(false)
end
function RamadanTheme2024View:refreshDiceTB()
	local itemData,allNum = RamadanTheme2024Ctl:getDiceItems()
	TableViewSmoker:refreshTableView(self.ui, "m_nodeTableView", itemData)
	
	self.ui.m_lbItemsNum:setString("x"..allNum)
	self.ui.m_sprRed:setVisible(allNum > 0)
end
function RamadanTheme2024View:tableCellDiceTouched(tab, cell)
	if not cell then
        return
    end
	if self.lock then
		return
	end
	local idx = cell:getIdx() + 1
	local itemDatas = RamadanTheme2024Ctl:getDiceItems()
	local itemData = itemDatas[idx]
	if not itemData then
		return
	end
	local cnt = getToolCount(itemData.itemId)
	if cnt <= 0 then
		return
	end
	local data = RamadanTheme2024Ctl:getData()
	if data.eventId ~= "0" then
		local isFinish = tonumber(data.taskObj.state or 0) > 0
	    local dialog = isFinish and "52665623" or "52665631"
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(dialog))
	    return
	end
	self.ui.m_nodeItems:setVisible(false)
	self.ui.m_btnPlay:setEnabled(false)
	self.ui.m_btnReward:setEnabled(false)
	RamadanTheme2024Ctl:reqDice(itemData.itemId)
end
function RamadanTheme2024View:initSpine()
	self.playerAni = {}
	local function createPlayerSpine(state,spineName,aniScaleNum)
		  local ani = utils.createSpine( spineName,"")
		  if ani then
			--阴影
			ani:setPosition(-10,50)
			if self.checkUseNewActCfg then
				ani:setPosition(0,-20)
			end
			ani:setScale(aniScaleNum)
			self.ui.m_nodePlayerAni:addChild(ani)
			self.ui.m_nodePlayerAni:setScale(0.8)
			ani:setVisible(false)
			self.playerAni[state]= ani
		  end
	end
	local shadowSpr = CCLoadSprite:createSprite("yz_0_.png")
	self.ui.m_nodePlayerAni:addChild(shadowSpr)
	--人物待机动作spine
	if self.checkUseNewActCfg then
		createPlayerSpine(PALYER_STATE.IDLE,"Anniversary_idle", 1.0)
		createPlayerSpine(PALYER_STATE.WALK,"Anniversary_walk", 1.0)
	else
		createPlayerSpine(PALYER_STATE.IDLE,"RamadanTheme2024_ying_walk", 0.9)
		--人物走动作spine
		createPlayerSpine(PALYER_STATE.WALK,"RamadanTheme2024_ying_walk", 0.9)
	end
	self.ui.m_btnPlayerTip:setZOrder(1)

	--logo
	local aniLogo = utils.createSpine( "RamadanTheme2024_logo","animation")
	if self.checkUseNewActCfg then
		aniLogo = utils.createSpine( "sk_Anniversary_logo","animation","sk_Anniversary_logo")
	end
	if aniLogo then
		self.ui.m_nodeLogoAni:addChild(aniLogo)
		if self.checkUseNewActCfg then
			aniLogo:setPositionY(80)
			aniLogo:setVisible(false)	--双旦主题隐藏logo
		end
	end

	--灯
	local ani = utils.createSpine( "RamadanTheme2024_deng","animation")
	if ani and not self.checkUseNewActCfg then
		self.ui.m_nodeDeng1:addChild(ani)
	end

	--每日首次进入主题页界面播放光标
	if self.isDayFirstEnter then
		local aniGuangbiao = utils.createSpine( "RamadanTheme2024_guangbiao","2_loop")
		if aniGuangbiao then
			self.ui.m_nodeGo:addChild(aniGuangbiao)
			--aniGuangbiao:setPositionY(30)
			aniGuangbiao:setPosition(ccp(-10,42))
			local function playResult ()
				aniGuangbiao:setVisible(false)
			end
			runTimeDelayFunc(self, playResult, 5)
		end
	end

	if self.checkUseNewActCfg then
		--骰子
		self.btnAni = utils.createSpine("Anni10YearsTheme_btn","ani_1","sk_Anni10YearsTheme_btn")
		self.ui.m_goAniNode:addChild(self.btnAni)
		self.btnAni:registerSpineEventHandler(function(event) 
			self.btnAni:setAnimation(0, "ani_1", true)
		end, spEventType.SP_ANIMATION_COMPLETE)
		self.ui.m_btnPlaySpr:setVisible(false)
		self.btnAni:setPosition(ccp(-10,7))
		--花坛小logo
		-- for i= 1, 3 do
		-- 	local ani = utils.createSpine("sk_10logo_xiao","animation","sk_10logo_xiao")
		-- 	self.ui["m_10logoSmall"..i]:addChild(ani)
		-- end
	end
end

--检测是否播放引导对话
function RamadanTheme2024View:checkGuide()
	--主题页开始引导播放
	local actID = self.config:getActId()
	local et = ActivityController.getInstance():getActRangeTime(actID)
	local now = getWorldTime()
	local guideId = self.config:getActGuideId()[1]
	--最后一天播放结束引导，否则播开启引导
	if now >= et-24*3600 and now <  et then
	   guideId = self.config:getActGuideId()[2]
	end
    if not RamadanTheme2024Ctl:getLocalisPlayGuide(guideId) then
		RamadanTheme2024Ctl:setLocalisPlayGuide(guideId,true)
		return
	end
	--子活动引导检测
	for i,config in pairs( self.subConfigs) do
		local now = getTimeStamp()
	    local startTime = RamadanTheme2024Ctl:getTime(config.start)
	    local endTime = config["guide_end"] and RamadanTheme2024Ctl:getTime(config["guide_end"])
		 or  RamadanTheme2024Ctl:getTime(config["end"])
		if startTime <= now and now < endTime then
			--活动中，没播放过子活动的引导
			if not RamadanTheme2024Ctl:getLocalisPlayGuide(config.id) then
				RamadanTheme2024Ctl:setLocalisPlayGuide(config.id,true)
				break
            end
        end
	end

end
--子活动入口图标，当子活动处于开启状态，每日首次进入主题页界面入口上方有红点提示（当日点击一次后不再展示）
function RamadanTheme2024View:checksubActRedTip(config)
	local pos = config.position
	local state = RamadanTheme2024Ctl:getConfigState(config)
	local is = RamadanTheme2024Ctl:getLocalIsDayEnterSubAct(config.activity_id)
	local showTipRed = state == 1 and is == true
	self.ui["m_sprTipRed"..pos]:setVisible(showTipRed)
	if showTipRed then
		local moveBy1 = cc.MoveBy:create(0.8, ccp(0, -10))
		local moveBy2 = cc.MoveBy:create(0.8, ccp(0, 10))
		local seq = cc.Sequence:create(moveBy1,moveBy2)
		local action = cc.RepeatForever:create(seq)
		self.ui["m_sprTipRed"..pos]:runAction(action)
		local ret = self.config:checkUseNewActCfg()
		if ret and tonumber(ret) == 1 then
			self.ui["m_sprTipRed"..pos]:setVisible(false)
		else
			self.ui["m_sprTipRed"..pos]:setVisible(state == 1 and is == true)
		end
	end
end
function RamadanTheme2024View:initScrollView()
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
	scrollView:setContentOffset(cc.p(0, y))
	self.scrollView = scrollView
end
function RamadanTheme2024View:generateGridPos()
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
function RamadanTheme2024View:getDirect(firstPos,endPos)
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
function RamadanTheme2024View:getPosByIdx(posIdx)
	return self.gridPos[posIdx].x, self.gridPos[posIdx].y or 0,0
end
function RamadanTheme2024View:setPlayerDirectAndPos(direct,state,pos)
	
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
function RamadanTheme2024View:getDirectByPosIdx(posIdx)
	return self.direct[posIdx] or DIRECT.UP
end
function RamadanTheme2024View:playDiceAni()
	if not self.diceAni then
		local animaObj = utils.createSpine( 'RamadanTheme2024_dice' )
		if self.checkUseNewActCfg then
			animaObj = utils.createSpine("sk_Throll" ,"","sk_Throll")
		end
		if animaObj then
			self.ui.m_nodeDiceAni:addChild(animaObj)
			local function CallBack(event)
				if self.diceAni then
					self.diceAni:setVisible(false)
				end
			end
			animaObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
			self.diceAni = animaObj
		end
	end
   if self.diceAni then
		self.lock = true
		self.diceAni:setVisible(true)
		self.diceAni:stopAllActions()
        local showNum = RamadanTheme2024Ctl:getData().rollNum
        self.diceAni:setAnimation(0, "animation_" .. showNum, false)
		self.diceAni:runAction(utils.getDelayAction(1, function (  )
			self:startMove()
		end))
	end
end

function RamadanTheme2024View:startMove()
	if self.curTileGuang then
		self.curTileGuang:setVisible(false)
	end
	self.time = 0
	scheduleUpdate(self,self.updateMove)
	local showNum = self.data.rollNum
	self.endPosIndex = (showNum + self.curPosIndex - 1)% MAX_POS + 1
end
function RamadanTheme2024View:endMove()
	local posX,posY = self:getPosByIdx(self.curPosIndex)
	local direct = self:getDirectByPosIdx(self.curPosIndex)
	self:setPlayerDirectAndPos(direct,PALYER_STATE.IDLE,ccp(posX,posY))
	unscheduleUpdate(self)
	--弹出触发事件界面
	local data = RamadanTheme2024Ctl:getData()
	if data.eventId ~= "0" then
		RamadanTheme2024Ctl:showEventView()
		self.lock = false
	else
		if self.checkUseNewActCfg and data.mulMark and data.mulMark == 1 then
			RamadanTheme2024Ctl:showEvent2View({icon = "mul2Tips2.png"})
			self.lock = false
		else
			--获得积分动画
			gNotifierCenter:trigger("msg_RamadanTheme2024_play_get_score")
			--有弹奖励
			if data.rewardArray then
				createTableFlyReward(data.rewardArray)
				data.rewardArray ={}
			end
		end
	end
	self.data = nil
	self.check = false
	self.ui.m_btnPlay:setEnabled(true)
	self.ui.m_btnReward:setEnabled(true)
	self.lock = false
	if self.curTileGuang then
		self.curTileGuang:setVisible(true)
		self.curTileGuang:setPosition(ccp(posX,posY))
	end
	if self.diceAni then
		self.diceAni:setVisible(false)
	end
	self:refreshUI()
end

function RamadanTheme2024View:checkBld1Order(nextPosIndex)
	if self.checkUseNewActCfg and nextPosIndex and (tonumber(nextPosIndex) > 12 and tonumber(nextPosIndex) < 18 ) then
		self.ui.m_nodeActTop1:setVisible(true)
		self.ui.m_bldAniNode1:setVisible(false)
	else
		if self.ui.m_nodeActTop1:isVisible() then
			self.ui.m_nodeActTop1:setVisible(false)
			self.ui.m_bldAniNode1:setVisible(true)
		end
	end
end

function RamadanTheme2024View:checkPassEvent(nextPosIndex)
	if self.checkUseNewActCfg then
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
	end
end

function RamadanTheme2024View:updateMove(dt)
	if self.curPosIndex == self.endPosIndex then
		--移动结束
		self:endMove()
		return
	end
	local nextPosIndex = (self.curPosIndex + 1 -1)% MAX_POS + 1
	self:checkBld1Order(nextPosIndex)
	self:checkPassEvent(nextPosIndex)
	local curX,curY = self:getPosByIdx(self.curPosIndex)
	local nextX,nextY = self:getPosByIdx(nextPosIndex) 
  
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
function RamadanTheme2024View:jumpAct(config)
	local actId = config.activity_id
	if actId and not ActivityConditionSystem:getInstance():checkOpen("BPScore",actId) then
		LuaController:flyHint("", "", getLang("52665878")) 
		return
	end
	if config.gotype then
	   CCCommonUtilsForLua.jumpToTarget(config.gotype,config.gotype_para)
	else
	   ActivityController.getInstance():openActUI(actId)
	end
	if not self.checkUseNewActCfg then
    	RamadanTheme2024Ctl:setLocalDayEnterSubActTime(actId)
		self:checksubActRedTip(config)
		LogController:postEventLog("BI_THEMEPAGE2023_HIT_SUBACTIVITY",{actId = actId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
	end
end
function RamadanTheme2024View:onClickBtnJump(pSender, event)
	if self.lock then
		return
	end
	local tag = pSender:getTag()
	
	-- if tag < 1 or tag > #self.subConfigs then
	-- 	return
	-- end

	if not  self.subConfigs[tag]  then 
		return
	end 
	local config = self.subConfigs[tag]
	local state,time = RamadanTheme2024Ctl:getConfigState(config)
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
		if state == 2 then
			LuaController:flyHint("", "", getLang("52247059")) 
		end
	end
end
function RamadanTheme2024View:onClickPlay()
	if self.lock then
		return
	end
	local data = RamadanTheme2024Ctl:getData()
	if table.isNilOrEmpty(data) then return end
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
			local aniBtn = utils.createSpine("Anni10YearsTheme_btn","ani_1","sk_Anni10YearsTheme_btn")
			if aniBtn then
				--self.ui.m_goAniNode:addChild(aniBtn)
				--self.ui.m_btnPlaySpr:setVisible(false)
				self.btnAni = aniBtn
				aniBtn:registerSpineEventHandler(function(event) 
					aniBtn:setAnimation(0, "ani_1", true)
				end, spEventType.SP_ANIMATION_COMPLETE)
			end
		else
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
			self.btnAni:setAnimation(0, "ani_2",false)
		else
			self.btnAni:setAnimation(0, "animation",false)
		end
	end
	self.ui.m_btnPlaySpr:setVisible(false)
	self.ui.m_btnPlay:setEnabled(false)
	self.ui.m_btnReward:setEnabled(false)
	--随机步数包括（体力+随机步数的道具），优先消耗体力
	local randomItemId = self.config:getRandomItemId()
	local randomItemCnt = getToolCount(randomItemId)
	if randomItemCnt > 0 and data.freeCount - randomItemCnt <=0 then
		--只剩下随机步数的道具时
		RamadanTheme2024Ctl:reqDice(randomItemId)
		return 
	end
	--消耗体力
	RamadanTheme2024Ctl:reqDice()
end

function RamadanTheme2024View:refreshUI()
	local data = RamadanTheme2024Ctl:getData()
	self.data = data
	if table.isNilOrEmpty(data) then
		return
	end
	self.ui.m_itemCount:setString(data.freeCount.."/"..self.config:getDayMaxDice())
	local restoreTime = RamadanTheme2024Ctl:getRestoreTime()
	--utils.attachCDForLabel( self.ui.m_itemTip, restoreTime,nil,nil,nil,"52665622")
	--预防后端给的nowGrid可能会超过MAX_POS
	self.curPosIndex = (tonumber(data.nowGrid or 1)-1)%MAX_POS + 1
	local posX,posY = self:getPosByIdx(self.curPosIndex)
	local direct = self:getDirectByPosIdx(self.curPosIndex)
	self:setPlayerDirectAndPos(direct,PALYER_STATE.IDLE,ccp(posX,posY))
    self:refreshPlayerTip()
	self:checkBld1Order(self.curPosIndex)
	if not self.curTileGuang then
		local tileGuang = utils.createSpine( "RamadanTheme2024_guang","animation")
		if tileGuang then
			self.ui.m_nodeTileIcon:addChild(tileGuang)
			self.curTileGuang = tileGuang
		end
	end
	if self.curTileGuang then
		self.curTileGuang:setPosition(ccp(posX,posY))
	end
	self:refreshDiceTB()
	--bp入口红点
	local isBpRed = RamadanTheme2024BPCtl:getRedVisible()
	self.ui.m_sprRedBP:setVisible(isBpRed == true)
end
function RamadanTheme2024View:refreshPlayerTip()
	--进行中的事件
	self.ui.m_btnPlayerTip:setZOrder(1)
	local data = RamadanTheme2024Ctl:getData()
	self.ui.m_btnPlayerTip:setVisible(data.eventId ~= "0" )
	if data.eventId ~= "0" then
		local isFinish = tonumber(data.taskObj.state or 0) > 0
	    local tipPic = isFinish and "zhaiyuedafuweng08.png" or "zhaiyuedafuweng07.png"
		if self.checkUseNewActCfg then
			tipPic = isFinish and "10zhouniandafuweng08.png" or "10zhouniandafuweng07.png"
		end
	    self.ui.m_tipSpr:setSpriteFrame(CCLoadSprite:call("getSF",tipPic))
	    self.ui.m_tipSpr:stopAllActions()
		self.ui.m_tipSpr:setPosition(ccp(0,0))
		--播放摇晃动画
		local shake = CCShake:call("createWithStrength", 0.5, 5,4)
		local delay = cc.DelayTime:create(3)
		local callFunc = cc.CallFunc:create(function ()
			  self.ui.m_tipSpr:setPosition(ccp(0,0))
		end)
		local sequence = cc.Sequence:create(shake,delay,callFunc)
		local repeatA = cc.RepeatForever:create(sequence)
		self.ui.m_tipSpr:stopAllActions()
	    self.ui.m_tipSpr:runAction(repeatA)
	end
end
function RamadanTheme2024View:playerFlyScore(starWorldPos)
	local data = RamadanTheme2024Ctl:getData()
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
		  self:updateSubActLimit()
    end)
    node:stopAllActions()
    node:runAction(cc.Sequence:create(scaleTo,delay,spwan,callFunc))
end

function RamadanTheme2024View:playBldOpenAni(actId)
	local xmlData = luaXmlController:getGroupByKey("spring_festival_activity")
	local index = 0
	local ThemeActId = self.config:getActId()
	for k,v in pairs(xmlData) do
		if v.show == "1" and v.theme_aid == ThemeActId and v.activity_id and v.activity_id == actId then
			index = tonumber(v.position)
		end
	end
	if index > 0 then
		if index == 2 then
			self.bldSpineTab[index]:setAnimation(0,"tiaoyue", true)	
		elseif index == 3 then
			self.bldSpineTab[index]:setAnimation(0,"anim", true)
		end		
	end
end

function RamadanTheme2024View:updateSubActLimit()
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
		local subConfigs = self.subConfigs
		local data = RamadanTheme2024Ctl:getData()
		local state_1 = self:checkBPState()
		ActivityConditionSystem:getInstance():updateActData("BPScore", data.score)
		local a = ActivityConditionSystem:getInstance():getData()
		local state_2 = self:checkBPState() 
		for actId, state in pairs(state_1) do
			for k, v in pairs(state_2) do
				if actId == k and state ~= v and v == true then
					self:playBldOpenAni(actId)
					self.lock = false
				else
					self.lock = false
				end
			end
		end
	end
end

function RamadanTheme2024View:checkBPState()
	local subConfigs = self.subConfigs
	local state = {}
	for k, v in ipairs(subConfigs) do
		local actId = v.activity_id
		if actId then
			local ret = ActivityConditionSystem:getInstance():checkOpen("BPScore", actId)
			state[actId] = ret
		end
	end
	return state
end

function RamadanTheme2024View:getNumber(num)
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
    return node,30 * #numTbl
end
--弹出领奖界面
function RamadanTheme2024View:onClickBtnReward()
	if not self.lock then
    	require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance():showPopView()
	end
end
function RamadanTheme2024View:onClickPlayerTip()
	RamadanTheme2024Ctl:showEventView()
end
function RamadanTheme2024View:onClickHelp()
	local desc = self.config:getActDesc()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc)
	PopupViewController:addPopupView(view)
end
function RamadanTheme2024View:onClickMoreItem()
	local is = self.ui.m_nodeItems:isVisible()
	self.ui.m_nodeItems:setVisible(not is)
end
function RamadanTheme2024View:onTouchBegan(x, y)
	if self.checkUseNewActCfg then
		self.ui.m_topTipNode:setVisible(true)
		--for i = 1, #self.subConfigs do
		for i, v in pairs(self.subConfigs) do
			if self.bldTopTipPosList[i] then
				local pos = self.bldTopTipPosList[i]
				local tPos = self.bldTopTipNamePosList[i]
				self.ui["m_topNodeActName"..i]:setPosition(cc.p(pos[1] + tPos[1], pos[2] + tPos[2]))
				local children = self.ui["m_topNodeActName"..i]:getChildren()
				for i = 1, #children do
					children[i]:setOpacity(255)
				end
			end
		end
	else
		for i=1,#self.subConfigs do
			self.ui["m_nodeActName"..i]:setVisible(true)
		end
	end
	for k = 1, 52 do
		local config =  self.config:getGridConfig(k)
		if specialGridArr[k] and isTouchInside(specialGridArr[k], x,y) and config.gridTitle and config.gridDesc then
		--if isTouchInside(self.ui["m_floor"..k], x ,y) and config.gridTitle and config.gridDesc then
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

function RamadanTheme2024View:onTouchEnded(x, y)
   for i=1,#self.subConfigs do
	   self.ui["m_nodeActName"..i]:setVisible(false)
   end
   self.ui.m_topTipNode:setVisible(false)
   local is = self.ui.m_nodeItems:isVisible()
   if is then
	  self.ui.m_nodeItems:setVisible(false)
   end
   if self.descNode then
		self.descNode:setVisible(false)
	end
end
function RamadanTheme2024View:changeTask(taskData)
	for i,v in ipairs(taskData) do
		if  not table.isNilOrEmpty(self.config:getTaskConfig(v.taskId)) then
			RamadanTheme2024Ctl:reqUIData()
			break
		end
	end
end
function RamadanTheme2024View:onEnter( )
	RamadanTheme2024Ctl:reqUIData()
	local name = self.config:getActName()
	self.ui.m_titleTxt:setString(name)
	self:showBldTips()
end

function RamadanTheme2024View:showBldTips()
	local ret = self.config:checkUseNewActCfg()
	if ret and tonumber(ret) == 1 then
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
					chTab[i]:setVisible(true)
				end
				self.ui.m_topTipNode:setVisible(false)
			end
			local action = cc.Sequence:create(repeatAction, cc.CallFunc:create(cb))
			for i = 1, #chTab do
				chTab[i]:runAction(action:clone())
			end
		end
		local subConfigs = self.config:getActConfigs()
		self.ui.m_topTipNode:setVisible(true)
		for i, v in pairs(subConfigs) do
			local state, _ = RamadanTheme2024Ctl:getConfigState(v)
			if state == 1 and self.bldTopTipPosList[i] then
				local pos = self.bldTopTipPosList[i]
				local tPos = self.bldTopTipNamePosList[i]
				self.ui["m_topNodeActName"..i]:setPosition(cc.p(pos[1] + tPos[1], pos[2] + tPos[2]))
				runAction(self.ui["m_topNodeActName"..i])
			end
		end
	end
end

function RamadanTheme2024View:onExit( )
end
function RamadanTheme2024View:onCleanup()
	gNotifierCenter:ignore("msg_RamadanTheme2024_Dice", self.playDiceAni, self)
	gNotifierCenter:ignore("msg_RamadanTheme2024_refresh", self.refreshUI, self)
	gNotifierCenter:ignore("msg_RamadanTheme2024_play_get_score", self.playerFlyScore, self)
	gNotifierCenter:ignore("MSG_COMMON_TASK_CHANGE", self.changeTask, self)
	unscheduleUpdate(self)
end

function RamadanTheme2024View:initLightSpine()
	local node1 = self.ui.m_10logoSmall1
	local node2 = self.ui.m_nodeAct1
	local sp2 = utils.createSpine("sk_DoubleFestival_deng2","animation","sk_DoubleFestival_deng2")
	local sp1 = utils.createSpine("sk_DoubleFestival_deng1","animation","sk_DoubleFestival_deng1")
	node1:addChild(sp2)
	node2:addChild(sp1)
	local pos1X, pos1Y = node1:getPosition()
	local pos2X, pos2Y = node2:getPosition()
	sp2:setPosition(ccp(pos1X-141, pos1Y-163))
	sp1:setPosition(ccp(-32, 27))
end

return RamadanTheme2024View