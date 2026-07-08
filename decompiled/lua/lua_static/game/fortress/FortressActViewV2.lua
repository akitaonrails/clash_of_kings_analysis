--[[ 
	最强王国-远征
	2019.3.11	Awen
 ]]
require("game.fortress.FortressController")

local FortressActViewV2 = class("FortressActViewV2", function() return PopupBaseView:call("create") end)
local FortressActPointCell = class("FortressActPointCell", function() return cc.Node:create() end)
local FortressActPointTitle = class("FortressActPointTitle", function() return cc.Layer:create() end)

----------------------------------------------------------------
function FortressActViewV2.create(id)
	local ret = FortressActViewV2.new()
	if ret:initSelf(id) == false then
		ret = nil
	end
	return ret
end

function FortressActViewV2:initSelf(id)
	self.actId = id
	self:init(true, 0)
	self:setHDPanelFlag(true)
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	CCLoadSprite:call("doResourceByCommonIndex", 502, true)
	CCLoadSprite:call("doResourceByCommonIndex", 101, true)
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")

	local proxy = cc.CCBProxy:create()
	local ccbNode = CCBReaderLoad("FortressViewV2", proxy, self)
    if nil == ccbNode then
        return false
    end

    self:addChild(ccbNode)
    local winsize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winsize)
    local dh = winsize.height - 852
    ccbNode:setPositionY(dh)
		
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.m_gotoNode:setPositionY(Cocos_iPhoneXBottomSpace - dh)
	else
		self.m_gotoNode:setPositionY(-dh)
	end
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
	self.m_listNode:setContentSize(cc.size(640, self.m_listNode:getContentSize().height + dh))
	self.controller = FortressController.getInstance()
	self.isRewardOpen = self.controller:isWarriorOpen() --勇士奖励开启条件：是否是星期六
	self.fun_wk_Ranking = isFunOpenByKey("wk_Ranking")	--积分排行榜开关
    self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(self.m_listNode:getContentSize())
    self.scrollView:setContentSize(self.m_listNode:getContentSize())
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_listNode:addChild(self.scrollView)

    self.m_nodeTop:removeFromParent()
    self.scrollView:addChild(self.m_nodeTop)
    self.m_nodeConquest:removeFromParent()
    self.scrollView:addChild(self.m_nodeConquest)
    self.m_nodePersonal:removeFromParent()
	self.scrollView:addChild(self.m_nodePersonal)
	self.m_nodeBuff:removeFromParent()
	self.scrollView:addChild(self.m_nodeBuff)
    self.m_pointNode:removeFromParent()
	self.scrollView:addChild(self.m_pointNode)
	self.m_nodeWarriorReward:setVisible(self.isRewardOpen)
	if self.isRewardOpen then
		self.m_nodeWarriorReward:removeFromParent()
		self.scrollView:addChild(self.m_nodeWarriorReward)
		self.m_lbWarrior1:setString(getLang("52022005"))	--52022005=勇士挑战
		self.m_lbWarrior2:setString(getLang("52022001"))	--52022001=远征“杀敌任务”当天，完成所有任务即可获得珍贵列王传-赫尔墨斯
		self.m_lbOpen:setString(getLang("52022002"))		--52022002=开启
		local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
		local warriorConfig = string.split(para1,"|")
		
		self.warriorConfig ={}
		if next(warriorConfig) ~= nil then
			for index, value in ipairs(warriorConfig) do
				local temp =  string.split(value,";")
				table.insert(self.warriorConfig,temp)
		    end
		end
		
		 self.m_warriorPic:removeAllChildren()
		 local pic = self.warriorConfig[3][1]
		
		 self.m_warriorPic:addChild(CCLoadSprite:call("createSprite",self.warriorConfig[3][1]))
		 self.m_lbWarriorName:setString(getLang(self.warriorConfig[3][2]))

		 CCCommonUtilsForLua:call("setButtonTitle", self.m_btnChallenge, getLang("52022006"))	--52022006=赫尔墨斯的挑战
	end

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.touchLayer = cc.Layer:create()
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
    self:addChild(self.touchLayer)

	local sprBg = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
    sprBg:setPreferredSize(winsize)
    sprBg:setAnchorPoint(ccp(0, 1))
	self.m_bgNode:addChild(sprBg)

	local data1 = nil
	local data2 = nil
	if self:isConquestStage() then
		--远征积分宝箱
		data1 = self.controller:getMyExpPointMarkArray()
		--个人积分宝箱
		data2 = self.controller:getMyPointMarkArray_V2()
	else
		data1 = self.controller:getMyPointMarkArray()
		data2 = self.controller:getMyAlliancePointMarkArray()
	end
    local view1 = Drequire("game.fortress.FortressProView").create(data1)
    if nil == view1 then
    	return false
    end
    self.m_mountNode:addChild(view1)
	
	--个人积分宝箱
    local view2 = Drequire("game.fortress.FortressProView").create(data2)
    if nil == view2 then
    	return false
    end
    self.m_allMountNode:addChild(view2)
	self:refreshView()
	
	--更新积分增益道具数据
	ToolController:call("getInstance"):setProperty("m_typeItems", {})
	local m_statusIdItems = FunBuildController:call("getCityItemStatus")
	local cmd = require("game.command.ShowStatusItemCmd").create(nil)
	cmd:send()

	self.helpDialog = string.split(CCCommonUtilsForLua:call("getPropById", self.actId, "help"),";")
    return true
end

function FortressActViewV2:onEnterFrame(  )
	local obj = ActivityController:call("getActObj", self.actId)
	if nil == obj then
		return
	end

	local now = GlobalData:call("getWorldTime")
	local target = obj:getProperty("endTime")
	local left = math.max(0, target - now)
	-- 170948={0}后阶段结束
	self.m_timeLabel:setString(getLang("170948", format_time(left)))
end

function FortressActViewV2:refreshView()
	self:onEnterFrame()

	local stageData = self.controller:getCurStageData()
	if nil == stageData then
		return
	end
	
	self:refreshKingdom()
	self:refreshConquest()
	self:refreshPersonal()
	if self:isConquestStage() then
		if self.isRewardOpen then
			self:refreshWarriorReward()
		end
		self:refreshBuff()
	
		local _data = {
			{
				title = '600039',--=个人积分来源
				data = stageData:getPersonalScore(),
			},
			{
				title = '600024',--=远征积分来源
				data = stageData:getExpeditionScore(),
			},
		}
		self:refreshPoint(_data)
	else
		self.m_nodeWarriorReward:setVisible(false)
		self.m_nodeBuff:setVisible(false)
		self:refreshPoint(stageData:getEarnPointWayIds())
	end

	self:refreshList(nil)
	self:refreshBottom()
end

function FortressActViewV2:refreshList(offsetY)
	local height = self.m_gotoNode:getContentSize().height
	-- 积分来源
	if self:isConquestStage() then
		for k,v in pairs(self.m_pointNode:getChildren()) do
			if v:getTag() ~= 0 then
				if v:getTag() > 1 then
					height = height + v:getHeight()
					v:setPositionY(height - 85)
				else
					v:setPositionY(height)
					height = height + v:getHeight()
				end
			else
				height = height + 95
				v:setPositionY(height - 15)
			end
		end
	else
		for k,v in pairs(self.m_pointNode:getChildren()) do
			v:setPositionY(height)
			height = height + v:getHeight()
		end
	end
	-- 远征buff
	if self.m_nodeBuff:isVisible() then
		self.m_nodeBuff:setPositionY(height)
		height = height + self.m_nodeBuff:getContentSize().height
	end
	-- 联盟/个人宝箱
	self.m_nodePersonal:setPositionY(height)
	height = height + self.m_nodePersonal:getContentSize().height
	if self.m_nodeWarriorReward:isVisible() then
		self.m_nodeWarriorReward:setPositionY(height)
		height = height + self.m_nodeWarriorReward:getContentSize().height
	end
	-- 远征积分/个人积分
	if self.m_nodePersonOccupy:isVisible() then
		if self.nodePersonContentY then
			height = height + self.nodePersonContentY - self.m_nodePersonContent:getPositionY()
		end
		height = height + 50
	else
		height = height - 132
		if self.fun_wk_Ranking then
			height = height + 30
		end
	end
	self.m_nodeConquest:setPositionY(height)
	height = height + self.m_nodeConquest:getContentSize().height
	-- 国家信息
	height = height + 55
	local countryData = self.controller.countryData
	height = height + self.kingdomCellHeight * #countryData
	self.m_nodeTop:setPositionY(height)

	local listViewSize = self.m_listNode:getContentSize()
    self.scrollView:setViewSize(cc.size(listViewSize.width, listViewSize.height))
	self.scrollView:setContentSize(cc.size(listViewSize.width, height))
	if offsetY then
		local off = self.scrollView:getContentOffset()
		off.y = off.y - offsetY
		self.scrollView:setContentOffset(off)
	else		
		self.scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
	end
end

-- 刷新国家信息
function FortressActViewV2:refreshKingdom()
	self.m_nodeKingdom:removeAllChildren()
	local countryData = self.controller.countryData
	for i,v in ipairs(countryData or {}) do
		local node = Drequire("game.fortress.FortressActKingdomNode"):create()
		node:refreshCell(v, i)
		self.kingdomCellHeight = node:getHeight()
		node:setPositionY((i - 1) * self.kingdomCellHeight * -1)
		self.m_nodeKingdom:addChild(node)
	end
end

----------------------------------
-- 刷新远征积分/个人积分
function FortressActViewV2:refreshConquest()
	if self:isConquestStage() then
		self.m_sub2TitleLabel:setString(getLang("600003"))	-- 600003=远征积分
		self.m_scoreTLabel:setString(getLang("600003"))		-- 600003=远征积分
		self.m_scoreLabel:setString(CC_CMDITOA(self.controller:getExpedPoint()))
		self.m_btnHelp:setVisible(self.helpDialog ~= "")
	else
		self.m_sub2TitleLabel:setString(getLang("170901"))	-- 170901=个人积分奖励
		self.m_scoreTLabel:setString(getLang("133105"))		-- 133105=我的积分：
		self.m_scoreLabel:setString(CC_CMDITOA(self.controller:getMyPoint()))
		self.m_btnHelp:setVisible(false)
	end
	self.m_cup1Label:setString(getLang("170902"))		-- 170902=我的排名：
	-- 170903=（每10分钟刷新一次）
	local rank = self.controller:getMyCurRank()
	if rank <= 0 then
		self.m_cup2Label:setString(string.format("5,000+%s", getLang("170903")))
	else
		self.m_cup2Label:setString(string.format("%d%s", rank, getLang("170903")))
	end
	self.m_cup2Label:setPositionX(self.m_cup1Label:getPositionX() + self.m_cup1Label:getContentSize().width + 5)
	-- 
	self.m_scoreLabel:setPositionX(self.m_scoreTLabel:getPositionX() + self.m_scoreTLabel:getContentSize().width + 5)
	self.m_cup3Label:setString(getLang("140041"))		-- 140041=排名奖励

	self.m_sprScoreRank:setVisible(self.fun_wk_Ranking)
	if self.fun_wk_Ranking then
		self.m_labelScoreRank:setString(getLang("165218"))	-- 165218=积分排行
	end

	self.m_nodePersonOccupy:setVisible(self:isConquestStage())
	if self.m_nodePersonOccupy:isVisible() then
		self.m_occupyNode:removeAllChildren()
		if CCCommonUtilsForLua:call("isFunOpenByKey", "17_wk_throne") then
			self.m_btnOccupyInfo:setVisible(true)
			self.m_linshiLabel:setString("")

			local height = 0
			local state = nil
			local color = nil
			local score = nil
			local countryThrone = nil
			local countryScore = nil
			local myServerId = self.controller:getMyOwnServerId()
			local data = clone(self.controller.countryData)
			for i, v in ipairs(data or {}) do
				if i ~= 1 and atoi(v.serverid) == myServerId then
					local var = data[1]
					data[1] = data[i]
					data[i] = var
					break
				end
			end
			for i, v in ipairs(data or {}) do
				if atoi(v.isMyThroneOccupy) > 0 then
					state = "170985"	--170985=已占领
					color = "<c f42300ff>"
					score = self.controller.throneRate * atoi(v.score)
				else
					state = "170986"	--170986=未占领
					color = "<c 00bb00ff>"
					score = 0
				end

				if myServerId == atoi(v.serverid) then
					countryThrone = getLang("170983")	--170983=本国王座占领情况：
					countryScore = getLang("170987")	--170987=本国抢夺积分数量：
				else
					countryThrone = getLang("52246699", v.name)	--52246699=敌国{0}王座占领情况：
					countryScore = getLang("52246700", v.name)	--52246700=敌国{0}积分抢夺数量：
				end

				local str = string.format("<s 18><c d4a66fff>%s%s%s", countryThrone, color, getLang(state))
				local label = IFHyperlinkText:call("create", str, cc.size(588, 0))
				label:setAnchorPoint(cc.p(0, 0.5))
				label:setPositionY(height)
				self.m_occupyNode:addChild(label)
				height = height - label:getContentSize().height

				str = string.format("<s 18><c d4a66fff>%s<c ffe9b5ff>%s", countryScore, CC_ITOA_K(score))
				label = IFHyperlinkText:call("create", str, cc.size(588, 0))
				label:setAnchorPoint(cc.p(0, 0.5))
				label:setPositionY(height)
				self.m_occupyNode:addChild(label)
				height = height - label:getContentSize().height
				if i == 1 then
					height = height - 10
				end
			end

			height = height + 110
			if height < 0 then
				if nil == self.nodePersonContentY then
					self.nodePersonContentY = self.m_nodePersonContent:getPositionY()
				end
				self.m_nodePersonContent:setPositionY(self.nodePersonContentY + height)
			end
		else
			self.m_btnOccupyInfo:setVisible(false)
			--170992=最强王国活动的阶段分为采集（周一）、建造（周二）、杀怪（周三）、科研（周四）、练兵（周五）、远征阶段（周六）总共6个阶段，且每两周开启一次。
			self.m_linshiLabel:setString(getLang("170992"))
		end

		if isFunOpenByKey("new_exped_score_rate") then
			-- 52338392=伤兵获得积分上限：
			local text = string.format("%s %s/%s", getLang("52338392"), CC_CMDITOA(atoi(self.controller.armyExpedLimitScore)), CC_CMDITOA(atoi(self.controller.armyExpedLimitMaxScore)))
			self.m_labelScoreRate:setString(text)

			self.m_sprPersonBg:setContentSize(cc.size(630, 100))
			self.m_nodeBox:setPositionY(-40)
		end
	else
		self.m_nodePersonContent:setPositionY(310)
		
		if self.fun_wk_Ranking then
			self.m_sprPersonBg:setContentSize(cc.size(630, 100))
			self.m_nodeBox:setPositionY(-40)
		end
	end
end

function FortressActViewV2:onClickBtnOccupyInfo(  )
	local percent = self.controller.throneRate * 100
	percent = math.max(0, percent)
	percent = math.min(100, percent)
	-- 170989=提示：在远征结束前占领地方王座成功，则在远征结束结算积分时抢夺对方{0}积分
	CCCommonUtilsForLua:call("flyText", getLang("170989", tostring(percent) .. "%"))
end

function FortressActViewV2:onClickBtnConquestInfo(pSender, event )
	local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.helpDialog[1]))
    PopupViewController:addPopupView(view)
end

----------------------------------
function FortressActViewV2:refreshPersonal()
	local isScore = false
	if self:isConquestStage() then
		isScore = true
		self.m_noAllNode:setVisible(false)
		self.m_sub2TitleLabelAll:setString(getLang("600063"))	-- 600063=个人总积分
		self.m_scoreTLabelAll:setString(getLang("600063"))		-- 600063=个人总积分
		self.m_scoreLabelAll:setString(CC_CMDITOA(self.controller:getMyPoint()))

		if isFunOpenByKey("new_exped_score_rate") then
			self.m_nodeScoreRate2:setVisible(true)
			-- 52338392=伤兵获得积分上限：
			local text = string.format("%s%s/%s", getLang("52338392"), CC_CMDITOA(atoi(self.controller.armyLimitScore)), CC_CMDITOA(atoi(self.controller.armyLimitMaxScore)))
			self.m_labelScoreRate2:setString(text)
		else
			self.m_nodeScoreRate2:setVisible(false)
		end
	else
		self.m_nodeScoreRate2:setVisible(false)
		self.m_sub2TitleLabelAll:setString(getLang("170904"))	-- 170904=联盟积分奖励
		if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
			isScore = true
			self.m_scoreTLabelAll:setString(getLang("170905"))	-- 170905=联盟总积分：
			self.m_scoreLabelAll:setString(CC_CMDITOA(self.controller:getMyAlliancePoint()))
			self.m_noAllNode:setVisible(false)
		else
			self.m_allMountNode:setVisible(false)
			self.m_sprScore2:setVisible(false)
			self.m_noAllNode:setVisible(true)
			
			self.m_noAllTip:setString(getLang("170907"))-- 170907=加入一个联盟后，才可以领取联盟奖励
			CCCommonUtilsForLua:call("setButtonTitle", self.m_joinAll, getLang("115001"))-- 115001=加入联盟
		end
	end

	if isScore then
		self.m_scoreLabelAll:setPositionX(self.m_scoreTLabelAll:getPositionX() + self.m_scoreTLabelAll:getContentSize().width + 5)
		self.m_scoreIconAll:setPositionX(self.m_scoreLabelAll:getPositionX() + self.m_scoreLabelAll:getContentSize().width + 5)
	end
end

-- 点击加入联盟
function FortressActViewV2:onClickJoinAllBtn(  )
	LuaController:call("openJoinAllianceView")
end

----------------------------------
-- 刷新 勇士奖励
function FortressActViewV2:refreshWarriorReward()
	--挑战按钮
	if self.controller.isOpenWarriorR == nil then
		return
	end
	self.m_btnChallenge:setVisible(self.controller.isOpenWarriorR == false)
	self.m_sprTaskDi:setVisible(self.controller.isOpenWarriorR == false)
	self.m_lbWarrior2:setVisible(self.controller.isOpenWarriorR == true)
	self.m_nodeTask:setVisible(self.controller.isOpenWarriorR == true)
	self.m_btnGet:setVisible(self.controller.isOpenWarriorR == true)
	self.m_nodeWarrior:setScale(self.controller.isOpenWarriorR == true and 0.7 or 0.9)
	if self.controller.isOpenWarriorR == false then
		return
	end

	--领取按钮
	self.m_btnGet:setEnabled(self.controller.warriorIsReward == false and self.controller:isAllTaskFinish()) 
	if self.controller.warriorIsReward then
		CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("101312"))	--101312=已领取
	elseif self.controller:isAllTaskFinish() then
		CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("101313"))	--101313=领取
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_btnGet, getLang("115306"))	--115306=未完成		
	end

	---任务
	local task = self.controller.warriorTask
	if not task then
		return
	end
	
    for i = 1, 3 do
		self["m_lbTask"..i]:setString(getLang(self.warriorConfig[1][i],task[i].now,task[i].target))
		self["m_btnBox"..i]:setEnabled(task[i].isReward == false)
		if task[i].isReward then
			CCCommonUtilsForLua:call("setSpriteGray", self["m_sprBox"..i], true)
		end
		self["m_nodeEffect"..i]:removeAllChildren()
		local now =  (i == 3 and task[i].now > 0) and getTimeStamp() or   task[i].now
	
		local target = i == 3 and self.controller.endTime or task[i].target
		if task[i].isReward ==  false  and now >= target then
			--任务完成未领奖
			local prefix = "Feedback_"
			local count = 4
			for j = 2, count do
				local particle = ParticleController:call("createParticle", prefix .. j)
				particle:setPositionType(1)
				particle:setContentSize(cc.size(1000, 1000))
				self["m_nodeEffect"..i]:addChild(particle)
			end
		end
		
	end
    self.m_btnOpen:setVisible(task[3].now <  task[3].target)
	self.m_btnOpen:setEnabled(not self.controller.endTime or self.controller.endTime < getTimeStamp())
	 
	 --开罩任务开启倒计时
	if self.controller.endTime and self.controller.endTime > getTimeStamp() then
		if not self.entry1 then
			self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
               self:onUpdateTime(dt)
			end, 1.0, false))
			self:onUpdateTime(0)
		end
		
	else
		if self.entry1 then
			self:getScheduler():unscheduleScriptEntry(self.entry1)
			self.entry1 = nil
		 end   
	end
end

---任务领奖
function FortressActViewV2:onClickBtnBox(pSender, event)
	local tag = pSender:getTag()
	if tag < 1 or tag >3 then return end
	local task = self.controller.warriorTask[tag]
	if not task then return end
	
	local now = (tag ==  3 and task.now > 0 ) and getTimeStamp() or task.now
	local target = tag ==  3 and self.controller.endTime or task.target
	if now < target then
		self.curTouchRewardId  = self.warriorConfig[2][tag]
		self:getRewardBack()
	else
		self.controller:reqGetReward(task.type)
	end
end

--挑战领奖
function FortressActViewV2:onClickBtnReward()
	self.controller:reqGetReward(-1)
end

--勇士挑战
function FortressActViewV2:onClickBtnChallenge()
	local function confirm()
		self.controller:reqChallenge()
     end
	YesNoDialog:call("showYesNoFun",getLang("52022007"), cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
end

function FortressActViewV2:onClickBtnOpen()
	local function confirm()
		self.m_btnOpen:setEnabled(false)
		self.controller:reqOpen()
	end
	YesNoDialog:call("showYesNoFun",getLang("52022008"), cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
end

function FortressActViewV2:onClickBtnWarriorInfo()
	local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.helpDialog[2]))
    PopupViewController:addPopupView(view)
end

function FortressActViewV2:getRewardBack()
	local data = GlobalData:call("getCachedRewardData", self.curTouchRewardId )
	if data then
		local rwdData = arrayToLuaTable(data)
		if next(rwdData) ~= nil then
			Drequire("game.CommonPopup.RewardShowAndGetView")
			local view =  RewardShowAndGetView.create(rwdData, getLang("102139"))	--102139=奖励
			if view then
				PopupViewController:call("addPopupView", view)              
			end
		end
	else
		 ---请求数据
		 GlobalData:call("requestRewardData", self.curTouchRewardId)
	end
end

function FortressActViewV2:onUpdateTime(dt)
	local leftTime = self.controller.endTime - getTimeStamp()
	if leftTime > 0 then
		self.m_lbOpen:setString(CC_SECTOA(leftTime))
	else
		self.m_btnOpen:setVisible(false)
	end
end

----------------------------------
-- 刷新远征buff数据
function FortressActViewV2:refreshBuff()
	self.m_titleBuff:setString(getLang('600023'))	--600023=远征积分 增益
	self.m_labelBuff:setString(getLang('600061'))	--600061=远征积分加成：
	
	local buff = self.controller:getCurrentBuffValue()
	self.m_valueBuff:setString(string.format("%d%%", buff))
	self.m_valueBuff:setPositionX(self.m_labelBuff:getPositionX() + self.m_labelBuff:getContentSize().width + 5)
	CCCommonUtilsForLua:setButtonTitle(self.m_btnBuff, getLang("600062"))	--600062=增益列表
end

-- 打开积分增益列表
function FortressActViewV2:onClickBtnBuff(  )
	local XMLId = "108880"--108880：远征积分加成	108855：个人积分加成
	local typeNameS = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "city_buff", XMLId, "name"))
	local description = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "city_buff", XMLId, "tips"))
	local m_type = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "city_buff", XMLId, "type"))
	local m_timeType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "city_buff", XMLId, "itemtype")) or 0
	
	local flag = (m_timeType == 0) and true or false
	local _type = flag and m_type or m_timeType
	local view = Drequire("game.CommonPopup.UseItemStatusView"):create(_type, typeNameS, description, flag)
	PopupViewController:addPopupInView(view)
end

----------------------------------
-- 刷新积分来源
function FortressActViewV2:refreshPoint(data)
	self.m_pointNode:removeAllChildren()
	if self:isConquestStage() then
		for i,v in ipairs(data) do
			if v.data then
				for index = #v.data, 1, -1 do
					local _cell = FortressActPointTitle.new(self, v.data[index])
					_cell:setTag(1)
					self.m_pointNode:addChild(_cell)
				end
			end
			
			local title_node = cc.Node:create()			
			local spr_bg = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
			spr_bg:setContentSize(cc.size(620, 80))
			spr_bg:ignoreAnchorPointForPosition(false)
			spr_bg:setAnchorPoint(ccp(0.5, 0))
			spr_bg:setPosition(ccp(0, -80))
			title_node:addChild(spr_bg)
			
			local spr_line1 = CCLoadSprite:call("createScale9Sprite", "DEC_zhuangshixian01.png")
			spr_line1:setContentSize(cc.size(620, 2))
			spr_line1:ignoreAnchorPointForPosition(false)
			spr_line1:setAnchorPoint(ccp(0.5, 0))
			spr_line1:setPosition(ccp(0, -5))
			title_node:addChild(spr_line1)
	
			local spr_line2 = CCLoadSprite:call("createScale9Sprite", "DEC_zhuangshixian01.png")
			spr_line2:setContentSize(cc.size(620, 2))
			spr_line2:ignoreAnchorPointForPosition(false)
			spr_line2:setAnchorPoint(ccp(0.5, 0))
			spr_line2:setPosition(ccp(0, -75))
			title_node:addChild(spr_line2)		
	
			local _title = cc.Label:createWithSystemFont(getLang(v.title), "Helvetica", 22, cc.size(0,0))
			_title:setAnchorPoint(ccp(0.5, 0.5))
			_title:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
			_title:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
			_title:setPosition(ccp(0, -40))
			_title:setDimensions(600, 0)
			title_node:addChild(_title)			
			title_node:setTag(0)
			title_node:setPosition(ccp(320, 0))
			self.m_pointNode:addChild(title_node)
		end
	else
		for index = #data, 1, -1 do
			local cell = FortressActPointCell.new(data[index])
			self.m_pointNode:addChild(cell)
		end
	end
end

-- 刷新底部按钮
function FortressActViewV2:refreshBottom()
	local isShowOccupy = self:isConquestStage()
	self.m_gotoBtn:setVisible(isShowOccupy)
	if isShowOccupy then
		if CCCommonUtilsForLua:call("isKuaFuWangZhan") then
			CCCommonUtilsForLua:setButtonTitle(self.m_gotoBtn, getLang("132169"))	--132169=返回
		else
			CCCommonUtilsForLua:setButtonTitle(self.m_gotoBtn, getLang("170107"))	--170107=前往远征
		end
	end
	if isShieldShareBtn() then return end
	-- 分享
	local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("Strongest_Kingdom")
    if not canShare then
        return
	end

	self.m_gotoNode:setVisible(true)
	local posX = self.m_gotoBtn:getPositionX()
	local posY = self.m_gotoBtn:getPositionY()
	local offsetX = isShowOccupy and 200 or 0
    local params = {
        sceneKey = "Strongest_Kingdom",
        spriteName = "gameSceneShare_BTN.png",
        buttonSize = cc.size(96,33),
        position = ccp(posX + offsetX,posY)
    }
	gameShareCtl:addShareButtonOnNode(self.m_gotoNode,params)
end

----------------------------------
function FortressActViewV2:isConquestStage()
	return self.controller:getCurStage() == 8
end

function FortressActViewV2:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)

	if isTouchInsideVis(self.m_sprRank, x, y) or isTouchInsideVis(self.m_sprScoreRank, x, y) then
		return true
	end
end

function FortressActViewV2:onTouchEnded( x, y )
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
	if isTouchInside(self.m_sprRank, x, y) then
		-- 显示排名奖励
		Drequire("game.fortress.FortressRankRwdView")
		local view = FortressRankRwdView.create()
		PopupViewController:call("addPopupInView", view)
	elseif isTouchInside(self.m_sprScoreRank, x, y) then
		local view = Drequire("game.fortress.FortressScoreRankView").create()
		PopupViewController:call("addPopupInView", view)
	end
end

function FortressActViewV2:onEnter(  )
	self.scrollView:setTouchEnabled(false)
	self.scrollView:setTouchEnabled(true)

	UIComponent:call("showPopupView", 1)
    self.m_titleTxt:setString(getLang("170947"))		-- 170947=最强王国

	-- 获取点数
    FortressController.getInstance():startGetPointData()	

    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        if not tolua.isnull(self) then
			self:onEnterFrame()
		end
	end, 1.0, false))
	
    local function onPointDataBack( ref )
		self:refreshView()
	end
	local handler1 = self:registerHandler(onPointDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_point_data_back")

	local function onMyRwdBack( ref )
		self:refreshPersonal()		
	end
	local handler1 = self:registerHandler(onMyRwdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_my_rwd_back")

	local function onAllRwdBack( ref )
		self:refreshConquest()
	end
	local handler1 = self:registerHandler(onAllRwdBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_exp_rwd_back")

	registerScriptObserver(self, self.getRewardBack, MSG_GET_REWARD_DETAIL_BACK)
end

function FortressActViewV2:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_point_data_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_my_rwd_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_exp_rwd_back")
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
	if self.entry1 then
		self:getScheduler():unscheduleScriptEntry(self.entry1)
		self.entry1 = nil
	end
end

-- 点击FAQ
function FortressActViewV2:onHelpBtnClick(  )
	LuaController:call("showFAQ","45262")
end

-- 点击前往远征
function FortressActViewV2:onClickGotoBtn()
	if self:isConquestStage() then
		local myServerId = self.controller:getMyOwnServerId()
		if CCCommonUtilsForLua:call("isKuaFuWangZhan") then
			GlobalData:call("shared"):getProperty("playerInfo"):setProperty("currentServerId", myServerId)
		else
			local countryData = self.controller.countryData
			if #countryData > 2 then
				local view = Drequire('game.fortress.FortressSelKingdomDialog').create(self.actId, countryData)
				PopupViewController:addPopupView(view)
				return
			end
			for i,v in ipairs(self.controller.countryData or {}) do
				local serverId = atoi(v.serverid)
				if myServerId ~= serverId then
					GlobalData:call("shared"):getProperty("playerInfo"):setProperty("currentServerId", serverId)
					break
				end
			end
		end

		local point = WorldController:call("getIndexByPoint", cc.p(600, 600))
		if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
	        WorldMapView:call("gotoTilePoint", atoi(point))
	    else
	        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(point))
	    end
	    PopupViewController:call("forceClearAll", true)
	end
end

----------------------------------------------------------------
-- 积分来源一级列表单元格
function FortressActPointTitle:ctor( view, data )
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad("FortressActPointTitle", proxy, self)
    if nil == node then
        return false
    end

	self.v_view = view
	self.v_data = data
	self:addChild(node)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.nodeList = cc.Node:create()
	self:addChild(self.nodeList)

	local nameWidth = 230
	if data.isRecommend == 1 then
		self.m_labelRecom:setString(getLang('115837'))	--115837=推荐
	else
		nameWidth = nameWidth + 230
	end
	
	local _buff = atoi(data.buff)
	if _buff > 0 then
		self.m_labelBuff:setString(_buff..'%')
	else
		nameWidth = nameWidth + 50
	end

	if nameWidth > 230 then
		self.m_lableName:setDimensions(nameWidth, 0)
	end
	self.m_lableName:setString(getLang(data.name))

	self.m_sprArrow:setVisible(self.v_data.points and #self.v_data.points > 0)
	self:setData()
end

function FortressActPointTitle:setData(  )
	if self.v_data.state == 1 then
		if self.nodeList:getChildrenCount() == 0 and self.v_data.points then
			local _offset = 0
			for i,v in ipairs(self.v_data.points) do
				local _cell = FortressActPointCell.new(v, self.v_data.buff)
				_offset = _offset - _cell:getHeight()
				_cell:setPositionY(_offset)
				self.nodeList:addChild(_cell)
			end
		end

		self.m_sprArrow:setRotation(90)
		self.nodeList:setVisible(true)
	else
		self.m_sprArrow:setRotation(0)
		self.nodeList:setVisible(false)
	end
end

function FortressActPointTitle:getHeight(  )
	local _height = self.m_nodeRoot:getContentSize().height
	if self.v_data.state ~= 0 and self.v_data.points then
		_height = _height + #self.v_data.points * 50
	end
	return _height
end

function FortressActPointTitle:onTouchBegan(x, y)
	if isTouchInside(self.m_sprBg, x, y) and isTouchInside(self.v_view.m_listNode, x, y) then
		self.touchX = x
		self.touchY = y
		return true
	end
	return false
end

function FortressActPointTitle:onTouchEnded(x, y)
	if isTouchInside(self.m_sprBg, x, y) and isTouchInside(self.v_view.m_listNode, x, y) 
		and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) < 50 and self.v_data.points then
		local _offsetY = 0
		if self.v_data.state == 0 then
			self.v_data.state = 1
			_offsetY = #self.v_data.points * 50
			self:setTag(2)
		else
			_offsetY = #self.v_data.points * -50
			self.v_data.state = 0
			self:setTag(1)
		end
		self:setData()
		self.v_view:refreshList(_offsetY)
	end
end

----------------------------------------------------------------
-- 积分来源二级列表单元格
function FortressActPointCell:ctor( id, buff )
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressActPointCellV2"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    self:addChild(node)
    local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("new_wk_score", id)

    self.m_nameLabel:setString(getLang(tbl.name))
    local points = tbl.points
    self.gotype = tbl.gotype or ""
	self.go = tbl.go or ""
	if self.gotype == "" then
		self.m_sprArrow:setVisible(false)
		self.m_btn:setEnabled(false)
		self.m_scoreLabel:setPositionX(590)
	else
		self.m_scoreLabel:setPositionX(560)
	end
    if string.isNilOrEmpty(points) == false then
    	local proFix = tbl.show ~= "1" and "- " or "+ "
		local _socre = atoi(points)
		local _buff = atoi(buff)
		if _buff > 0 then
			_socre = math.floor( _socre * (1 + _buff / 100) )
		end
    	self.m_scoreLabel:setString(proFix .. CC_CMDITOA(tostring(_socre)))
    end
end

function FortressActPointCell:onClickBtn()	
	PopupViewController:call("removeAllPopupView")
	CCCommonUtilsForLua.jumpToTarget(tonumber(self.gotype), self.go)
end

function FortressActPointCell:getHeight()
	return self.m_nodeRoot:getContentSize().height
end

return FortressActViewV2