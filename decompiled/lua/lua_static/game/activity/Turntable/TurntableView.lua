--[[ 
	战损玩家促活活动
	2019.4.1	Awen
 ]]
local TurntableView = class("TurntableView",
    function()
        return PopupBaseView:create()
    end)
TurntableView.__index = TurntableView

local MAX_ITEM_NUM = 12		--最多道具数量
local PI = 3.1415926
local CIRCLE_DEGREE = 360	--圆一周角度
local CIRCLE_RADIUS = 260	--圆半径

local angle = 0

local PLATE_TURN_STEP_0 = 0
local PLATE_TURN_STEP_1 = 1
local PLATE_TURN_STEP_2 = 2
local PLATE_TURN_STEP_3 = 3
local PLATE_TURN_STEP_4 = 4
local PLATE_TURN_STEP_END = 5
local PLATE_TURN_STEP_MOVING = 6
local moveLimitSpeed = 100

local TurntableController = require('game.activity.Turntable.TurntableController')

function TurntableView.create(turntableId)
	local view = TurntableView.new()
	Drequire("game.activity.Turntable.TurntableView_ui"):create(view, 1)
	if view:initView(turntableId) == false then
		return nil
	end
  	return view
end

function TurntableView:initView(turntableId)
	Dprint("TurntableView:initView", turntableId)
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

	-- 提示框
	self.v_nodeTip = callItSelfCallFunc(CommonItemDescNode, "create", "", "", false)
	self.ui.m_turnBaseNode:addChild(self.v_nodeTip)
	self.v_nodeTip:setVisible(false)

	self:initTurntable(turntableId)

	self.v_turntableState = PLATE_TURN_STEP_0
	self.turn_direction = 1
	self:setPlateRotation(0)

	self.ui.m_labelDrawTitle:setVisible(false)
	self.ui.m_btnRecord:setEnabled(false)

	-- 请求数据
	TurntableController.getInstance():reqInfo()
	return true
end

-- 初始化转盘
function TurntableView:initTurntable(turntableId)
	-- 转盘奖励数据
	self.v_itemData = {}
	local _tableData = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", turntableId, "item")
	self.v_itemData.id = string.split(_tableData,";")
	_tableData = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", turntableId, "item_num")
	self.v_itemData.num = string.split(_tableData,";")
	_tableData = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", turntableId, "quality")
	self.v_itemData.color = string.split(_tableData, ";")
	_tableData = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", turntableId, "important")
	self.v_itemData.important = string.split(_tableData, ";")
	
	self.v_itemCount = math.min(MAX_ITEM_NUM, #self.v_itemData.id)

	-- 初始化盘子上的控件
	self.v_nodeItems = {}
	local angle = CIRCLE_DEGREE / self.v_itemCount
	for i = 1, self.v_itemCount do
		local _nodeItem = CCNode:create()
		self.v_nodeItems[i] = _nodeItem
		self.ui.m_nodePlate:addChild(self.v_nodeItems[i])
		local _iconBg = CCLoadSprite:createSprite("TreasureBoxItemBg.png")
		_iconBg:setTag(1)
		_nodeItem:addChild(_iconBg)
		self.itemBgSize = _iconBg:getContentSize()

		local _iconNode = CCNode:create()
		_iconNode:setTag(2)
		_nodeItem:addChild(_iconNode)


		local angle1 = angle * (self.v_itemCount - i + 1) * PI / 180
		local x = math.sin(angle1) * CIRCLE_RADIUS
		local y = math.cos(angle1) * CIRCLE_RADIUS
		local _node = self.v_nodeItems[i]
		_node:setPosition(ccp(x, y))

		local _colorId = math.min(math.max((tonumber(self.v_itemData.color[i]) - 1) , 0) , 5)
		local _colorBg = CCLoadSprite:createSprite("color_c_".._colorId..".png")
		if _colorBg then
			_iconNode:addChild(_colorBg)
			_colorBg:setScale(1.08)
		end

		CCCommonUtilsForLua:createGoodsIcon(tonumber(self.v_itemData.id[i]), _iconNode, CCSize(120, 120) )
		_iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)

		local _numBg = CCLoadSprite:createSprite("frame_02png.png")
		_iconNode:addChild(_numBg)
		_numBg:setPosition(0, -self.itemBgSize.height * 0.3)
		_numBg:setScale(0.7)
		_numBg:setOpacity(155)
		local _numTxt = cc.Label:createWithSystemFont(self.v_itemData.num[i], "Helvetica", 24, cc.size(0.0,0))
		_iconNode:addChild(_numTxt)
		_numTxt:setColor(cc.c3b(167, 127, 55))
		_numTxt:setPosition(0, -self.itemBgSize.height * 0.3)

		for a,v in pairs(self.v_itemData.important) do
			if i == tonumber(v) then
				local _nodeParticle = cc.Node:create()
				local _particle1 = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
				_particle1:setPosition(cc.p(0,0))
				_nodeParticle:addChild(_particle1)
				
				local _particle2 = ParticleController:call("createParticle", "Upgradegift4_1")
				_particle2:setPosition(cc.p(0,0))
				_nodeParticle:addChild(_particle2)

				_iconNode:addChild(_nodeParticle)
				break
			end
		end
	end
end

-- 设置基础数据
function TurntableView:setInfoData( dict )
	if dict == nil then
		return
	end
	local _data = dictToLuaTable(dict)
	-- dump(_data, "TurntableView:setInfoData")

	self.v_endTime = (tonumber(_data.draw_info.end_time) or 0) / 1000
	self.v_todayCount = tonumber(_data.draw_info.draw_remain) or 0
	self.v_tomorrowCount = tonumber(_data.draw_info.draw_next) or 0
	self.v_reviveTotal = tonumber(_data.total_dead) or 0	-- 可恢复的数量
	self.v_reviveCount = tonumber(_data.revive_count) or 0
	self.v_reviveRate = tonumber(_data.recover_rate) or 0	-- 已恢复的比例
	self.v_recordList = _data.logs

	if _data.noRefresh then
		return
	end
	self:refresh()
end

-- 设置抽奖结果数据
function TurntableView:setDrawData(dict)
	if dict == nil then
		return
	end
	local _data = dictToLuaTable(dict)
	-- dump(_data, "TurntableView:setDrawData")

	self.v_rewardItemId = _data.id
	for i,v in ipairs(self.v_itemData.id) do
		Dprint("TurntableView:setDrawData", self.v_rewardItemId, v)
		if v == self.v_rewardItemId then
			self.v_darwResult = true
			self.selectPlateAngle = (i - 1) * CIRCLE_DEGREE / self.v_itemCount
			self.v_rewardColor = self.v_itemData.color[i]
			self.v_rewardRate = self.v_itemData.num[i]
			break
		end
	end

	if _data.recover_info then
		-- 更新部队
		if _data.recover_info.soldiers then
			local armyCtl = ArmyController:call('getInstance')
			dump(_data.recover_info.soldiers, "TurntableView:setDrawData soldiers")
			armyCtl:call('refreshArmyFreeNumByArray', luaToArray(_data.recover_info.soldiers))
		end

		-- 更新医院
		if _data.recover_info.hospital then
			local treatList = GlobalData:call("shared"):getProperty("treatList")
			dump(_data.recover_info.hospital, "TurntableView:setDrawData hospital")
	
			for k,v in pairs(_data.recover_info.hospital) do
				local treatInfo = treatList[v.id]
				if treatInfo then treatInfo:setProperty("dead", tonumber(v.dead) or 0) end
			end
		end
	end

	local _refresh = dict:objectForKey("refresh")
	_refresh:setObject(CCBool:create(true), "noRefresh")
	self:setInfoData(_refresh)
end

-- 
function TurntableView:update(dt)
	-- 更新倒计时
	if self.v_endTime then
		local _time = self.v_endTime - getTimeStamp()
		if _time >= 0 then
			self.ui.m_labelTime:setString(format_time(_time))
		end
	end

	-- 0停止状态，1提速状态，2等待消息状态，3收尾状态
	if self.v_turntableState > PLATE_TURN_STEP_0 then
		self:setPlateRotation(self.ui.m_nodePlate:getRotation())
		local maxSpeed = CIRCLE_RADIUS * 2
		if self.v_turntableState == PLATE_TURN_STEP_1 then
			if self.v_speed < maxSpeed then
				self.v_speed = self.v_speed + dt * maxSpeed
			else
				self.v_speed = maxSpeed
				self.v_turntableState = PLATE_TURN_STEP_2
				self.turnDelayTime = 0
			end
	
		elseif self.v_turntableState == PLATE_TURN_STEP_2 then
			if self.turnDelayTime > 1 then
				if self.v_darwResult then
					self.v_turntableState = PLATE_TURN_STEP_3
				elseif self.turnDelayTime > 10 then
					self:turnEnded()
					LuaController:flyHint("", "", getLang("E100168"))	--E100168=网络超时，请稍后尝试
				end
			end
			self.turnDelayTime = self.turnDelayTime + dt
		elseif self.v_turntableState == PLATE_TURN_STEP_3 then
			-- 自己计算速度
			local curRotation = self.ui.m_nodePlate:getRotation()
			local distance = CIRCLE_DEGREE*2 - (curRotation - self.selectPlateAngle)*self.turn_direction
			self.speed_offset = distance/2
			self.v_speed = distance
			self.v_turntableState = PLATE_TURN_STEP_4
		elseif self.v_turntableState == PLATE_TURN_STEP_4 then
			if self.v_speed > moveLimitSpeed then
				self.v_speed = self.v_speed - self.speed_offset * dt
			elseif self.v_speed > 0 then--action
				self.v_turntableState = PLATE_TURN_STEP_END
			end
		elseif self.v_turntableState == PLATE_TURN_STEP_END then--move func
			local rotation = self.ui.m_nodePlate:getRotation()
			rotation = rotation + self.v_speed * 3 * dt * self.turn_direction
			if rotation > CIRCLE_DEGREE then
				while (rotation > CIRCLE_DEGREE) do
					rotation = rotation - CIRCLE_DEGREE
				end
			elseif rotation < CIRCLE_DEGREE then
				while (rotation < 0) do
					rotation = rotation + CIRCLE_DEGREE
				end
			end
			self:setPlateRotation(rotation)
	
			local deltaMove = self.selectPlateAngle - self.ui.m_nodePlate:getRotation()
			if deltaMove < 0 then
				deltaMove = deltaMove + 360
			end
			local rotate = cc.RotateBy:create( math.abs(deltaMove)/moveLimitSpeed, deltaMove)
			local fun1 = cc.CallFunc:create(function()
				self:setPlateRotation(self.selectPlateAngle)
			end)
			local delay = cc.DelayTime:create(1)
			local fun2 = cc.CallFunc:create(function()
				self:showResult()
			end)
			local action = cc.Sequence:create(rotate, fun1, delay, fun2)
			self.ui.m_nodePlate:runAction(action)
			self.v_turntableState = PLATE_TURN_STEP_MOVING
		else
			return
		end

		local rotation = self.ui.m_nodePlate:getRotation()
		rotation = rotation + self.v_speed * dt * self.turn_direction
		if rotation > CIRCLE_DEGREE then
			while (rotation > CIRCLE_DEGREE) do
				rotation = rotation - CIRCLE_DEGREE
			end
		elseif rotation < CIRCLE_DEGREE then
			while (rotation < 0) do
				rotation = rotation + CIRCLE_DEGREE
			end
		end
		self:setPlateRotation(rotation)
	end	
end

-- 显示结果
function TurntableView:showResult()
	Dprint("TurntableView:showResult")
	self.v_darwResult = false
	self.v_turntableState = PLATE_TURN_STEP_0
	self:refresh()
	
	local _index = string.find(self.v_rewardRate, "%%")
	local _rateStr = self.v_rewardRate
	if _index then
		_rateStr = string.sub(self.v_rewardRate, 1, _index-1)
	end
	local _rate = tonumber(_rateStr) or 0
	local _reviveNum = math.floor(self.v_reviveTotal * _rate / 100)
	Dprint("TurntableView:showResult", _index, _rateStr, _rate, _reviveNum)

	local view = Drequire("game.activity.Turntable.TurntableResultView").create(self.v_rewardItemId, self.v_rewardColor, _reviveNum)
    PopupViewController:addPopupView(view)
end

-- 结束抽奖
function TurntableView:turnEnded( )
	self.v_darwResult = false
	self.v_turntableState = PLATE_TURN_STEP_0
	self:refresh()
end

-- 刷新数据
function TurntableView:refresh( )
	self.ui.m_labelDrawTitle:setVisible(true)

	-- 560029=可恢复最大士兵:{0}
	self.ui.m_labelTotal:setString(getLang("560029", CC_CMDITOA(self.v_reviveTotal)))
	-- 560030=已恢复士兵:{0}
	self.ui.m_labelRevive:setString(getLang("560030", CC_CMDITOA(math.floor(self.v_reviveRate * self.v_reviveTotal / 100))))

	self.ui.m_nodeRemain:removeAllChildren()
	local _todayCount = tonumber(self.v_todayCount) or 0
	if _todayCount > 0 then
		-- 今日剩余次数
		local _luckText = getLang("560005", _todayCount)	--560005=今日可抽:{0}次
		self.ui.m_labelRemain:setString(_luckText)
		_luckText = "<s 20><c ECDCAAff>"..getLang("560005", "<c 00ff00ff>".._todayCount.."<c ECDCAAff>")
		local _labelLuck = IFHyperlinkText:call("create", _luckText, cc.size(self.ui.m_labelRemain:getContentSize().width, 0), false, false)
		_labelLuck:setAnchorPoint(cc.p(0.5, 1))
		_labelLuck:setPosition(cc.p(0, 0))
		self.ui.m_nodeRemain:addChild(_labelLuck)
	else
		self.ui.m_labelDrawTitle:setAnchorPoint(cc.p(0.5, 0.5))
		if self.v_tomorrowCount > 0 then
			self.ui.m_labelDrawTitle:setString(getLang("560003", self.v_tomorrowCount))
		else
			self.ui.m_labelDrawTitle:setString(getLang("560011"))	--560011=次数已抽完
		end
	end
	
	-- 设置抽奖按钮状态
	self.ui.m_btnDraw:setEnabled(_todayCount > 0)

	if self.v_recordList then
		for k,v in pairs(self.v_recordList) do
			for i=1,self.v_itemCount do
				if v.item_id == self.v_itemData.id[i] then
					self.v_recordList[k].color = self.v_itemData.color[i]
					break
				end
			end
		end
		self.ui.m_btnRecord:setEnabled(#self.v_recordList > 0)
	end
end

function TurntableView:onEnter()
	registerScriptObserver(self, self.setInfoData, "TurntableView:setInfoData")
	registerScriptObserver(self, self.setDrawData, "TurntableView:setDrawData")
	self.m_scheduleUpdate = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
end

function TurntableView:onExit()
	if self.m_scheduleUpdate then
		self:getScheduler():unscheduleScriptEntry(self.m_scheduleUpdate)
	end	
    unregisterScriptObserver(self, "TurntableView:setInfoData")
    unregisterScriptObserver(self, "TurntableView:setDrawData")
end

-- 点击抽奖
function TurntableView:onClickBtnDraw( )
	Dprint("TurntableView:onClickBtnDraw")
	local _todayCount = tonumber(self.v_todayCount) or 0
	if _todayCount > 0 and self.v_turntableState == PLATE_TURN_STEP_0 then
		self.v_darwResult = false
	  	self.v_turntableState = PLATE_TURN_STEP_1
	  	self.v_speed = 0
		self.ui.m_btnDraw:setEnabled(false)
		  
		TurntableController.getInstance():reqDraw()
	end
end

-- 点击信息
function TurntableView:onClickBtnInfo( )
	Dprint("TurntableView:onClickBtnInfo")
	local params = {}
    params.title = getLang("138082")    --138082=规则说明
    params.info = getLang("560010") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

-- 点击增益记录
function TurntableView:onClickBtnRecord()
    local view = Drequire("game.activity.Turntable.TurntableRecordView").create(self.v_recordList)
	PopupViewController:addPopupView(view)	
end

-- 点击关闭
function TurntableView:onClickBtnClose( )
	local _targetNode = UiCompoentControoller.getGuideNodeByKey("LUA_UI_activityPanel")
    if _targetNode and _targetNode:isVisible() then
        local _targetPos = cc.p(_targetNode:getPosition())
        CCDirector:sharedDirector():convertToGL(_targetPos)
        local _targetPos2 = _targetNode:getParent():convertToWorldSpace(_targetPos);
        local _targetPos3 = self.ui.m_nodeRoot:getParent():convertToNodeSpace(_targetPos2)

		local _dealt = 0.5
        local _scale0 = cc.ScaleTo:create(_dealt, 0.5)
		
        local _move = cc.MoveTo:create(_dealt, _targetPos3)
        local _scale1 = cc.ScaleTo:create(_dealt, 0.15)
		local _spawn1 = cc.Spawn:create(_scale1, _move)

        local _callback = cc.CallFunc:create(function()
            PopupViewController:call('removePopupView', self)
        end)
        self.ui.m_nodeRoot:runAction(cc.Sequence:create(cc.EaseSineIn:create(_scale0), cc.EaseSineIn:create(_spawn1), _callback))
    else
        PopupViewController:call('removePopupView', self)
	end
end

function TurntableView:onTouchBegan(x, y)
	self.touch_x = x
	self.touch_y = y
	self.touch_type = 0	--1:旋转转盘	2:点击奖励道具
	self.touch_direction = -1  	-- 拖动方向值， 1横向， 2纵向
	if touchInside(self.ui.m_nodeTurn, x, y) and self.v_turntableState == PLATE_TURN_STEP_0 then
		for i = 1, self.v_itemCount do
			if touchInside(self.v_nodeItems[i]:getChildByTag(1), x, y) then
				self.touch_type = 2
				self.v_nodeTip:setVisible(true)
				local tInfo= ToolController:call("getToolInfoByIdForLua", tonumber(self.v_itemData.id[i]))
				local name = tInfo:call("getName")
				local content = tInfo:getProperty("des")
				callItSelfCallFunc(self.v_nodeTip, "setItemNameAndContent", name, getLang(content))

				self.touch_began = os.time()
				self.touch_angle = angle
				return true
			end
		end
		self.turn_direction = 1   -- 转动方向
		self.touch_type = 1
		self.touch_began = os.time()
		self.touch_angle = angle
		return true
	end
	return true
end

function TurntableView:onTouchMoved(x, y)
	if self.touch_type == 1 then
		if self.touch_direction == -1 then
			if cc.pDistanceSQ(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 900 then
				-- 滑动长度超过30，开始判断方向
				local beganPos = self.ui.m_nodeTurn:getParent():convertToNodeSpace(cc.p(self.touch_x, self.touch_y))
				local pos = self.ui.m_nodeTurn:getParent():convertToNodeSpace(cc.p(x,y))
				local contentSize = self.ui.m_nodeTurn:getContentSize()
				local scale = self.ui.m_nodeTurn:getScale()
				local halfWidth = contentSize.width * scale * 0.5
				local halfHeight = contentSize.height * scale * 0.5
	
				local offsetX = pos.x - beganPos.x 
				local offsetY = pos.y - beganPos.y
				if math.abs(offsetX) > math.abs(offsetY) then
					self.touch_direction = 1
					-- 横向移动, 根据y值判断方向
					if beganPos.y > halfHeight then
						self.turn_direction = 1
					else
						self.turn_direction = -1
					end
				else
					-- 纵向移动, 根据x值判断方向
					self.touch_direction = 2
					if beganPos.x < halfWidth then
						self.turn_direction = 1
					else
						self.turn_direction = -1
					end
				end
			end
		else
			local offset
			if self.touch_direction == 1 then
				offset = x - self.touch_x
			else
				offset = y - self.touch_y
			end
			local new_angle = (offset * 270 / 640) * self.turn_direction
	
			angle = self.touch_angle + new_angle
			self:setPlateRotation(angle)
		end
	end
end

function TurntableView:onTouchEnded(x, y)
	if (not touchInside(self.ui.m_bg, x, y)) and (not touchInside(self.ui.m_bg, self.touch_x, self.touch_y)) then
		self:onClickBtnClose()
		return
	end

	if self.touch_type == 1 then
		if touchInside(self.ui.m_nodeTurn, x, y) then
			if self.touch_direction <= 0 then
				return
			end
			if (os.time() - self.touch_began) >= 1 then
				return
			end

			local offset
			if self.touch_direction == 1 then
				offset = x - self.touch_x
			else
				offset = y - self.touch_y
			end
			if math.abs(offset) >= 250 then
				if offset < 0 then
					self.turn_direction = 0 - self.turn_direction
				end
			end
		end	
	else
		self.v_nodeTip:setVisible(false)
	end
end

function TurntableView:setPlateRotation(rotation)
	self.ui.m_nodePlate:setRotation(rotation)
	for i = 1, self.v_itemCount do
		self.v_nodeItems[i]:setRotation(-rotation)
	end
	angle = rotation
end

return TurntableView