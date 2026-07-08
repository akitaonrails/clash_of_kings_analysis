--[[ 
    军团降临限时活动-活动页
	2019.1.11	Awen
 ]]
 local TrainingTroopsActiveLayer = class("TrainingTroopsActiveLayer",
	function() 
		return cc.Layer:create()
	end
)

local TrainingTroopsCtl = require('game.Training.troops.TrainingTroopsController').getInstance()

function TrainingTroopsActiveLayer.create()
	local view = TrainingTroopsActiveLayer.new()
	Drequire("game.Training.troops.TrainingTroopsActiveLayer_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function TrainingTroopsActiveLayer:initView()
	Dprint("TrainingTroopsActiveLayer:initView")
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
	
	self.ui.m_nodeHead:removeAllChildren()
	self.ui.m_nodeHead:addChild(headIcon)

	if playerInfo:call("isUseCustomPic") then
		local headImgNode = HFHeadImgNode:call("create")
		headImgNode:call("initHeadImgUrl2", self.ui.m_nodeHead, playerInfo:call("getCustomPicUrl"), 1, 100, true, cc.p(0, 0))
	end

	local _touchLayer = cc.Layer:create()
	self:addChild(_touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	_touchLayer:registerScriptTouchHandler(touchHandle)
	_touchLayer:setTouchEnabled(true)
	_touchLayer:setSwallowsTouches(false)


	self:updateUI()
	return true
end

-- 更新UI
function TrainingTroopsActiveLayer:updateUI()
	self.ui.m_labelCurOver:setVisible(false)
	self.ui.m_labelTotalOver:setVisible(false)
	local _data = TrainingTroopsCtl:getInfo()
	if _data then
		self:updateTime( )
		-- 全服排名 	
		local _globalRank = tonumber(_data.myGlobalRankNum) or 0
		if _globalRank == 0 then
			self.ui.m_rankGlobal:setString(getLang("138014"))	--182079=全服排名	138014=当前没有排名		
		else
			self.ui.m_rankGlobal:setString(getLang("182079")..": ".. TrainingTroopsCtl:getFormatNum(_data.myGlobalRankNum))		--182079=全服排名
		end
		-- 本服排名 
		local _localRank = tonumber(_data.myLocalRankNum) or 0
		if _localRank == 0 then
			self.ui.m_rankLocal:setString(getLang("138014"))	--182080=本服排名	138014=当前没有排名	
		else		
			self.ui.m_rankLocal:setString(getLang("182080")..": ".. TrainingTroopsCtl:getFormatNum(_data.myLocalRankNum))			--182080=本服排名
		end
		-- 本期总战力值
		local _totalScore = TrainingTroopsCtl:getFormatNum(_data.allArmyScore.process_num)
		self.ui.m_valuePower:setString(_totalScore)
		self.ui.m_scoreTotal:setString(getLang("182083")..': '.._totalScore)	--182083=本期训练部队获得总积分
	
		-- 
		local _armyName = ''
		if _data.singleArmyScore.achieveType=='1' then _armyName = getLang("182085")		--182085=步兵
		elseif _data.singleArmyScore.achieveType=='2' then _armyName = getLang("182086")	--182086=骑兵
		elseif _data.singleArmyScore.achieveType=='3' then _armyName = getLang("182087")	--182087=弓兵
		elseif _data.singleArmyScore.achieveType=='4' then _armyName = getLang("182088")	--182088=车兵
		end
		local _singleScore = TrainingTroopsCtl:getFormatNum(_data.singleArmyScore.process_num)
		self.ui.m_scoreCur:setString(getLang("182082", _armyName)..': '.._singleScore)		--182082=本期训练{0}获得积分
	
		-- 步兵
		self.ui.m_powerInfantry:setString(TrainingTroopsCtl:getFormatNum(_data.achieveType1))
		-- 骑兵
		self.ui.m_powerCavalry:setString(TrainingTroopsCtl:getFormatNum(_data.achieveType2))
		-- 弓兵
		self.ui.m_powerBowmen:setString(TrainingTroopsCtl:getFormatNum(_data.achieveType3))
		-- 车兵
		self.ui.m_powerVehicle:setString(TrainingTroopsCtl:getFormatNum(_data.achieveType4))

		if _data.isOver == '1' then	--进行中
			self.ui.m_remainTimeBg:setVisible(true)
			-- 当前奖励列表
			self.ui.m_nodeRewardCur:removeAllChildren()
			local _singleReward = TrainingTroopsCtl:getBoxData(_data.singleArmyScore)
			if _singleReward and #_singleReward > 0 then
				local _view = Drequire("game.CommonPopup.CommonProgressView").create(_singleReward, 600)
				if _view then
					self.ui.m_nodeRewardCur:addChild(_view)
				end
			end

			-- 全部奖励列表
			local _allReward = TrainingTroopsCtl:getBoxData(_data.allArmyScore)
			self.ui.m_nodeRewardTotal:removeAllChildren()
			if _allReward and #_allReward > 0 then
				local _view = Drequire("game.CommonPopup.CommonProgressView").create(_allReward, 600)
				if _view then
					self.ui.m_nodeRewardTotal:addChild(_view)
				end
			end
	
			-- 粒子	achieveType|int 积分类型  0,全兵种;1,步兵；2，骑兵；3，弓兵；4，车兵
			local _nodeEffect = self.ui['m_nodeEffect'.._data.singleArmyScore.achieveType]
			if _nodeEffect then
				_nodeEffect:removeAllChildren()
				local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
				local plistPath = rootPath.."skinparticle/"
				local tblParticle = {
					{"mofashu_mianfei1", 0, 23, 0.6, 1},	--上
					{"mofashu_mianfei1", 0,-23, 0.6, 1},	--下
					{"mofashu_mianfei2",-60, 0, 1,   0.6},	--左
					{"mofashu_mianfei2", 60, 0, 1,   0.6},	--右
				}
				for _,parInfo in pairs(tblParticle) do 
					if parInfo and #parInfo >= 3 then 
						local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[1])
						if particle then
							_nodeEffect:addChild(particle)
							particle:setContentSize(99999,99999)
							particle:setPosition(parInfo[2],parInfo[3])
							particle:setScaleX(parInfo[4])
							particle:setScaleY(parInfo[5])
						end
					end
				end
			end
		else
			self.ui.m_remainTimeBg:setVisible(false)
			self.ui.m_labelCurOver:setVisible(true)
			self.ui.m_labelTotalOver:setVisible(true)
		end
	end
end

function TrainingTroopsActiveLayer:updateTime(  )
	local _data = TrainingTroopsCtl:getInfo()
	if _data == nil or _data.isOver == '0' then
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
		return
	end
	if _data then
		local _stamp = GlobalData:call("getTimeStamp")
		-- 剩余时间
		local _endTime = tonumber(_data.allArmyScore.endTime) or 0
		local _time = _endTime/1000 - _stamp
		if _time >= 0 then
			local _totoalTime = format_time(_time)
			self.ui.m_labelRemainTime:setString(getLang("182078", _totoalTime))	--182078=剩余时间:{0}
			self.ui.m_remainTimeTotal:setString(getLang("182084", _totoalTime))	--182084=剩余领奖时间：{0}
		else
			if self.v_scheduleId then
				self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
			end
		end

		_endTime = tonumber(_data.singleArmyScore.endTime) or 0
		_time = _endTime/1000 - _stamp
		if _time >= 0 then
			local _curTime = format_time(_time)
			self.ui.m_remainTimeCur:setString(getLang("182084", _curTime))	--182084=剩余领奖时间：{0}
		end
	end
end

local FUN_BUILD_BARRACK1 = 423000	--兵营
local FUN_BUILD_BARRACK2 = 424000	--马厩
local FUN_BUILD_BARRACK3 = 425000	--靶场
local FUN_BUILD_BARRACK4 = 426000	--战车
-- 点击信息
function TrainingTroopsActiveLayer:onClickBtnInfo()
    local view = Drequire('game.Training.troops.TrainingTroopsInfoView').create()
	PopupViewController:addPopupView(view)
end

-- 点击日历
function TrainingTroopsActiveLayer:onClickBtnCalendar()
    local view = Drequire('game.Training.troops.TrainingTroopsDesView').create()
	PopupViewController:addPopupView(view)
end

-- 点击训练步兵
function TrainingTroopsActiveLayer:onClickTrainingInfantry(  )
	Dprint("TrainingTroopsActiveLayer:onClickTrainingInfantry")
	self:jumpToTarget(FUN_BUILD_BARRACK1)
end

-- 点击训练骑兵
function TrainingTroopsActiveLayer:onControlTrainingCavalry(  )
	Dprint("TrainingTroopsActiveLayer:onControlTrainingCavalry")
	self:jumpToTarget(FUN_BUILD_BARRACK2)
end

-- 点击训练弓兵
function TrainingTroopsActiveLayer:onControlTrainingBowmen(  )
	Dprint("TrainingTroopsActiveLayer:onControlTrainingBowmen")
	self:jumpToTarget(FUN_BUILD_BARRACK3)
end

-- 点击训练车兵
function TrainingTroopsActiveLayer:onControlTrainingVehicle(  )
	Dprint("TrainingTroopsActiveLayer:onControlTrainingVehicle")
	self:jumpToTarget(FUN_BUILD_BARRACK4)
end

-- 跳转到指定建筑
function TrainingTroopsActiveLayer:jumpToTarget( targetId )
	Dprint("TrainingTroopsActiveLayer:jumpToTarget", targetId)
	local currentSceneId = SceneController:call("getCurrentSceneId")
	if currentSceneId == SCENE_ID_MAIN then
		CCCommonUtilsForLua.jumpToTarget(1, targetId)
	else
		SceneController:call("gotoScene", SCENE_ID_MAIN)
	end
	PopupViewController:call("removeAllPopupView")
end

function TrainingTroopsActiveLayer:onEnter()
	registerScriptObserver(self, self.updateUI, 'TrainingTroopsActiveLayer:updateUI')
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
end

function TrainingTroopsActiveLayer:onExit()
	unregisterScriptObserver(self, 'TrainingTroopsActiveLayer:updateUI')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

function TrainingTroopsActiveLayer:onTouchBegan(x, y)
	return true
end

function TrainingTroopsActiveLayer:onTouchEnded(x, y)
end


return TrainingTroopsActiveLayer