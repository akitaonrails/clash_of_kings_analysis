
local Utils = Drequire('game.formationTrain.utils.Utils')
local TFCtl = require("game.KingsJourney.KingsJourneyCtl").getInstance()
local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local ccud = cc.UserDefault:getInstance()

local  DailyRewardCell  = class("DailyRewardCell",cc.Layer) 
local  CoverSprite = class("coverSprite",cc.Layer)

local COL_TILED_NUM = 13
local ROW_TILED_NUM = 13
local  uid = utils.getSelfUid()
local ccud_paly_light = uid.."_ccud_paly_light_1"

local KingsJourneyView = class("KingsJourneyView", function( )
   return PopupBaseView:create()
end)

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

function KingsJourneyView:create(viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "miniMapView")
	CCLoadSprite:call("loadDynamicResourceByName", "KingsJourney_face")
	local goods_names = {"goods_01_ext2","goods_01_ext1","goods_01","goods_02","goods_03"}
	for _,v in ipairs(goods_names) do
		CCLoadSprite:call("loadDynamicResourceByName", v)
	end

	local view = KingsJourneyView.new()
	Drequire("game.KingsJourney.KingsJourneyView_ui"):create(view, 0,viewSize)
    
	if view:initNode() then return view end
end
 
function  KingsJourneyView:ctor()

end

function KingsJourneyView:initNode() 

	self.rSignatureMax =  tonumber( TFCtl:getDataConfig("para2") or 3) 
	self.reSigNum = 0
	self.reSignatureDay = {}
    self.isTouchLigt = true 
	self.isGuide = true 
	self.signNumMax = tonumber(TFCtl:getDataConfig("signMax") or 255) 
    self.palyActStats = ccud:getIntegerForKey(ccud_paly_light,0) --0 没播过全点亮动画 1.播完全点亮每播包厢 2 全波完
	self.ui.m_pControlButtonAllLight:setEnabled(false)
    
    self.viewPlayerMap = {}
	self.viewPlayerMax = tonumber(TFCtl:getDataConfig("para7") == "" and  15 or TFCtl:getDataConfig("para7")) 

	self.ui.m_pLabelTTF23:setString(getLang("52665570"))
	
    self:checkCanSharePng()
	self:initCoverMap()
	self:requestDailyReward()
	
	local startTime, endTime = TFCtl:getActivityStartAndEndTime()
	self.startTime = startTime
	self.endTime = endTime
	if not self.v_scheduleId and endTime > getTimeStamp() then
		 self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		 self:updateTime()
	 end
   
	 gNotifierCenter:listen("play_kingjourney_Light", self.play_kingjourney_Light, self)
   -- self:registerTouch()
	return true 
end

function KingsJourneyView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function KingsJourneyView:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbTime:setString(getLang('41576279', CC_SECTOA(self.m_leftTime)))
	end
	if self.m_leftTime <= 0 then
			local now = getWorldTime()
			local startTime, endTime = TFCtl:getActivityStartAndEndTime()
			if startTime <= now and now < endTime then -- 进行中
				self.m_leftTime = endTime - now
				--self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif startTime < endTime and endTime <= now then -- 已结束
				self.ui.m_lbTime:setString(getLang("4249604"))
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId = self.date or "4249603"
				self.ui.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
	end
end


function KingsJourneyView:registerTouch(  )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle(eventType, x, y)
		if eventType == "began" then
		  return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	 end
	self.touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function KingsJourneyView:onTouchBegan(x,y)

   Dprint("KingsJourneyView onTouchBegan")
end

function KingsJourneyView:onTouchEnded(x,y)
 
	Dprint("KingsJourneyView onTouchEnded")
end

function KingsJourneyView:requestDailyReward( )
	local rewards = TFCtl:getDataConfig("para1")
	self._rewardArr = string.split(rewards,"|")
	GlobalData:call("shared"):call("requestMultiRewardData", self._rewardArr)
end 
function KingsJourneyView:onRewardInfoView( )
	local view = Drequire("game.KingsJourney.KingsJourneyRewardInfoView"):create()
    PopupViewController:addPopupView(view)
end 

function KingsJourneyView:toDayZoreTime(nowTime)
	local time = os.date("!*t", nowTime ) 
	time.hour = 0
	time.min = 0
	time.sec = 0
	--local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	--os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local todayTime = os.time(time)
	return todayTime

end 

function KingsJourneyView:updateDailyView(tbl)
   
	 self.rewardArr ={}
	--- self.rewardScales = tbl.rewardScales or {}
	 self.rewardScales = {}
	 self.defaultScale = 1

	 for _,value in pairs(tbl.rewardScales or {}) do  --  当天的倍数是下一天需要显示的倍数，因此这里做一下偏移，
		self.defaultScale = math.max(self.defaultScale,tonumber(value))
		local key = tonumber(_) + 1
		self.rewardScales[tostring(key)] = value
	 end 
      
	 self.sginDay = tonumber(tbl.currDay or -1) + 1   

	 if self.sginDay <=0 then 
		local now = getTimeStamp()
		local startDayTime = self:toDayZoreTime(self.startTime)
		self.sginDay = math.ceil((now -  startDayTime  ) /(3600 * 24)) 
	 end 
	

	 local infoArry  = {}

	 if tbl.signs and tbl.signs ~= "" then 
		local signArr = string.split(tbl.signs,"|")

		for _,value in pairs(signArr) do 
			local data = string.split(value,":")
			infoArry[tostring(data[1])] = data[2]
		end 
	 end 
	 
    
	 self.reSignatureDay = {}
     local isSignNowDay = false 
	 for index = 1,#self._rewardArr do 
		local rwd = GlobalData:call("getCachedRewardData", self._rewardArr[index])
		local rwdData = arrayToLuaTable(rwd)
		local obj = {}
		obj.rwdData = rwdData
		obj.rewardId = self._rewardArr[index]
		obj.isSign = not (infoArry[tostring(index -1)] == nil)
		obj.isSignTime =  infoArry[tostring(index -1)]
		obj.sginDay = self.sginDay
		obj.nowDay = index
		obj.rwaType = 2

		if index <= self.sginDay then 
			obj.rewardScale =  tonumber(self.rewardScales[tostring(index)] or 1) 
		else 
			obj.rewardScale =  tonumber(self.rewardScales[tostring(index)] or self.defaultScale) 
		end  
		
		if index < self.sginDay and (not obj.isSign)  then 
			self.reSignatureDay[#self.reSignatureDay + 1] = index
		end 

		if index == self.sginDay and  obj.isSign  then 
			isSignNowDay = true 
		end 
		self.rewardArr[#self.rewardArr + 1] = obj
	 end 
	  
	 local obj = {}
	 obj.rwaType = 1
	 obj.sginDay = self.sginDay
	 obj.nowDay = #self._rewardArr
	 self.rewardArr[#self.rewardArr + 1] =  obj

	 self.ui.m_pControlButton27:setEnabled(self.ownerArea ~= -1 and infoArry[tostring(self.sginDay-1)] == nil)
     
	 if isSignNowDay then
		ButtonSmoker:setText(self.ui.m_pControlButton27, "4249602")
	 else 
		ButtonSmoker:setText(self.ui.m_pControlButton27, "52665559")
	 end 
	 
	 self:upDailyTableVeiw()
	
end 


function KingsJourneyView:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end

function KingsJourneyView:updatePlayALLTime()
    local timeStr =  TFCtl:getDataConfig("para5")
	local startTime = self:getTime(timeStr)
	local isPlay = getTimeStamp() >= startTime
	return isPlay
end 

function KingsJourneyView:upDailyTableVeiw()

	if not self.m_tableView then 
		self.m_tableView = cc.TableView:create(self.ui.m_pNodeProgress:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		-- self.m_tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
		self.ui.m_pNodeProgress:addChild(self.m_tableView)
	end 
	self.m_tableView:reloadData()
end 



function KingsJourneyView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.rewardArr) then return end
    
    local luaIndex  = idx +1 
	local reward  =  self.rewardArr[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell = DailyRewardCell:create() --默认为0
	end
	cell:updateView(reward)
	return cell
end

function KingsJourneyView:numberOfCellsInTableView(tabView)
    local len =  #self.rewardArr
	return len
end


function KingsJourneyView:cellSizeForTable(tabView, idx)
	return 100, 125
end

function KingsJourneyView:checkCanSharePng()
	if isShieldShareBtn() then return end
	--抽到金色品质才显示分享按钮
	local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("KingsJourneyView_share")
    if not canShare then
        return
    end
    local params = {
        sceneKey = "KingsJourneyView_share",
        spriteName = "gameSceneShare_BTN.png",
        buttonSize = cc.size(96,33),
        position = ccp(0,0),
		biKey = "BI_KJOURNEY_SHARED",
    }
    gameShareCtl:addShareButtonOnNode(self.ui.m_pNodeShare,params)
end



function KingsJourneyView:initCoverMap( )
    
	 self.coverArr = {}
     self.touchId  =  -1 
	 local touchCallBack =  function(id,x,y)
		
		if self.touchId == id then 
			if self.ownerArea == -1 then  --点亮
				--if self.isTouchLigt then 
					TFCtl:reqKingjourneyLightUp(self.touchId)
				--	self.isTouchLigt = false 
				--end 
				
			else 
				self.isTouchLigt = true 
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665564"))
			end 
			
		else 
			self.touchId = id
			local posx,posy = self.coverArr[tostring(id)]:getPosition()
			self.choseSpine:setVisible(true)
			self.choseSpine:setPosition(ccp(posx + 23,posy +23))
		end 
		
	 end 
	 
    for x = 0,COL_TILED_NUM - 1 do
		for  y = 0,ROW_TILED_NUM - 1 do
            
			local key = y * ROW_TILED_NUM + x
			local  params = {}
			params.x =  x
			params.y = y
			params.id = key
			params.maxNum = self.signNumMax
			params.touchCallBack = touchCallBack
			local cSprite =  CoverSprite:create(params)
			
			self.coverArr[tostring(key)] = cSprite
			cSprite:setTag(key)
			cSprite:setAnchorPoint(ccp(0,0))
			cSprite:setPosition(ccp(y*46,-(x+1)*46))
			--self.ui.m_pCoverLayer:addChild(cSprite)
			self.ui.m_pNodeCover:addChild(cSprite)
		end 
	end 

	self:initChoseSpine()
end


function KingsJourneyView:onClockin( )
	
	TFCtl:reqKingjourneySignReward(-1)
end

function KingsJourneyView:onRSignature( )
   
	if(self.reSigNum >= self.rSignatureMax) then 
		
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665579"))
		return 
	end 

	local gold = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")

	if self.rSignaturePrice <= tonumber(gold) then 

		if #self.reSignatureDay > 0 then 
			local index =  tonumber(self.reSignatureDay[1]) - 1
			TFCtl:reqKingjourneySignReward(index)
		else 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("111909"))
		end 
	
    else 
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111909"))
	end 
	
end

function KingsJourneyView:onDescribe( )

	local isRushData = TFCtl:getDataConfig("para6") or "0" 
	isRushData = (isRushData == "") and "0" or isRushData

	if isRushData == "1" then
		ccud:setIntegerForKey(ccud_paly_light,0)
		ccud:flush()
	end 

	local tbl = {}
    tbl["content"] = getLang("52665580")
    tbl["title"] = getLang("108730")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end


--1已经被锁定，点亮失败,2已经被点亮,3数据未初始化,4其他错误,如不能点亮
function KingsJourneyView:update_kingjourney_LightUp(tbl)

	local pamars = {}
	pamars.sum =  tbl.sum
	pamars.rewardArr = tbl.rewardArr 
	local sum = tbl.sum 
	self.isTouchLigt = true 
	local  retCode =  tbl.retCode
	if retCode == "1" then  
		CCCommonUtilsForLua:call("flyText", getLang("52665567"))
	elseif retCode == "2" then 
		CCCommonUtilsForLua:call("flyText", getLang("52665564"))
	elseif retCode == "3" then 
		CCCommonUtilsForLua:call("flyText", getLang("132371"))
	elseif retCode == "4" then 
		CCCommonUtilsForLua:call("flyText", getLang("132371"))
	elseif retCode == "0" then 
        
		self.rewardConfig = tbl
		TFCtl:reqKingjourneyData()
		TFCtl:reqKingjourneySignInfo()

		if 	self.hand then 
			self.hand:setVisible(false)
			self.hand:stopAllActions()
		end 
		local view = Drequire("game.KingsJourney.KingsJourneyRewardView"):create(self.rewardConfig)
		PopupViewController:addPopupView(view)
	end 
	
	
end 

function KingsJourneyView:update_kingjourney_signInfo(tbl)
    self.reSigNum = tonumber(tbl.reSigNum or 0)
	self.reSigNum = self.reSigNum < 0 and 0 or self.reSigNum
	self:updateDailyView(tbl)
	self:updateRSignature()
	
end 

function KingsJourneyView:updateRSignature()
    
	local  num  = self.rSignatureMax - self.reSigNum
	num  = math.max(0,num)

    local isEnanle = num > 0 and #self.reSignatureDay > 0 and self.ownerArea ~= -1
	self.ui.m_pControlButton28:setEnabled(isEnanle)

	self.rSignaturePrice = tonumber(TFCtl:getDataConfig("para3"))
	self.ui.m_pLabelTTF32:setString(TFCtl:getDataConfig("para3"))
     
	
	self.ui.m_pLabelTTF33:setString(getLang("101284",num,self.rSignatureMax))
end 


function KingsJourneyView:checkGuide()

	if self.ownerArea ~= -1 then
		return 
	end 
	local nodeTmp = nil 
	for  _,value in pairs(self.coverArr) do 
		local node = value
		if node.nowNum <  node.nowSignNumMax then 
			nodeTmp = node
			break
		end 
		
	end 

	if nodeTmp then 
		local posx,posy = nodeTmp:getPosition()
		self:playHandGuide(posx + 30,posy - 45)
	end 
	LuaController:flyHint("", "", getLang("52665572"))   --跨服状态,不能开启
	--CCCommonUtilsForLua:call("flyHint", "", "", getLang("52665572"))
end 
function KingsJourneyView:update_kingjourney_view(tbl)

   
   local areas = tbl.areas or {}

   for  _,value in pairs(areas) do 
	  local node = self.coverArr[tostring(value.area)] 
	  if node then
		node:updateSignNum(tonumber(value.curNum)) 
	  end 
   end 

    self.lightSumNum = tonumber(tbl.sumNum) < 0 and 0 or tonumber(tbl.sumNum)
	self.lightMaxNum= tonumber(tbl.maxNum)
	self.ownerArea = tonumber(tbl.ownerArea or -1)
	
	self.ui.m_pLabelTNum:setString(getLang("52665558")) 
	self.ui.m_pLabelNum:setString(self.lightSumNum)  
	  
	adaptLabel(self.ui.m_pLabelTNum,self.ui.m_pLabelNum)
	self.territoryAreas = tbl.alliAreas or {}

	self.ui.m_pNodePlayer:removeAllChildren()
   
	self:addPlayerSign(self.ownerArea,true)
     
	

	local  myUid =   utils.getSelfUid()
	 for  _,value in pairs(self.territoryAreas) do 
		if value.uid ~= myUid then 
			self:addPlayerSign(value.area,false)
		end 
	 end 
     
	if (self.lightSumNum >= self.lightMaxNum)  then  --展示动画 /时间到全亮
        self:initFinshSpine()
	end 
    local findReward = tbl.findReward or "0"
	local isPlayALLTime =  tbl.isPlayALLTime or "0"
	if  isPlayALLTime == "1"  and  findReward == "0" and self.lightSumNum >= self.lightMaxNum then 
		self:palyChangeSpine()
		self:palyBoxSpine()
	
	end 

	if self.isGuide then 
		self:checkGuide()
	end 
	
	self.ui.m_pNodebottom:setVisible(self.ownerArea ~= -1)
    self:updateRSignature()
end

function KingsJourneyView:addPlayerSign(areaId,isMine)
	

	local node = self.coverArr[tostring(areaId)]
	if node == nil then 
		return
	end 
    
	if not  self.viewPlayerMap[tostring(areaId)] then 
		self.viewPlayerMap[tostring(areaId)] =  0 
	end 



	local num =  self.viewPlayerMap[tostring(areaId)]

	if  num > self.viewPlayerMax then 
		return
	end 

	self.viewPlayerMap[tostring(areaId)] =  num + 1


	local posx,posy = node:getPosition()
	
	

	local pic = ""
	local scale = 1
	local offsetX= math.random(2,42)
	local offsetY= math.random(2,42)
    local zOrder = 99
	if  isMine  then 
	    pic = "position_city.png"
		scale = 0.5
		offsetX = 23
		offsetY = 20
		zOrder = 10086
	else 
		pic = "position_alli.png"
		scale = 0.35
	end 
    
	local sprite = utils.getSafeSprite(pic, "Common666_res_btn.png")
    sprite:setAnchorPoint(ccp(0.5,0))
	sprite:setScale(scale)
	sprite:setZOrder(zOrder)

	sprite:setPosition(ccp(posx + offsetX, posy + offsetY))
	self.ui.m_pNodePlayer:addChild(sprite)

end 
function KingsJourneyView:play_kingjourney_Light()
     
	local posx,posy = self.coverArr[tostring(self.touchId)]:getPosition()
	self:showAnimation(ccp(275,-300),ccp(posx,posy))

end 
--1.kingjourney.data	获取面板信息，点击打开
-- areas	array
-- 		area int 区块编号、
-- 		curNum	int	已经点亮数量
	
-- 	sumNum	int	总共已经点亮数量
-- 	maxNum	int	最多点亮数量
	
-- 	alliAreas	array
-- 		area 	int	点亮区块编号
-- 	ownerArea	int	我点亮的区块

function KingsJourneyView:onEnter( )


	

	gNotifierCenter:listen("update_kingjourney_view", self.update_kingjourney_view, self)
	gNotifierCenter:listen("update_kingjourney_LightUp", self.update_kingjourney_LightUp, self)
	gNotifierCenter:listen("update_kingjourney_signInfo", self.update_kingjourney_signInfo, self)
    
	ccud:setBoolForKey("KingsJourneyRedView",false)
	ccud:flush()

	TFCtl:reqKingjourneyData()
	TFCtl:reqKingjourneySignInfo()

--	self:showAnimation(ccp(275,-300),ccp(0,0))
end

function KingsJourneyView:onExit()
	self:closeSchedule()
	gNotifierCenter:ignore("update_kingjourney_view", self.update_kingjourney_view, self)
	gNotifierCenter:ignore("update_kingjourney_LightUp", self.update_kingjourney_LightUp, self)
	gNotifierCenter:ignore("update_kingjourney_signInfo", self.update_kingjourney_signInfo, self)
	self:stopAllActions()
	--gNotifierCenter:ignore("play_kingjourney_Light", self.play_kingjourney_Light, self)
	
end

function KingsJourneyView:initFinshSpine()

	local atlasName = "sk_KingsJourney_Finish.atlas"
	local jsonName = "sk_KingsJourney_Finish.json"
    local finish  =  utils.createSpineAnimation(atlasName, jsonName)

   if finish  then
		self.ui.m_pNodeCover:addChild(finish)
		finish:setAnimation(0, "animation", true)
		finish:setPosition(ccp(300,-480))
	end
    
end 

function KingsJourneyView:initChoseSpine()

	local atlasName = "sk_KingsJourney_Point.atlas"
	local jsonName = "KingsJourney_Point.json"
    self.choseSpine  =  utils.createSpineAnimation(atlasName, jsonName)

   if self.choseSpine  then
		self.ui.m_pNodeCover:addChild(self.choseSpine)
		self.choseSpine:setAnimation(0, "80", true)
		self.choseSpine:setVisible(false)
	end
    
end 

function KingsJourneyView:showAnimation(pos,endPos)
    -- 动画

	local startP = pos
	local endP = endPos

	--self.ui.m_pNodeCover
	local pNode = cc.Node:create()
	self.ui.m_pNodeCover:addChild(pNode)
	local prefix = "Collection_expF_"
	local count = 3
	for i = 1, count do
		local path = prefix .. tostring(i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			particle:setStartColor(cc.c4b(1.0, 0.77, 0, 1.0))
			particle:setEndColor(cc.c4b(0, 0, 0, 0))
			particle:setPositionType(1)
		elseif (i == 2) then
			particle:setStartColor(cc.c4b(1.0, 0.55, 0, 1.0))
			particle:setEndColor(cc.c4b(1, 0.96, 0.5, 0))
			particle:setPositionType(0)
		elseif (i == 3) then
			particle:setStartColor(cc.c4b(1.0, 0.9, 0, 1.0))
			particle:setEndColor(cc.c4b(0, 0, 0, 0))
			particle:setPositionType(1)
		end
		
		pNode:addChild(particle)
	end

	pNode:setPosition(startP)
	local function callback() 
		pNode:removeFromParent() 
		createTableFlyReward(self.rewardConfig.rewardArr)
	end
	local func = cc.CallFunc:create(callback)
	local moveTo = cc.MoveTo:create(0.8, endP)
	--local easeExponentialIn = cc.EaseExponentialOut:create(moveTo)
	local delT = cc.DelayTime:create(0.5)
	local fadeOut = cc.FadeOut:create(0.2)

	local seqFadeOut = cc.Sequence:create(delT,fadeOut)
	local spawn = cc.Spawn:create(moveTo, seqFadeOut)
	pNode:runAction(cc.Sequence:create(spawn, func))
    -- local node = Utils.createParticle('petupgrade_lizituowei1')
    -- node:setPosition(pos)
    -- self.ui.m_pNodeCover:addChild(node)
    -- local beziercofig = {}
    -- -- end

	-- beziercofig[3] = endPos
    -- --cc.p(endx,endy)
    -- -- control
    -- beziercofig[1] = cc.p(pos.x, pos.y/2)
    -- beziercofig[2] = beziercofig[1]
    -- local forward = cc.BezierTo:create(0.5, beziercofig)
    -- forward = tolua.cast(forward, "cc.ActionInterval")
    -- node:runAction(cc.Sequence:create(cc.DelayTime:create(0.3),forward, cc.CallFunc:create(function ()   
    --   --  createTableFlyReward(self.rewardConfig.rewardArr)
    -- end), cc.RemoveSelf:create()))
end

function KingsJourneyView:palyBoxSpine()
    
	if not (self.palyActStats  == 1) then 
		return 
	end 
	self.isGuide = false 
	local atlasName = "sk_KingsJourney_RewardBox.atlas"
	local jsonName = "KingsJourney_RewardBox.json"
     self.boxSpine  =  utils.createSpineAnimation(atlasName, jsonName)

   if  self.boxSpine then
		self.ui.m_pNodeBox:addChild( self.boxSpine)
		self.boxSpine:setPosition( ccp(10,-160))

		   
		local animtime =  self.boxSpine:call("getAnimationDuration", "1fall")
	
		self.boxSpine:runAction(utils.getDelayAction(animtime, function (  )
			--self.boxSpine:removeFromParent()
			--self.palyActStats  = 2
			self.boxSpine:setAnimation(0, "2shake", true)
			self.ui.m_pControlButtonAllLight:setEnabled(true)
		    -- ccud:setIntegerForKey(ccud_paly_light,self.palyActStats)
			-- ccud:flush()
		end))
	
		self.boxSpine:setAnimation(0, "1fall", false)
	end
    
end 
function KingsJourneyView:onGetRewardAllLight()
	Dprint("onGetRewardAllLight")

	self.boxSpine:runAction(utils.getDelayAction(1, function (  )
	
	    self.boxSpine:removeFromParent()
		self.ui.m_pControlButtonAllLight:setEnabled(false)
		self.palyActStats  = 2
		TFCtl:reqKingjourneyReward()
		ccud:setIntegerForKey(ccud_paly_light,self.palyActStats)
		ccud:flush()

		self:checkGuide()
		
	end))

	self.boxSpine:setAnimation(0, "3open", false)
	
	
end 

function KingsJourneyView:playHandGuide(x,y)

	if not self.hand then
		self.hand = CCLoadSprite:call("createSprite", "UI_hand.png")
		self.hand:setAnchorPoint(ccp(0.5,0))
		self.hand:setRotation(tonumber(90) )
		self.hand:setZOrder(99)
		self.ui.m_pNodeCover:addChild(self.hand)
	end
	self.hand:setVisible(true)
	self.hand:setPosition(ccp(x,y))
	--动作
	
	local moveBy = cc.MoveBy:create(0.5, ccp(-20, 30))
	local moveRBy = cc.MoveBy:create(0.5,ccp(20, -30) )
	local fadeAction = cc.Sequence:create(moveBy, moveRBy)
	local repeatAction = cc.Repeat:create(fadeAction,6)
	local callFunc = cc.CallFunc:create(function ()
		 self.hand:setVisible(false)
		 self.hand:stopAllActions()
	end)
	self.hand:stopAllActions()
	self.hand:runAction(cc.Sequence:create(repeatAction, callFunc))
end
function KingsJourneyView:palyChangeSpine()
      
	if self.palyActStats ~= 0 then
		return 
	end 
	self.isGuide = false 
	local atlasName = "sk_KingsJourney_Change.atlas"
	local jsonName = "KingsJourney_Change.json"
    local changeSpine  =  utils.createSpineAnimation(atlasName, jsonName)

   if changeSpine then
		self.ui.m_pNodeChange:addChild(changeSpine)
		changeSpine:setPosition( ccp(10,-185))

		local timeScale =   tonumber(TFCtl:getDataConfig("para8") == "" and  1 or TFCtl:getDataConfig("para8"))
		
		changeSpine:setTimeScale(timeScale)
		   
		local animtime = changeSpine:call("getAnimationDuration", "animation")
		animtime = animtime/timeScale
		changeSpine:runAction(utils.getDelayAction(animtime - 0.1, function (  )
			changeSpine:removeFromParent()
			self.palyActStats  = 1
		    ccud:setIntegerForKey(ccud_paly_light,self.palyActStats)
			ccud:flush()
		    PopupViewController:call("removeLastPopupView")
		
			local view = Drequire("game.activity.ThemePage2023.ThemePage2023View"):create(true)
			PopupViewController:addPopupInView(view)
		end))
	
		changeSpine:setAnimation(0, "animation", true)
	end
    
end 


function KingsJourneyView:onCleanup()

	gNotifierCenter:ignore("play_kingjourney_Light", self.play_kingjourney_Light, self)
	
end
-------------------------------DailyRewardCell-------------------------------------------------
function DailyRewardCell:create()
	local view = DailyRewardCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"KingsJourneyRewardCell.ccbi",0,nil,true,{"onRewardView"})
	if view:initNode() then return view end
end

function  DailyRewardCell:ctor()

end

function DailyRewardCell:initNode()

	return true 
end 
function DailyRewardCell:onRewardView()
     
	-- obj.rwdData = rwdData
	-- obh.rewardId = _rewardArr[index]

	local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = self.config.rewardId, 
        reward= self.config.rwdData,
    })
    PopupViewController:call("addPopupView", view)

end 

function DailyRewardCell:setIconGray(node,is)
    if node then 
		CCCommonUtilsForLua:setSpriteGray(node, is)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_spriteBg, is)
	end 
end 

function DailyRewardCell:updateView(paramars)
	self.config = paramars
	if self.config.rwaType == 1 then
		self.ui.m_bar:setVisible((self.config.nowDay <= self.config.sginDay))
		self.ui.m_pNodeReward:setVisible(false)
	else 
		self.ui.m_pNodeReward:setVisible(true)
		self:updateViewByType(paramars)
	end 
end 
function DailyRewardCell:updateViewByType(paramars)
      self.config = paramars
	--   obj.isSign = not (infoArry[tostring(index)] == nil)
	--   obj.isSignTime =  infoArry[tostring(index)]
	  if next(self.config.rwdData) ~= nil then
		 local  itemdata = self.config.rwdData[1].value
		 local picName =   CCCommonUtilsForLua:call("getPropByIdGroup","goods", itemdata.id,"icon")..".png"
		 self._iconSpr = CCLoadSprite:createSprite(picName,RewardTypeConfig.R_GOODS)
         self.ui.m_pNodeItem:removeAllChildren()
		 self.ui.m_pNodeItem:addChild(self._iconSpr)

		
	  end

      self.ui.m_pNodeEffect:removeAllChildren()
      
	  self.ui.m_boxOpen:setVisible(false)
	  self.ui.m_pSpriteClose:setVisible(false)
	  if self.config.isSign == false and self.config.nowDay < self.config.sginDay then  --漏签
		self.ui.m_pSpriteClose:setVisible(true)
		self:setIconGray(self._iconSpr,true)
	  elseif self.config.isSign == true then 
		self.ui.m_boxOpen:setVisible(true)
		self:setIconGray(self._iconSpr,true)
	  else 

		self:setIconGray(self._iconSpr,false)

		if  self.config.nowDay == self.config.sginDay and (not self.config.isSign)   then 
			local atlasName = "sk_KingsJourney_Effect.atlas"
			local jsonName = "KingsJourney_Effect.json"
			local  effect  =  utils.createSpineAnimation(atlasName, jsonName)

			if effect  then
				self.ui.m_pNodeEffect:addChild(effect)
				effect:setAnimation(0, "animation", true)
			end
		end 
		
	  end 
     
	  self.ui.m_topLabel:setString(self.config.nowDay)
       
	
	     self.ui.m_bar:setVisible((self.config.nowDay <= self.config.sginDay))
         self.ui.m_pNodeScale:removeAllChildren()
		 if self.config.rewardScale > 1 then 
			local pngName = "kingJourney_xiangsudaka_x"..self.config.rewardScale ..".png"
			local scaleImg = CCLoadSprite:call("createSprite", pngName)
			self.ui.m_pNodeScale:addChild(scaleImg)
		 end 
	--   local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",_avatarId,"icon")..".png"
	--   local _iconSpr = CCLoadSprite:createSprite(_iconName,RewardTypeConfig.R_GOODS)
	--   self.ui.m_nodeAvatarIcon:addChild(_iconSpr)
end 
-------------------------------CoverSprite-------------------------------------------------
function CoverSprite:create(params)
	local view = CoverSprite.new()
	if view:initNode(params) then return view end
end

function CoverSprite:ctor()
   
end

function CoverSprite:initNode(params)
	
	self:setContentSize(cc.size(45,45))
	local spName = "kingJourney_"..(params.x + 1).."_"..(params.y+1)..".png" 
	self.coverSpr =  utils.getSafeSprite(spName, "kingJourney_xiangsudaka_xiangsuzhegai.png")
    self.touchCallBack = params.touchCallBack
    self.id = params.id 
	self.opacity = 255
	self.nowSignNums = 0
	self.nowNum = 0
	self.nowSignNumMax = params.maxNum
	self.coverSpr:setAnchorPoint(ccp(0,0))
	self:addChild(self.coverSpr)
    
	self:registerTouch()
	return true 
end 

function CoverSprite:registerTouch()

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle(eventType, x, y)
		if eventType == "began" then
		  return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	 end
	self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function CoverSprite:onTouchBegan(x,y)

    if touchInside(self.coverSpr, x, y) then
       return true 
    end
    return false 

end 

function CoverSprite:updateSignNum(nowNum)
	self.nowNum = nowNum
	local opacity = math.ceil((self.nowSignNumMax - self.nowNum)  * 255/self.nowSignNumMax) 
	if self.opacity ~= opacity then 
		self.opacity =  opacity
		self.coverSpr:setOpacity(opacity)
	end 
	
end 

function CoverSprite:onTouchEnded(x,y)

	 if self.touchCallBack then 
		self.touchCallBack(self.id)
	 end 
	 
end 

return KingsJourneyView