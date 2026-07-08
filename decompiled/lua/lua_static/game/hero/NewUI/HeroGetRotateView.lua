HeroGetRotateView = class("HeroGetRotateView", function()
        return PopupBaseView:create()
    end
)
HeroGetRotateView.__index = HeroGetRotateView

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
local PLATE_TURN_STEP_MOVING = 6
local noticesList = {}
local moveLimitSpeed = 100
local rankCellHeight = 50
--------------------------- 转盘信息 Start ---------------------------
-- HeroGetRotateInfoCmd = class("HeroGetRotateInfoCmd", LuaCommandBase)
-- function HeroGetRotateInfoCmd.create(turnType)
-- 	local ret = HeroGetRotateInfoCmd.new()
-- 	ret:initWithName("generaltrun.openui")
-- 	ret:putParam("turnType", CCString:create(turnType))
-- 	return ret
-- end

-- function HeroGetRotateInfoCmd:handleReceive(dict)
--     local flag, params = self:parseMsg(dict)
--     Dprint("HeroGetRotateInfoCmd:handleReceive | parse flag=", flag)
--     if (type(flag) == "boolean") then
--         return flag
--     end
--     CCSafeNotificationCenter:postNotification("generaltrun_openui",params)
-- 	return true
-- end
--------------------------- 转盘信息 End ---------------------------
--------------------------- 抽奖信息 Start ---------------------------
-- HeroGetRotateUseItemCmd = class("HeroGetRotateUseItemCmd", LuaCommandBase)
-- function HeroGetRotateUseItemCmd.create(wheelId,wheelNum,turnType)
-- 	local ret = HeroGetRotateUseItemCmd.new()
-- 	ret:initWithName("generaltrun.openwheel")
-- 	ret:putParam("num", CCInteger:create(wheelNum))
-- 	ret:putParam("id", CCString:create(wheelId))
-- 	ret:putParam("turnType", CCString:create(turnType))
--     ret:putParam("wheelObject", CCString:create("player"))
-- 	return ret
-- end

-- function HeroGetRotateUseItemCmd:handleReceive(dict)
--     local flag, params = self:parseMsg(dict)
--     Dprint("HeroGetRotateUseItemCmd:handleReceive | parse flag=", flag)
--     if (type(flag) == "boolean") then
--         return flag
--     end
--     CCSafeNotificationCenter:postNotification("generaltrun_openwheel",params)

-- 	return true
-- end
--------------------------- 抽奖信息 End ---------------------------

------------------------------------------ HeroGetRotateView Start --------------------------------------------

function HeroGetRotateView:create(rotateId, turnType) -- 通用抽奖转盘界面，rotateId为hero_roulette表中id，turnType为跟后端确认的特定字符串，新加转盘需要再跟后端确认
  	local view = HeroGetRotateView.new()
	Drequire("game.hero.NewUI.HeroGetRotateView_ui"):create(view, 0)
	if view:initView(rotateId, turnType) == false then
		return nil
	end
  	return view
end

function HeroGetRotateView:initView(rotateId, turnType)
	if rotateId == "41042001" and FunOpenController:isUnlock("fun_cokRoulette", true) == false then
		return false
	elseif rotateId == "89699" and FunOpenController:isUnlock("fun_fineIronRoulette", true) == false then
		return false
	end	
	self.m_curWheelId = rotateId
	self.m_turnType = turnType
	self:setHDPanelFlag(true)
  	MyPrint("cjy initPanelData")

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_bottomNode:setPositionY(0)
	end

	local baseNode = cc.Node:create()
	baseNode:setScaleX(1.2)
	self.ui.m_wallNode:addChild(baseNode, -1)
	local winSize = self:getContentSize()
	dump(winSize.height, " winSize.height is: ")
	addWrapSprite(baseNode, "activity1_wall.png", winSize.height - 610)

  	self:initPanelData()

    return true
end

-- 刷新函数
function HeroGetRotateView:refreshRewardData(ref)
	local refTable = dictToLuaTable(ref)
	self.normalFree = 0
	self.m_curResultDatas = refTable.list
	if self.m_curResultDatas and #self.m_curResultDatas > 0 then
		self.getResult = true
		-- local nowGold = tonumber(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")) 
		-- nowGold = nowGold - self.needGold
		-- nowGold = math.max(nowGold , 0)

		-- GlobalData:call("shared"):getProperty("playerInfo"):setProperty("gold", nowGold)
		-- CCSafeNotificationCenter:postNotification("city_resources_update")

		-- 选中索引
		self.selectPlateNum = self.m_curResultDatas[1].index + 1
		self.selectPlateAngle = ((self.selectPlateNum-1) * oneCircleDegree / self.plateNum)

		if cc.UserDefault:getInstance():getBoolForKey("HEROGETROTATE_ISQUICK", true) then
			self.ui.m_turnCenterNode:stopAllActions()
			self:showPlateResult()
		end
	end


	if self.m_self_show_list and refTable.list then
		for k,v in pairs(refTable.list) do
			local tbl = {}
			tbl.itemid = v.item
			tbl.itemnum = v.num
			table.insert(self.m_self_show_list , tbl)
		end
	end
end

function HeroGetRotateView:changePlateData()
	-- 计算间隔
	local angle = oneCircleDegree / maxPlateNum
	local x = 0;
	local y = 0;
	for i = 1, maxPlateNum do
		local angle1 = angle * (maxPlateNum - i + 1) * PI / 180
		x = math.sin(angle1) * oneCircleRadius
		y = math.cos(angle1) * oneCircleRadius
		local plateNode = self.plateNodeTbl[i]
		plateNode:setPosition(ccp(x, y))
		
		local bgSpr = plateNode:getChildByTag(1)
		local IconNode = plateNode:getChildByTag(2)
		IconNode:removeAllChildren(true)

		local color = math.min(math.max((tonumber(self.m_quality[i]) - 1) , 0) , 5)
		local colorBg = CCLoadSprite:createSprite("color_c_"..color..".png")
		if colorBg then
			IconNode:addChild(colorBg)
			colorBg:setScale(1.08)
		end

		CCCommonUtilsForLua:createGoodsIcon(tonumber(self.curRewardItemData[i]), IconNode, CCSize(88, 88) )
		IconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)

		local numBg = CCLoadSprite:createSprite("frame_02png.png")
		IconNode:addChild(numBg)
		numBg:setPosition(0, 0 - self.itemBgSize.height*0.3)
		numBg:setScale(0.7)
		numBg:setOpacity(155)
		local numTxt = cc.Label:createWithSystemFont(self.curRewardNumData[i], "Helvetica", 24, cc.size(0.0,0))
		IconNode:addChild(numTxt)
		numTxt:setColor(cc.c3b(167, 127, 55))
		numTxt:setPosition(0,  0 - self.itemBgSize.height * 0.3)

	    if self.curRewardData.important then
	    	for a,v in ipairs(string.split(self.curRewardData.important,";")) do
	    		if i == tonumber(v) then
		    		local particleNode = cc.Node:create()
		    		local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
				    PaticleEff:setPosition(cc.p(0,0));
				    particleNode:addChild(PaticleEff);
				    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
				    PaticleEff2:setPosition(cc.p(0,0));
				    particleNode:addChild(PaticleEff2);
				    IconNode:addChild(particleNode)
		    	end
	    	end
	    end
	end
	if self.plateState == PLATE_TURN_STEP_0  then
	    self.ui.txt_clickOnceGold:setString(self.curRewardData.gold)
	    --免费
		if self.normalFree >=1 then
			self.ui.node_btnOnceContent:setVisible(false)
			self.ui.txt_clickOnce:setString(getLang("164536"))-- 164536=免费开启
			self.ui.txt_clickOnce:setPositionY(self.ui.m_clickBtn_Once:getPositionY())
	    	self.ui.txt_clickTenGold:setString(tonumber(self.curRewardData.gold) * 9)
		else
			self.ui.node_btnOnceContent:setVisible(true)
			self.ui.txt_clickOnce:setString(getLang("140457")) -- 140457=开启一次
			self.ui.txt_clickOnce:setPositionY(self.ui.m_clickBtn_Once:getPositionY() + 15)
	    	self.ui.txt_clickTenGold:setString(tonumber(self.curRewardData.gold) * 10) 
		end
		self.ui.txt_clickTen:setString(getLang("140458"))-- 140458 = 连开10次
		--可用
		if self.normalFree >= 1 then	--开 1		
			self.ui.m_clickBtn_Once:setEnabled(true)
		elseif self.normalFree < 1 and self:getItemCount() >= tonumber(self.curRewardData.gold) then 
			self.ui.m_clickBtn_Once:setEnabled(true)
		else
			self.ui.m_clickBtn_Once:setEnabled(false)
		end
		if self:getItemCount() >= tonumber(self.curRewardData.gold) * 9 and self.normalFree >=1 then --开 10
			self.ui.m_clickBtn_serial:setEnabled(true)
		elseif self:getItemCount() >= tonumber(self.curRewardData.gold) * 10 and self.normalFree < 1 then
			self.ui.m_clickBtn_serial:setEnabled(true)
		else
			self.ui.m_clickBtn_serial:setEnabled(false)
		end
	end

	for k,v in pairs(self.m_self_show_list) do
	    local color = CCCommonUtilsForLua:getPropById(tostring(v.itemid) , "color")
	    for a,b in pairs(self.curRewardItemData) do
	        if v.itemid == b and v.itemnum and tonumber(v.itemnum) == tonumber(self.curRewardNumData[a]) then
	            color = self.m_quality[a]
	            self.m_self_show_list[k].color = color
	            break
	        end
	    end
	end
	local sourceData = {}
	local dataCount = #self.m_self_show_list
	for i=dataCount,1,-1 do
		table.insert(sourceData , self.m_self_show_list[i])
	end
	self.ui:setTableViewDataSource("m_tableView", sourceData)
end

function HeroGetRotateView:initPanelData()

	local descNode = callItSelfCallFunc(CommonItemDescNode, "create", "", "", false)
	local curSize = self.ui.m_turnNode:getContentSize()
	descNode:setPosition(curSize.width*0.5, curSize.height*0.5)
	self.ui.baseNode:addChild(descNode)
	self.descNode = descNode
	descNode:setVisible(false)

  	self.plateState = PLATE_TURN_STEP_0
  	self.curRewardData = {}
	self.actionNode = CCNode:create()
	self:addChild(self.actionNode)
	self.descNodeHightPos = cc.p(curSize.width*0.5, self.ui.m_turnNode:getPositionY() - self.ui.m_turnNode:getContentSize().height*0.5)
	self.m_limitlevel = 0
	self.getResult = false
	self.m_retRewardTbl = {}

	-- 初始化盘子上的控件
	self.plateNodeTbl = {}

	for i = 1, maxPlateNum do
		local plateNode = CCNode:create()
		self.plateNodeTbl[i] = plateNode
		self.ui.m_turnCenterNode:addChild(self.plateNodeTbl[i])
		local bg = CCLoadSprite:createSprite("TreasureBoxItemBg.png")
		plateNode:addChild(bg)
		self.itemBgSize = bg:getContentSize()
		bg:setTag(1)
		local node = CCNode:create()
		plateNode:addChild(node)
		node:setTag(2)
	end

	--读取前台表 
    -- local xmlData = CCCommonUtilsForLua:getGroupByKey("hero_roulette")
    self.m_qingtongId = ""
    self.m_baiyinId = ""
    self.m_huangjinId = ""
  --   for k,v in pairs(xmlData) do
  --   	local tempData = {}
  --   	tempData.gold = v.gold
  --   	tempData.important = v.important

  --   	self.m_limitlevel = tonumber(v.minlevel)
		-- self.curRewardData = tempData
		-- self.curRewardItemData = string.split(v.item,";")
		-- self.curRewardNumData = string.split(v.item_num,";") 
		-- self.m_curWheelId = v.id
  --   	self.m_quality = string.split(v.quality,";")
  --   end
	local tempData = {}
	tempData.gold = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "gold")
	tempData.important = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "important")
	self.m_limitlevel = tonumber(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "minlevel"))
	self.curRewardData = tempData
	self.curRewardItemData = string.split(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "item"),";")
	self.curRewardNumData = string.split(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "item_num"),";") 
	self.m_quality = string.split(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "quality"),";")
	self.costItemId = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "cost_item_id")

	self.plateNum = maxPlateNum
	self:setPlateRotation(0)
	self.turnRoundDirection = 1
	self.needGold = 0
	self.ui.txt_rankTitle:setString(getLang("169846"))
    	
	self.m_deltTime = 0
    self.ui.m_clickBtn_Once:setEnabled(false)
    self.ui.m_clickBtn_serial:setEnabled(false)
    self.ui.node_speed_particle:setVisible(false)

	local PaticleEff = ParticleController:call("createParticle", "speedBtn")
    PaticleEff:setPosition(cc.p(0,0));
    self.ui.node_speed_particle:addChild(PaticleEff)

	self.ui.m_bigPNode:removeAllChildren(true)
    local PaticleEff = ParticleController:call("createParticle", "Upgradegift3_0")--1 紫色 2 蓝色 3金色 4 小
    PaticleEff:setPosition(cc.p(0,0));
    self.ui.m_bigPNode:addChild(PaticleEff);
    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift3_1")
    PaticleEff2:setPosition(cc.p(0,0));
    self.ui.m_bigPNode:addChild(PaticleEff2);

	self.ui.m_oneCostItemSp:setSpriteFrame(CCLoadSprite:call("loadResource", self:getItemIcon()))
	self.ui.m_tenCostItemSp:setSpriteFrame(CCLoadSprite:call("loadResource", self:getItemIcon()))
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_oneCostItemSp, 40, true)
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_tenCostItemSp, 40, true)

    --刷新盘子
	-- local cmd = HeroGetRotateInfoCmd.create(self.m_turnType)
	-- cmd:send()
end

function HeroGetRotateView:setPlateRotation(rotation)
	self.ui.m_turnCenterNode:setRotation(rotation)
	for i = 1, self.plateNum do
		self.plateNodeTbl[i]:setRotation(-rotation)
	end
	angle = rotation
end
function HeroGetRotateView:updatePlateTurn(dt  )
	self:setPlateRotation(self.ui.m_turnCenterNode:getRotation())
	local maxSpeed = oneCircleRadius * 2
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
			elseif self.turnDelayTime > 10 then
				-- 超时处理
				self:turnEnded()
				LuaController:flyHint("", "", getLang("E100168"))
			end
		end
		self.turnDelayTime = self.turnDelayTime + dt
	elseif self.plateState == PLATE_TURN_STEP_3 then
		-- 自己计算速度
		local curRotation = self.ui.m_turnCenterNode:getRotation()
		local distance = oneCircleDegree*2 - (curRotation - self.selectPlateAngle)*self.turnRoundDirection
		self.speed_offset = distance/2
		self.m_speed = distance
		self.plateState = PLATE_TURN_STEP_4
	elseif self.plateState == PLATE_TURN_STEP_4 then
		if self.m_speed > moveLimitSpeed then
			self.m_speed = self.m_speed - self.speed_offset * dt
		elseif self.m_speed > 0 then--action
			self.plateState = PLATE_TURN_STEP_END
		end
	elseif self.plateState == PLATE_TURN_STEP_END then--move func
		local rotation = self.ui.m_turnCenterNode:getRotation()
		rotation = rotation + self.m_speed * 3 * dt * self.turnRoundDirection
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

		local deltaMove = self.selectPlateAngle - self.ui.m_turnCenterNode:getRotation()
		if deltaMove < 0 then
			deltaMove = deltaMove + 360
		end
		local rotate = cc.RotateBy:create( math.abs(deltaMove)/moveLimitSpeed, deltaMove)
		local function turnEnded1()
			self:showPlateResult()
		end
		local fun2 = cc.CallFunc:create(turnEnded1)
		local action = cc.Sequence:create(rotate, fun2)
	    self.ui.m_turnCenterNode:runAction(action)
	    self.plateState = PLATE_TURN_STEP_MOVING
	else
		return
	end
	local rotation = self.ui.m_turnCenterNode:getRotation()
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

function HeroGetRotateView:update( dt )
	-- 0停止状态，1提速状态，2等待消息状态，3收尾状态
	if self.plateState > PLATE_TURN_STEP_0 then
		self:updatePlateTurn(dt)
	end

	-- 按照隔天刷新
	if self.normalFree <= 0 then -- 显示倒计时
	    local curTime = GlobalData:call("getTimeStamp")
		if self.tomorrowTime <= 0 then
		    self.tomorrowTime = GlobalDataCtr.getTomorrowTime()
		end
	    self.m_deltTime = (self.tomorrowTime - curTime)
		if self.m_deltTime and self.m_deltTime > 0 then
	    	self.ui.txt_timeCount1:setString(format_time(self.m_deltTime))
	    else
	    	self.normalFree = 1
		end
	else
		self.ui.txt_timeCount1:setString("")
	end
		
end
function HeroGetRotateView:showFinalParticle()
	self.m_finalParticleNode:removeAllChildren(true)
    if nil~= self.m_finalParticleNode then
        for i=1,6 do
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/Capacity_"..i)
            if nil ~= particle1 then
              	-- particle1:setScale(0.5)
                self.m_finalParticleNode:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function HeroGetRotateView:showRewardTip()
	self.m_retRewardTbl = {}
	local array = CCArray:create()
	if self.m_curResultDatas and #self.m_curResultDatas > 0 then
		for i,v in ipairs(self.m_curResultDatas) do
			--m_retRewardTbl
			if self.m_retRewardTbl[v.item] == nil then
				self.m_retRewardTbl[v.item] = v.num
			else
				self.m_retRewardTbl[v.item] = self.m_retRewardTbl[v.item] + v.num
			end
			local arrdic = CCDictionary:create()
	    	local value = CCDictionary:create()
	        value:setObject(CCString:create(tostring(v.item)), "id")
	        value:setObject(CCString:create(tostring(v.num)), "num")
			value:setObject(CCBool:create(true), "isGoldBox")
	    	for j,d in ipairs(string.split(self.curRewardData.important,";")) do
	    		if tonumber(self.curRewardItemData[tonumber(d)]) == tonumber(v.item) and 
	    		tonumber(self.curRewardNumData[tonumber(d)]) == tonumber(v.num) then -- 211618
	    			value:setObject(CCBool:create(true), "isImportant")
	    			break
	    		end
	    	end
		    arrdic:setObject(CCString:create("7"), "type")
		    value = tolua.cast(value, "cc.Ref")
		    arrdic:setObject(value, "value")
		    arrdic = tolua.cast(arrdic, "cc.Ref")
		    array:addObject(arrdic)
		end
	    local dic1 = CCDictionary:create()
	    dic1:setObject(array, "1")
	    dic1:setObject(CCBool:create(true), "2")
	    PortActController:comFunc("flyReward",dic1)
	end

	if self.m_retRewardTbl then
		local arrayRet = CCArray:create()
		for k,v in pairs(self.m_retRewardTbl) do
		    local valueRet = CCDictionary:create()
	        valueRet:setObject(CCString:create(tostring(k)), "itemId")
	    	local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(k))
	    	if tinfo then
	    		local uuid = tinfo:getProperty("uuid")
	    		valueRet:setObject(CCString:create(tostring(uuid)), "uuid")
	    		local cnt = tinfo:call("getCNT") + tonumber(v)
	    		valueRet:setObject(CCString:create(tostring(cnt)), "count")
	    	end
	        arrayRet:addObject(valueRet)
		end
	    local dic1 = CCDictionary:create()
	    dic1:setObject(arrayRet,"goods")
	    GCMRewardController:call("retReward", dic1)   
	end
end

function HeroGetRotateView:showPlateResult()
	for k,v in pairs(self.m_curResultDatas) do
		if tonumber(self.curRewardData.important) == tonumber(v.id) then
			break
		end
	end
	self:setPlateRotation(self.selectPlateAngle)

	self:showRewardTip()

	local delay1 = cc.DelayTime:create(0.5)
	local function turnEnded()
		self:turnEnded()
	end
	local fun2 = cc.CallFunc:create(turnEnded)
	local action = cc.Sequence:create(delay1, fun2)
    self.actionNode:runAction(action)
    self.plateState = PLATE_TURN_STEP_0
    waittime = 0
    self.getResult = false
end

function HeroGetRotateView:turnEnded( )
	self:setPlateRotation(0)
	self.plateState = PLATE_TURN_STEP_0
	self:changePlateData()
end
function HeroGetRotateView:startPanelRun(curWheelNum)
	if self.plateState == PLATE_TURN_STEP_0 then
		self.getResult = false
	 	-- 方案三，自己计算速度
	  	self.plateState = PLATE_TURN_STEP_1
	  	self.m_speed = 0
	  	self.ui.m_clickBtn_Once:setEnabled(false)
	  	self.ui.m_clickBtn_serial:setEnabled(false)
		-- local cmd = HeroGetRotateUseItemCmd.create(tostring(self.m_curWheelId),tonumber(curWheelNum), self.m_turnType)
		-- cmd:send()
		return true
	end
end

function HeroGetRotateView:onCheckTouchAngle(x, y)
	if self.touchDirection == -1 then
		if cc.pDistanceSQ(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 900 then
			-- 滑动长度超过30，开始判断方向
			local beganPos = self.ui.m_turnNode:getParent():convertToNodeSpace(cc.p(self.touch_x, self.touch_y))
			local pos = self.ui.m_turnNode:getParent():convertToNodeSpace(cc.p(x,y))
   			local contentSize = self.ui.m_turnNode:getContentSize()
   			local scale = self.ui.m_turnNode:getScale()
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

function HeroGetRotateView:refreshPlateData( ref )
	if ref == nil then
		return
	end
	local tbl = dictToLuaTable(ref)
	
	if tbl.isTheSameDate then
		self.normalFree = tonumber(tbl.isTheSameDate)
	end
	if not self.m_show_list and tbl.show_list then
		self.m_show_list = tbl.show_list
	end
	if not self.m_self_show_list and tbl.self_show_list then
		self.m_self_show_list = tbl.self_show_list
	end

	self:addFlyHint()
	self:changePlateData()
end

function HeroGetRotateView:onEnter()
	UIComponent:call("showPopupView", 4)
	--MyPrint("HeroGetRotateView:onEnter")

	self.normalFree = 0
	self.tomorrowTime = 0
	self.m_entryId = self.actionNode:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)


	local function onGetWheelInfoBack(ref)
		self:refreshPlateData(ref)
	end
    local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onGetWheelInfoBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "generaltrun_openui")

	local function onGetWheelResultBack(ref)
		self:refreshRewardData(ref)
	end
	local handler1 = t:registerHandler(onGetWheelResultBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "generaltrun_openwheel")

	self = tolua.cast(self, "PopupBaseView")
	local name = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_curWheelId, "name")
	self:setTitleName(getLang(name))
end

function HeroGetRotateView:onExit()
	cc.UserDefault:getInstance():setBoolForKey("HEROGETROTATE_ISQUICK", false)
	if self.m_entryId ~= nil then
		self.actionNode:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "generaltrun_openui")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "generaltrun_openwheel")
end

function HeroGetRotateView:onTouchBegan(x, y)
	-- touchType 1 为跳过按钮, 2圆盘滑动, -1 为无效操作, 3,点击物品进行显示
	self.touchType = 0
	-- self.touchPos = cc.p(x,y)
	self.touch_x = x
	self.touch_y = y
	self.touchDirection = -1  	-- 拖动方向值， 1横向， 2纵向
	if self.plateState ~= PLATE_TURN_STEP_0  and touchInside(self.m_clickBtn_Quick, x, y) then
		self.touchType = 1
		return true
	elseif touchInside(self.ui.m_turnNode, x, y) then
		if self.plateState > 0 then
			return false
		end

		for i = 1, maxPlateNum do
			local plateNode = self.plateNodeTbl[i]:getChildByTag(1)
			if touchInside(plateNode, x, y) then
				self.touchType = 3
				local descNode = self.descNode
				descNode:setVisible(true)
				descNode:setPosition(self.descNodeHightPos)
				local data = clone(self.curRewardItemData[i])
				local name = CCCommonUtilsForLua:getPropById(tostring(data), "name")
				local content = CCCommonUtilsForLua:getPropById(tostring(data), "description")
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
	end
	return true
end

function HeroGetRotateView:onTouchMoved(x, y)
	if self.touchType == 1 then
		
	elseif self.touchType == 2 then
		self:onCheckTouchAngle(x, y)
	elseif self.touchType == 3 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.touchType = 2
			local descNode = self.descNode
			descNode:setVisible(false)
		end
	end
end

function HeroGetRotateView:onTouchEnded(x, y)
	if self.touchType == 1 then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) <= 30 then
			self:onClickBtn_Quick()
		end
	elseif self.touchType == 2 then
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
		end

	elseif self.touchType == 3 or self.touchType == 4 then
		local descNode = self.descNode
		descNode:setVisible(false)
	end
end

function HeroGetRotateView:onClickBtn_Once(  )
	local mlv = FunBuildController:call("getMainCityLv")
	if self.m_limitlevel <= tonumber(mlv) then
		if self.normalFree >= 1 then
			self.needGold = 0
		else
			self.needGold = tonumber(self.curRewardData.gold)
		end
		self:startPanelRun(1)
	else
		LuaController:flyHint("", "", getLang("103954",self.m_limitlevel))
	end
end
function HeroGetRotateView:onClickBtn_Serial(  )
	local mlv = FunBuildController:call("getMainCityLv")
	if self.m_limitlevel <= tonumber(mlv) then
		local _needGold = 0
		if self.normalFree >= 1 then
			_needGold = tonumber(self.curRewardData.gold) * 9
		else
			_needGold = tonumber(self.curRewardData.gold) * 10
		end
		local function callback()
			self.needGold = _needGold
			self:startPanelRun(10)
		end
		local func = cc.CallFunc:create(callback)
		if self:isUsingGold() then
			local buttonName = self.ui.txt_clickTen:getString()
			local content = getLang("4249164", buttonName)
			local gold = _needGold
			local tipsTag = "HeroGetRotateView:onClickBtn_Serial1"
			YesNoDialog:call("showButtonAndGoldExtra", content, func, buttonName, gold, "", tipsTag)
		else
			callback()
		end
	else
		LuaController:flyHint("", "", getLang("103954",self.m_limitlevel))
	end
end
function HeroGetRotateView:onClickQuick(  )
	if self.ui.node_speed_particle:isVisible() then
		self.ui.node_speed_particle:setVisible(false)
		cc.UserDefault:getInstance():setBoolForKey("HEROGETROTATE_ISQUICK", false)
	else
		self.ui.node_speed_particle:setVisible(true)
		cc.UserDefault:getInstance():setBoolForKey("HEROGETROTATE_ISQUICK", true)
	end

	if self.getResult then
		self.ui.m_turnCenterNode:stopAllActions()
		self:showPlateResult()
	end
end

function HeroGetRotateView:addFlyHint( )
	-- 169847    人品爆发！恭喜{0}在英雄转盘中获得了{1}！
	if not self.show_list then
		return
	end
	local posX = self.ui.node_flySystem:getContentSize().width
	local nodesize = self.ui.node_flySystem:getContentSize()
	self.contentNode = cc.Node:create()
    self.clipNode = CCClipNode:call("create",nodesize.width, nodesize.height)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0.5))
    self.clipNode:setPosition(cc.p(0, 0))
    self.clipNode:addChild(self.contentNode)
	self.ui.node_flySystem:addChild(self.clipNode)

	for k,v in pairs(self.show_list) do
		local goodsName = getLang(CCCommonUtilsForLua:getPropById(tostring(v.itemid) , "name"))
		local text = getLang("101002" , v.name , goodsName)
		local noticeLabel = cc.Label:createWithSystemFont(text, "Helvetica", 20, cc.size(0.0,0))
		noticeLabel:setPosition(cc.p(posX, 30))
		posX = posX + noticeLabel:getContentSize().width + 100
		noticeLabel:setAnchorPoint(cc.p(0, 0.5))
	    self.contentNode:addChild(noticeLabel)
    end
	local moveBy1 = cc.MoveBy:create(#self.show_list * 9, ccp(-posX, 0))
	local function callback() self:replaceNotice() end
	local funcall = cc.CallFunc:create(callback)
	local seq = cc.Sequence:create(moveBy1, funcall)
	local action = cc.RepeatForever:create(seq)
    self.contentNode:runAction(action)
	self.clipNode:setZOrder(999)
	self.contentNode:setZOrder(999)
	self:replaceNotice()
end

function HeroGetRotateView:replaceNotice()
	self.contentNode:setPositionX(0.0)
end

function HeroGetRotateView:onClickRateInfo()
	local view = Drequire("game.hero.NewUI.HeroGetRotateRateView"):create(self.m_curWheelId)
	PopupViewController:addPopupView(view)
end

function HeroGetRotateView:getItemIcon()
	if self.costItemId and self.costItemId ~= "" and tonumber(self.costItemId) then
		return CCCommonUtilsForLua:call("getIcon", tostring(self.costItemId))
	else
		return "ui_gold.png"
	end
end

function HeroGetRotateView:getItemCount()
	if self.costItemId and self.costItemId ~= "" and tonumber(self.costItemId) then
		local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.costItemId))
		if tinfo then
			return tonumber(tinfo:call("getCNT")) or 0
		end
	else
		return GlobalData:call("getPlayerInfo"):getProperty("gold")
	end
	return 0
end

function HeroGetRotateView:isUsingGold()
	if self.costItemId and self.costItemId ~= "" and tonumber(self.costItemId) then
		return false
	else
		return true
	end
end

return HeroGetRotateView







