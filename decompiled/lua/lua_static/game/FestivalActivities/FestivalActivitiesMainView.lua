local FestivalActivitiesMainView = class("FestivalActivitiesMainView", PopupBaseView)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMainView_ui"

local default_type2actFile = {
	["1"] = "game.FestivalActivities.FestivalActivitiesShareNode",--分享
	["2"] = "game.FestivalActivities.FestivalActivitiesQuestionNode",--答题
	["3"] = "game.FestivalActivities.FestivalActivitiesHeroNode",--英雄
	["4"] = "game.FestivalActivities.FestivalActivitiesLotteryNode",--抽奖
	["5"] = "game.FestivalActivities.FestivalActivitiesMonsterNode",--打怪
	["6"] = "game.FestivalActivities.FestivalActivitiesRankRwdsNode",--杀戮之王
	["7"] = "game.FestivalActivities.FestivalActivitiesVisitNode", -- 拜访
	["8"] = "game.FestivalActivities.FestivalActivitiesDonateNode", -- 捐献
	["9"] = "game.FestivalActivities.FestivalActivitiesLuckyDogsNode",--幸运锦鲤
	["10"] = "game.FestivalActivities.FestivalActivitiesDragonGoldNode",--巨龙金币赏金
	["11"] = "game.FestivalActivities.FestivalActivitiesDragonCaveNode",--巨龙巢穴
	["12"] = "game.FestivalActivities.FestivalActivitiesRecruitmentNode",--招募(战友集结)
	["13"] = "game.FestivalActivities.FestivalActivitiesBankNode",--银行存款
	-- ["14"] = "game.FestivalActivities.FestivalActivitiesMakexxxNode",--制作xxx...
	["14"] = "game.activity.RamadanActivity.RamadanMakePilafNode",	--新版手抓饭
	
	["15"] = "game.FestivalActivities.FestivalActivitiesBattlePassNode",--勇士状令(battle pass)
	["16"] = "game.FestivalActivities.FestivalActivitiesRoseCollectNode",--玫瑰花收集进度
	["17"] = "game.FestivalActivities.FestivalActivitiesKillMonsterNode",--极速杀怪
	["18"] = "game.FestivalActivities.FestivalActivitiesAllianceBossNode",--联盟boss
	["19"] = "game.FestivalActivities.FestivalActivitiesBlessNode",--樱花树
	["20"] = "game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerNode", -- 呼朋唤友
	["21"] = "game.FestivalActivities.FestivalActivitiesVoidBattlefieldNode", -- 虚空战场
	["22"] = "game.FestivalActivities.FestivalActivitiesVoidDonateNode", -- 虚空精灵
	["23"] = "game.activity.KingdomWar.KingdomWarExpedition", -- 王国远征
	["24"] = "game.FestivalActivities.FestivalActivitiesDiceNode", -- 扔骰子
	["25"] = "game.FestivalActivities.FestivalActivitiesAllianceRecallNode", --联盟召回 战友招募子活动 较特殊
	["26"] = "game.FestivalActivities.FestivalActivitiesBossGodzilaNode", --哥斯拉世界Boss
	["27"] = "game.FestivalActivities.Favorability.FavorabilityNode", --异国旅人 好感度
	["28"] = "game.FestivalActivities.FestivalActivitiesMonsterTeamNode", --【Awen】怪物大军攻城
	["29"] = "game.FestivalActivities.FestivalActKingdomTransNode",--王国远征军
    ["30"] = "game.FestivalActivities.FestivalActivitiesOnlineRewardNode",--在线领奖
    ["31"] = "game.FestivalActivities.FestivalActivitiesWishNode",--周年许愿
    ["32"] = "game.FestivalActivities.FestivalActivitiesFiveAnniversaryBlessNode",--周年祝福
	["33"] = "game.FestivalActivities.FiveAnniversary.FestivalActCakeWarNode",--蛋糕大战
	["34"] = "game.FestivalActivities.FestivalActivitiesKingdomSuperCampNode", -- 王国演武(超级营地)
	["35"] = "game.FestivalActivities.FestivalActivitiesAnniversaryHistoryNode", -- 周年历程
	["36"] = "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainNode",--金币喷泉
	["37"] = "game.FestivalActivities.FiveAnniversary.FestivalActGiftWarNode",--礼物大作战

	["38"] = "game.FestivalActivities.FiveAnniversary.FestivalActBallloonWarNode",--气球大作战	
	["39"] = "game.FestivalActivities.FestivalActivitiesAnswerQuestionRaceNode", -- 全民答题大赛
	["40"] = "game.FestivalActivities.FestivalActRedPacketNode", --红包大作战
	["41"] = "game.FestivalActivities.FestivalActivitiesBanquetNode", -- 犒赏三军
	["42"] = "game.FestivalActivities.moonCakeDay.FestivalActMakeMoonCakeNode", -- 花好月圆
	--["44"] = "game.activity.SamuraiShodown.LanternBoxLotteryNode", -- 魂之宝箱
	["44"] = "game.FestivalActivities.FestivalActivitiesLotterySFNode", -- 春节抽奖活动
	["45"] = "game.FestivalActivities.WriteLetters.FestivalActWriteLettersNode", -- 感恩谢礼
	["46"] = "game.FestivalActivities.luckyDraw.FestivalLuckyDrawBaseNode", --宝箱抽奖
	["47"] = "game.FestivalActivities.FestivalActQuicklyKillMonsterNode", -- 天罗地网--极速杀怪
	["48"] = "game.FestivalActivities.FestivalActHeroComeNode",--英雄再临
	["49"] = "game.activity.RamadanActivity.FestivalActMakeDumplingsNode",	--包饺子
	["50"] = "game.FestivalActivities.FestivalActGiftBoxNode",--天降礼盒
	["51"] = "game.FestivalActivities.FestivalActJumpTipNode",--活动跳转提示
	["52"] = "game.FestivalActivities.FestivalActScoreProgressNode",--积分进度活动
	["53"] = "game.FestivalActivities.FestivalActBellNode",--敲钟活动
    ["54"] = "game.FestivalActivities.FestivalActWorldCupNode",--激战CoK世界杯
	["55"] = "game.FestivalActivities.FestivalActVisiteSiteNode",--拜访古迹
	["56"] = "game.FestivalActivities.FestivalActJumpScoreNode",--传奇之路 ---- 积分进度 + 跳转  + 广告图 + 积分描述 +描述
	["57"] = "game.FestivalActivities.FestivalActivitiesCallTreasureNode",--召宝活动
	["58"] = "game.FestivalActivities.FestivalActivitiesFoXiaoBattleNode",--拂晓作战活动
	["59"] = "game.FestivalActivities.FestivalActEasterEggsNode",--开箱子-复活节彩蛋
	["60"] = "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadNode",-- 佣兵小队
	["61"] = "game.FestivalActivities.TreasureForest.FestivalActivitiesDiceNodeNew",--珍宝森林
	["62"] = "game.FestivalActivities.FestivalActivitiesRomanceInSkyNode",--天降烂漫

	["64"]= "game.FestivalActivities.SixAnniversary.FestivalActPuzzleNode",--拼图活动
	["65"]= "game.FestivalActivities.SixAnniversary.FestivalActFireworksNode",--烟花活动
	["66"]= "game.FestivalActivities.SixAnniversary.FestivalActJoyForCompeteNode",--欢乐争霸
	["67"]= "game.FestivalActivities.SixAnniversary.FestivalActDrawSwordNode",--拔出石中剑
	["68"]= "game.FestivalActivities.FestivalActMatchNode",--凯旋巡礼
	["69"]= "game.FestivalActivities.FestivalActCollectorNode",--收藏家
	["70"]= "game.FestivalActivities.FestivalActDawnTavernNode",--黎明酒馆
	["71"]= "game.FestivalActivities.FestivalActDragonNode",--昔日巨龙王者
	["72"]= "game.FestivalActivities.FestivalActGroupBuyNode",--皮肤团购（鸡腿小屋）
	["73"]= "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallNode",--欢乐碎碎球
    ["74"]= "game.FestivalActivities.FestivalActivitiesBargainKingNode",--砍价王
}
local actId2File = {
	["57532"] = "game.FestivalActivities.FestivalActJumpScoreNode1",
	--["57450"]= "game.FestivalActivities.FestivalActivitiesLotteryMohuNode", --魔壶的动画
	["57450"]= "game.FestivalActivities.FestivalActLotteryBloodRoseNode",--血色蔷薇
	["57611"] = "game.FestivalActivities.FestivalActHitDesignerNode",--打策划活动
	["57719"] = "game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallNodeNew",
}

function FestivalActivitiesMainView:ctor(festivalId, ccb_ui, resName)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	if self.festivalCtl:isFestivalUseNewUI2(festivalId) then
		default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMainView_v2_ui"
		self.beNewTypeCell = true
	end
	resName = resName or CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", festivalId, "dynamicRes")
	if resName then
		local flag = CCLoadSprite:call("loadDynamicResourceByName", resName)
		if not flag then
			ccb_ui = nil
		end
	end
	--国家 界面标题资源加载
     local config = self.festivalCtl:getCountryAnimationConfig() 
	if config  then
		--有新地区的资源		
		--local resname = "MoonCakeDay_face"
		
		CCLoadSprite:call("loadDynamicResourceByName",config.dynamicRes)
	end

	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.festivalId = festivalId
	self.actNodeList = {}
	self.actId2File = actId2File
	self:initBase()
end

function FestivalActivitiesMainView:initTableViewByOwner()
	local cell_ccb_name
	if self.beNewTypeCell then
		cell_ccb_name = "FestivalActivitiesMainCell_v2"
	else
		cell_ccb_name = "FestivalActivitiesMainCell"
	end
	local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:createView(self.ui, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell", 0, 4, cell_ccb_name)
end

function FestivalActivitiesMainView:create(festivalId, ccb_ui, resName)
	local view = FestivalActivitiesMainView.new(festivalId, ccb_ui, resName)
	if view:initView() then return view end
end

function FestivalActivitiesMainView:initView( )
	if FunOpenController:isUnlock("act_theme", true) then
		return true
	end
	return false
end

--是否过滤掉对应actId活动
--COK-1511 【活动】血色蔷薇界面移植-前端
--如果其activity_panel配置表中 57467 中 entrance 为1 则显示在日常中
--如果为nil或者0，则显示在主题月页签中（为做兼容，只对1进行判定）
function FestivalActivitiesMainView:filterLotteryBloodRose( actId )
	local isOpen =   CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "entrance")
	if actId == "57450"  and isOpen == "1" then -- 这里有啥问题？
		return true
	end
    
	if actId == "57513"  and isOpen == "1" then  --这里可能有坑 先按照之前的写 传奇之路
		return true
	end
	-- if isOpen and isOpen == "1" then
	-- 	-- body
	-- 	return true
	-- end
	return false
end

function FestivalActivitiesMainView:initBase( )
	self.isPad = CCCommonUtilsForLua:call("isIosAndroidPad") 
	if self.isPad then self.ui.m_root:setScale(2 / 2.4) end
	
	
	local festivalData = self.festivalCtl:getFestivalConfigById(self.festivalId)
   
	-- 活动标题
	self.ui.m_titleLbl:setVisible(true)
	self.ui.m_titleLbl:setString(getLang(festivalData.headline))
	if self.ui.m_nodeInfoBtn then
		self.ui.m_nodeInfoBtn:setVisible(false)
	end
	local sourceData = {}
	local actData = festivalData.activity_id or {}
	local actTypes = festivalData.activity_type or {}
	local titles = festivalData.title
	local subTitles = festivalData.subtitle

	--开关打开才显示活动
	--联盟召回活动得有联盟
	self.actIds = {}
	self.actTypes = {}
	self.titles = {}
	self.subTitles = {}
	for index, actId in ipairs(actData) do
		if self.festivalCtl:isActivityFunOpenById(actId) then
			if atoi(actTypes[index]) == FESTIVAL_ALLIANCE_RECALL_TYPE then
				if GlobalData:call("getPlayerInfo"):call("isInAlliance") then 
					table.insert(self.actIds, actId)
					table.insert(self.actTypes, actTypes[index])
					table.insert(self.titles, titles[index])
					table.insert(self.subTitles, subTitles[index])
				end
			else
				table.insert(self.actIds, actId)
				table.insert(self.actTypes, actTypes[index])
				table.insert(self.titles, titles[index])
				table.insert(self.subTitles, subTitles[index])
			end
		end
	end

	local cellIndex = -1
	for index, actId in ipairs(self.actIds) do
		if self.festivalCtl:isActivityOpenById(actId) then
			self.m_actId = actId
			self.m_actType = atoi(self.actTypes[index])
			cellIndex = index
			break
		end
	end

	--读取血色蔷薇是否在活动面板中显示，如果为1，则显示在日常中
	--self.showLotteryBloodRose = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57450", "entrance")
	
	local function select(cell)
        --wtf 刷新的时候重新赋值
        if self.m_actId == cell:getActId() then
            self.lastCell = cell
            return true
        else
            return false
        end
    end

	for i = 1, #self.actIds  do 
		table.insert(sourceData, { 
			index = i,
			actId = self.actIds[i], 
			actType = self.actTypes[i],
			title = self.titles[i] or "",
			date = self.subTitles[i] or "",
			selectCb = select
		})
	end

	table.sort(sourceData, function(a, b)
		local stateA = self.festivalCtl:getActivityState(a.actId)
		local stateB = self.festivalCtl:getActivityState(b.actId)
		if stateA == stateB then
			return a.index < b.index
		else
			return stateA < stateB
		end
	end)

	dump(sourceData,"sourceData-------")

	for i,v in pairs (sourceData) do
		if self:filterLotteryBloodRose(sourceData[i].actId) then
			table.remove(sourceData, i)
		end
	end

	self.sortedActIds = {}
	for i = 1, #sourceData do
		self.sortedActIds[#self.sortedActIds + 1] = sourceData[i].actId
	end
	for i = 1, #self.sortedActIds do
		if self.sortedActIds[i] == self.m_actId then
			cellIndex = i
			break
		end
	end

	self.ui:setTableViewDataSource("m_listTableView", sourceData)
	self.lastCell = self.ui.m_listTableView:cellAtIndex(cellIndex - 1)

	self.m_listWidth = self.ui.m_listNode:getContentSize().width
	self.m_cellWidth = 180
	if self.lastCell then
		self.m_cellWidth = self.lastCell:getContentSize().width
	end	

	--添加界面图、动画、特效
   local animationConfig= self.festivalCtl:getCountryAnimationConfig()
  
   local animationStr = animationConfig ==nil and CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", self.festivalId, "uiAnimation") or animationConfig.uiAnimation
   local effectStr =  animationConfig ==nil and CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", self.festivalId, "uiEffect") or animationConfig.uiEffect
   local pictureStr = animationConfig == nil and CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", self.festivalId, "uiPicture") or animationConfig.uiPicture

  
  -- animationStr =  "sk_titleSpine_india.atlas;titleSpine_india.json;renwu;m_picAfterEffNode;-20,-50"
   
	self:addAnimation(animationStr)
    self:addEffect(effectStr)
    self:addPicture(pictureStr)
    self:setTitleLabel(self.festivalId)
   	
end

function FestivalActivitiesMainView:onTipClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.helpTip))
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesMainView:updateHelpBtn()
	if self.ui.m_nodeInfoBtn then
		dump(self.m_actId, "helpTip++++")
		self.helpTip = nil
		local helpTip = self.festivalCtl:getActHelpInfo(self.m_actId)
		dump(helpTip, "helpTip++++2")
		if helpTip and helpTip ~= "" then 
			self.helpTip = helpTip
			self.ui.m_nodeInfoBtn:setVisible(true)
		else
			self.ui.m_nodeInfoBtn:setVisible(false)
		end
	end
end

function FestivalActivitiesMainView:setActFile(actId, actFile)
	self.actId2File[tostring(actId)] = actFile
end

function FestivalActivitiesMainView:tableCellTouched(tab, cell)
    if cell then
        local actId = cell:getActId()
        local actType = atoi(cell:getActType())

        if self.festivalCtl:isActivityOpenById(actId) then
			self.m_actId = actId
			self.m_actType = actType
			self:updateUI()

			if self.lastCell then self.lastCell:unSelect() end
			self.lastCell = cell
			cell:select()

			for i = 1, #self.sortedActIds do
				if self.sortedActIds[i] == self.m_actId then
					self:setListTableOffset(i)
					break
				end
			end
			dump("postNotification MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED+++")
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(actId), "activityId")

			CCSafeNotificationCenter:call("postNotification", MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED,dict)
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
		end
    end
    self:updateHelpBtn()
end

function FestivalActivitiesMainView:openActivityById(actId)
	local actId_ = tostring(actId) or ""
	if self.festivalCtl:isActivityOpenById(actId_) then
		for i = 1, #self.sortedActIds do
			self:setListTableOffset(i)
			local cell = self.ui.m_listTableView:cellAtIndex(i - 1)
			if cell and cell:getActId() == actId_ then
				self:tableCellTouched(nil, cell)
				break
			end
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end
end

function FestivalActivitiesMainView:setListTableOffset(index)
	local index_ = tonumber(index) or 0
	if 1 <= index_ and index_ <= #self.actIds and #self.actIds >=3 then --大于两个cell以后再做偏移
		local offsetX = (self.m_listWidth - self.m_cellWidth) / 2 - (index_ - 1) * self.m_cellWidth -- 默认居中
		if index_ == 1 then
			offsetX = 0 - (index_ - 1) * self.m_cellWidth -- 第一个靠左
		elseif index_ == #self.actIds then
			offsetX = self.m_listWidth - index_ * self.m_cellWidth -- 最后一个靠右
		end
		self.ui.m_listTableView:setContentOffset(cc.p(offsetX, 0))
	end
end

function FestivalActivitiesMainView:pushPop()
	self:retain()
    PopupViewController:call("removePopupView", self)
    PopupViewController:call("pushPop", self, true)
    self:release()
end

function FestivalActivitiesMainView:updateUI()
	Dprint("FestivalActivitiesMainView:updateUI", self.m_actId)

	if not self.m_actId then return end

	for _, actNode in pairs(self.actNodeList) do
		actNode:setVisible(false)
	end

	local node = self.actNodeList[tostring(self.m_actId)]
	if node then
		node:setVisible(true)
		if node.showFunc then node:showFunc() end
	else
		-- 一个节日活动可以支持多个同类型活动 故用Id来判断是否有继承类
		local actFile = self.actId2File[tostring(self.m_actId)] and self.actId2File[tostring(self.m_actId)] or default_type2actFile[tostring(self.m_actType)]
		local actNode = Drequire(actFile):create(self.m_actId)
		self.ui.m_listNode:addChild(actNode)
		self.actNodeList[tostring(self.m_actId)] = actNode
		if actNode.showFunc then actNode:showFunc() end
	end
    self:updateHelpBtn()
end

function FestivalActivitiesMainView:onEnter()
	self:updateUI()
	local function callback1(pObj) self:pushPop(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
	local function callback2(pObj)
		local tbl = dictToLuaTable(pObj)
		self:openActivityById(tbl.activityId)
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_OPEN_ACTIVIY")
	
	local function callback3(pObj) self:call("closeSelf") end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_FESTIVAL_ACTIVITIES_CLOSE")
end

function FestivalActivitiesMainView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_PUSHPOP") 
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_OPEN_ACTIVIY")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_CLOSE")
end

function FestivalActivitiesMainView:onClickClose()
	self:call("closeSelf")
end

function FestivalActivitiesMainView:addEffect(str)
	--local str = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities" ,festivalId, "uiEffect")
    --上部分特效
    local effectStr = string.split(str,"||")
    for i=1,#effectStr do
    	local particlesParams = {tblParticles = {},tblPositions = {},isCreateNewParNode  = true}
      
    	local params = string.split(effectStr[i],";")
      
		if #params > 2 then
			if nil == self.ui[params[3]] then
				return
			end
	    	--粒子名字
	    	local particles = string.split(params[1],",")
	    	 for i=1,#particles do
	    	 	table.insert(particlesParams.tblParticles,particles[i])
	    	 end
	    	 --粒子位置
	    	 local posStr = string.split(params[2],"|")
	    	 for i=1,#posStr do
	    	 	 local  pos = string.split(posStr[i],",")
		          if #pos > 1 then
		          	table.insert(particlesParams.tblPositions,cc.p(pos[1],pos[2]))
		          end           
	    	 
	    	 end    	
	    	
	    	 self.ui[params[3]]:addChild(createParticlesNode(particlesParams))
	    	
	       
	    end
    	
    end

 

end
function FestivalActivitiesMainView:setTitleLabel( festivalId )
	local str = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", festivalId, "uiTitle")
    --local str = "0,272|30|255,204,102"
		
	local data = string.split(str,"|")

	if #data >= 3 then
		if data[1] then
			local pos = string.split(data[1],",")
			if #pos > 1 then
				self.ui.m_titleLbl:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
			end
		end

		
	     self.ui.m_titleLbl:setSystemFontSize(tonumber(data[2]))
         if #data[3] then
         	local color = string.split(data[3],",")
         	if #color > 2 then
         		 self.ui.m_titleLbl:setColor(cc.c3b(tonumber(color[1]), tonumber(color[2]), tonumber(color[3])))
         	end       	

         end
	    
	end
	
end

function FestivalActivitiesMainView:addAnimation(str)
	--local spineStr1 = spineStr == nil and "uiAnimation" or spineStr
    --local str = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", festivalId, spineStr1)
    --local str = "sk_titleSpine.atlas;titleSpine.json;animation;m_picBeforeEffNode;0,-230|sk_titleSpine1.atlas;titleSpine1.json;animation;m_picAfterBgfNode;0,-250"
		
	local ani = string.split(str,"|")
		
	for i=1,#ani do
		local aniParam = string.split(ani[i],";")
		
		if #aniParam >3 then
			local animation = self:createAnimation(aniParam[1],aniParam[2],aniParam[3])
			if animation then
				if nil == self.ui[aniParam[4]] then
					return
				end
				local node = animation
				if CCCommonUtilsForLua:isIosAndroidPad() then
					node = cc.Node:create()
					node:addChild(animation)
					node:setScaleY(0.65)
				end
				self.ui[aniParam[4]]:addChild(node)
				local pos = string.split(aniParam[5],",")
				if #pos > 1 then
					animation:setPosition(pos[1],pos[2])	
				end	
				if aniParam[6] then
					animation:setScale(tonumber(aniParam[6]))	
				end
			end					
		end
		
	end
end

function FestivalActivitiesMainView:addPicture(str)	
--"BG_Godzilla_head_4;0,-10;m_picAfterEffNode|BG_Godzilla_head_3;0,-10;m_picAfterEffNode|BG_Godzilla_head_1;-242,40;m_picAfterEffNode|BG_Godzilla_head_2;185,-77;m_picAfterEffNode|BG_Godzilla_bottom;0,0;m_downNode"	
	--local str = CCCommonUtilsForLua:call("getPropByIdGroup","festival_activities", festivalId, "uiPicture")
	--local str = "titleDI;0,-80;m_picAfterEffNode"
	local pictureNames = string.split(str,"|")
	for i=1,#pictureNames do
		local picParams = string.split(pictureNames[i],";")
		if #picParams >2 then
			if nil == self.ui[picParams[3]] then
				break
			end
			local pic_name = picParams[1]
			if string.find(pic_name, ".png") == nil then
    			pic_name = pic_name..".png"
    		end
			local sf = CCLoadSprite:call("getSF", pic_name)
			if sf then
				local pic = CCLoadSprite:createSprite(pic_name)	
				pic:setAnchorPoint(ccp(0.5,0))			
				self.ui[picParams[3]]:addChild(pic)
				local pos = string.split(picParams[2],",")
				if #pos > 1 then
					pic:setPosition(pos[1],pos[2])	
				end	
			end					
		end		
	end
end

function FestivalActivitiesMainView:createAnimation( fileName,josnName,aniName )
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

	local json = rootPath .. josnName
	local atlas = rootPath .. fileName

	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		 dump(animationObj,"RamadanMainView:createAnimation")
		if animationObj then          
			animationObj:setAnimation(0, aniName, true)
			return animationObj
		end
	end

	return nil
end

return FestivalActivitiesMainView
