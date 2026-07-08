-- @Author: yanwei
-- @Date: 2021-01-05 20:24:54
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-19 18:06:24
-- 成就cell
local AchievementTaskCell = class('AchievementTaskCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')
function AchievementTaskCell:create( ... )
	-- body
	local view = AchievementTaskCell.new()
	CCBLoadFile('Honor_AchievementTaskCell', view)
	if view:initView() then
		return view
	end
end

function AchievementTaskCell:initView()
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
	self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
	self.m_btnGet:setSwallowsTouches(false)
	self:addParticle()
    return true
end

function AchievementTaskCell:refreshCell(info, idx)
	-- body
	self.m_series = info
	self.m_idx = idx
	local series = info
	self.m_infos = self.control:getInfos()
	self.m_info = self.m_infos[series]
	info = self.m_info
	if info then
		--name
		local showOrder = info:getProperty("showOrder")
		local base = 137053 + showOrder
		if (showOrder >= 16) then
			base = 137070 + showOrder - 16
		end
		local name = info:getProperty("name")
		local description = info:getProperty("description")
		self.m_lblName:setString(name .. getLang(tostring(base)))
		self.m_lblDesc:setString(description)
		--pic
		local currentItemId = info:getProperty('currentItemId')
		local achieveConfig = self.control:getAchieveConfigById(currentItemId)
		if achieveConfig then
			local pic = achieveConfig.achievement_pic
			self.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", pic..'.png'))
		end
		--star
		local speStarStr = "X"
		local state = info:getProperty("state")
		local starNum = showOrder
		if (state ~= 2) then
			starNum = starNum - 1
		end
		speStarStr = speStarStr .. tostring(starNum)
		self.m_lblStarNum:setString(speStarStr)
		self.m_starSpr:setPositionX(self.m_lblName:getPositionX()+self.m_lblName:getContentSize().width+40)
		--progress
		local pro,lv,rv = self:setProgress()
		Dprint(currentItemId, lv, rv)

		--richLabel
		-- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
		local lockState = info:getProperty('lockState')
		local color = '<c FFFFFFFF>'
		if pro<1 and lockState == 0 then
			color = '<c FF0000FF>'
		end
		local desc = {
			'<s 20><c FFFFFFFF>',
			description,
			'(',
			color,
			lv,
			'<c FFFFFFFF>/',
			rv,
			')'
		}
		local label1 = IFHyperlinkText:call("create", table.concat(desc), cc.size(380,0), false, false)
		label1:setAnchorPoint(cc.p(0, 0.5))
		self.m_nodeRich:removeAllChildren()
		self.m_nodeRich:addChild(label1)
		--判断在同行
		-- local s1 = self.m_lblDesc:getContentSize()
		-- local s2 = self.m_lblProgress:getContentSize()
		-- if s1.width+s2.width<400 then
		-- 	self.m_nodeRich:setPosition(cc.p(self.m_lblDesc:getPositionX()+s1.width, self.m_lblDesc:getPositionY()))
		-- else
		-- 	self.m_nodeRich:setPosition(cc.p(self.m_lblDesc:getPositionX(), self.m_lblDesc:getPositionY()-s1.height))
		-- end

		--reward
		self:setRewardState()

		--倒计时
		self.finishTime = info:getProperty("end")
		local now = GlobalData:call("getTimeStamp")
		self.remaintime = self.finishTime - now
		-- 成就没有配截止时间时后端发送Long.MAX_VALUE =  9223372036854776作为截止时间
		if (tonumber(self.finishTime) ~= 9223372036854776) then --该成就有截止时间
			self.m_nodeLeftTime:setVisible(true)
		else 
			self.m_nodeLeftTime:setVisible(false)
		end
		if self.remaintime < 0 then
			self.m_nodeLeftTime:setVisible(false)
		end
		self:unScheduleFrame()
		if self.m_nodeLeftTime:isVisible() then
			self:onEnterFrame(0)
			local function update(dt)
				self:onEnterFrame (dt)
			end
			self.entry = tonumber(self:getScheduler():scheduleScriptFunc(update,1.0,false))
		end

		self.m_btnGet:setEnabled(true)
	end
end

function AchievementTaskCell:addParticle( )
	-- 显示可领取特效
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.m_nodeParticle:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.m_nodeParticle:addChild(particle2)
end

function AchievementTaskCell:setProgress()
	-- 进度
	local info = self.m_info
	-- -1初始化 0normal 1完成 2已领奖
	local state = info:getProperty("state")
	-- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
	local lockState = info:getProperty('lockState')
	local currentNum = info:getProperty("currentNum")
	local totalNum = info:getProperty("totalNum")
	local lv = 0
	local rv = 0
	local str = CC_CMDITOA(currentNum > totalNum and totalNum or currentNum)
	if lockState>0 then
		--未解锁进度为0
		str = 0
	end
	lv = str
	rv = CC_CMDITOA(totalNum)

	local pro = 0
	if (totalNum ~= 0) then
		pro = currentNum / totalNum
		pro = pro > 1 and 1 or pro
	end

	local series = info:getProperty("series")
	--龙韵石融合
	if (series == 31) then
		str = CC_CMDITOA(currentNum >= totalNum and 1 or 0)
		if lockState>0 then
			str = 0
		end
		lv = str
		rv = '1'
		if (totalNum ~= 0) then
			pro = currentNum >= totalNum and 1 or 0
		end
	--远古排名
	elseif (series == 37) then
		str = CC_CMDITOA((currentNum <= totalNum and currentNum > 0) and 1 or 0)
		if lockState>0 then
			str = 0
		end
		lv = str
		rv = '1'
		if (totalNum ~= 0) then
			pro = (currentNum <= totalNum and currentNum > 0) and 1 or 0
		end
	end
	
	if lockState > 0 then
		pro = 0
	end

	self.m_progressBar:setScaleX(pro)
	self.m_barLight:setPositionX(pro*610)
	self.m_lblProgress:setPositionX(self.m_lblDesc:getPositionX()+self.m_lblDesc:getContentSize().width+10)
	str = table.concat({'(', lv, '/', rv, ')'}, '')
	self.m_lblProgress:setString(str)
	local color = cc.c3b(255, 255, 255)
	if pro<1 then
		color = cc.c3b(255, 0, 0)
	end
	self.m_lblProgress:setColor(color)
	return pro, lv, rv
end

function AchievementTaskCell:setRewardState()
	-- 奖励状态
	local info = self.m_info
	self.m_stateReward:setVisible(false)
	self.m_stateLock:setVisible(false)
	self.m_stateMax:setVisible(false)
	self.m_node_red:setVisible(false)
	-- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
	local lockState = info:getProperty('lockState')
	-- -1初始化 0normal 1完成 2已领奖
	local state = info:getProperty("state")
	if lockState == 1 then
		self.m_stateLock:setVisible(true)
	elseif lockState == 2 then
		self.m_stateLock:setVisible(true)
		self.m_node_red:setVisible(true)
	else
		local rewardArr = info:getProperty("reward")
		local count = rewardArr:count()
		count = (count > 1) and 1 or count
		for i = 0, count - 1, 1 do
			local dict = rewardArr:objectAtIndex(i)
			local node = self.m_stateReward
			self:displayReward(dict, node)
		end

		if state == 2 then
			self.m_stateMax:setVisible(true)
		elseif state == 1 then
			self.m_stateReward:setVisible(true)
			self.m_node_red:setVisible(true)
			-- 完成的情况下点击不显示预览
			-- local rwdNode = self.m_stateReward:getChildren()[1]
			-- if rwdNode then
			-- 	local rwdTouchLayer = rwdNode.m_sprNode:getChildByName('touchLayer')
			-- 	if rwdTouchLayer then
			-- 		rwdTouchLayer:setTouchEnabled(false)
			-- 	end
			-- end
		else
			self.m_stateReward:setVisible(true)
		end
	end
end

function AchievementTaskCell:displayReward(dict, rewardNode)
	if (dict == nil or rewardNode == nil) then return end
	local isNewReward = true
	if isNewReward then
		local reward = dictToLuaTable(dict)
		local rwdNode = self:createIcon(reward)
		rewardNode:removeAllChildren()
		rewardNode:addChild(rwdNode)
		return 
	end

	local _type = dict:valueForKey("type"):intValue()
	local iconStr = ""
	local num = 0
	local itemNameId = _type
	if (_type == RewardTypeConfig.R_GOODS) then
		local typeDict = dict:objectForKey("value")
		if (typeDict) then
			num = typeDict:valueForKey("num"):intValue()
			local itemId = typeDict:valueForKey("id"):getCString()
			itemNameId = tonumber(itemId)
			iconStr = RewardController:call("getInstance"):call("getPicByType", _type, itemNameId)
		end
	else
		num = dict:valueForKey("value"):intValue()
		iconStr = RewardController:call("getInstance"):call("getPicByType", _type, num)
	end

	local pSpr = rewardNode:getChildByTag(0)
	if (pSpr) then
		local frame = CCLoadSprite:call("loadResource", iconStr)
		pSpr:setSpriteFrame(frame)
	end

	CCCommonUtilsForLua:setSpriteMaxSize(pSpr, 50)

	local para = CCCommonUtilsForLua:getPropById(tostring(itemNameId), "para")
	num = num * tonumber(para)

	local str = tostring(num)
	local name = str .. " " .. getLang("107518")
	local pLabel = rewardNode:getChildByTag(1)
	if (pLabel) then pLabel:setString(name) end
end

function AchievementTaskCell:createIcon(reward)
	local goods_icon = utils.makeGoodsIcon(reward,nil,nil,{"blankFrame.png",
		60,1,{cc.c3b(255, 255, 255),16} })
	goods_icon.m_icong_bg:setVisible( false )
	local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	if tb then
		tb:setVisible( false )
	end
	return goods_icon
end

function AchievementTaskCell:onEnterFrame(dt)
	if dt == nil then
		return 
	end
	MyPrint("AchieveNodeViewCell:onEnterFrame")
	local series = self.m_info:getProperty("series")
	-- 成就没有配截止时间时后端发送Long.MAX_VALUE =  9223372036854776作为截止时间
	if (tonumber(self.finishTime) ~= 9223372036854776) then --该成就有截止时间
		self.m_nodeLeftTime:setVisible(true)
		local now = GlobalData:call("getTimeStamp")
		self.remaintime = self.finishTime - now
		if self.remaintime < 0 then
			self.m_nodeLeftTime:setVisible(false)
		end
		local timestr = format_time(self.remaintime)
		text = getLang("105805",timestr)
		self.m_lblLeftTime:setString(text)
	else 
		self.m_nodeLeftTime:setVisible(false)
	end
end

function AchievementTaskCell:onClickGet()
	-- 领取按钮
	-- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
	local lockState = self.m_info:getProperty('lockState')
	-- -1初始化 0normal 1完成 2已领奖
	local state = self.m_info:getProperty("state")
	if lockState == 1 then
		--683152=主堡等级达{0}级解锁
		local unlockLevel = self.m_info:getProperty('unlockLevel')
		LuaController:flyHint("","",getLang("683152", unlockLevel))
	elseif lockState == 2 then
		self:onLockClick()
	elseif state == 1 then
		self:onRewardClick()
	end
	-- 连点限制
	Utils.delayBtnEnable(self.m_btnGet, 5)
end

function AchievementTaskCell:onLockClick()
	-- 解锁
	local currentItemId = self.m_info:getProperty("currentItemId")
	Dprint('ItemId:', currentItemId)
	self.control:reqAchieveUnLock(currentItemId)
end

function AchievementTaskCell:onRewardClick(pSender, pCCControlEvent)
	local currentItemId = self.m_info:getProperty("currentItemId")
	AchievementController:call("getInstance"):call("getReward", currentItemId)

	local itemId = tonumber(currentItemId)
	if (self.m_achieveInfo and itemId >= 9213 and itemId <= 9228) then
		local param1 = CCCommonUtilsForLua:getPropById(currentItemId, "para1")
		local arr = CCArray:create()
		if (itemId >= 9213 and itemId <= 9218) then
			arr:addObject(CCString:create("medal2"))
		end
		if (itemId >= 9219 and itemId <= 9223) then
			arr:addObject(CCString:create("medal3"))
		end
		if (itemId >= 9224 and itemId <= 9228) then
			arr:addObject(CCString:create("medal4"))
		end

		local showOrder = self.m_info:getProperty("showOrder")
		arr:addObject(CCString:create(tostring(showOrder)))
		arr:addObject(CCString:create(param1))
		ActivityController:call("getInstance"):call("facebookPostMethod", "achievement", arr)

		--AdjustII:AcceptAchievementReward
	    local param = {itemId = itemId, param1 = param1, showOrder = showOrder}
	    sendAdjustStatistic("AcceptAchievementReward", param)
	end
end

function AchievementTaskCell:unScheduleFrame()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
end

function AchievementTaskCell:onEnter()
	-- body
end

function AchievementTaskCell:onExit()
	self:unScheduleFrame()
	Utils.removeDelayBtn(self.m_btnGet)
end

return AchievementTaskCell