-- 联盟对决结算界面
local AllianceDuelBattleResultView = class("AllianceDuelBattleResultView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDuelBattleResultView.__index = AllianceDuelBattleResultView

function AllianceDuelBattleResultView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_face")
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_1_face")
	local view = AllianceDuelBattleResultView.new()
	Drequire("game.AllianceDuel.AllianceDuelBattleResultView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelBattleResultView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_params = params

	if self.m_params.battlePeriod and self.m_params.battlePeriod == self.adCtrl.m_battlePeriod.fight then
		self.m_isInFight = true
	else
		self.m_isInFight = false
	end

	if CCCommonUtilsForLua:isFunOpenByKey("alliance_duel_tv") then
        self.ui.m_tipBtn:setVisible(true)
    end

	self:setView()
	return true
end

function AllianceDuelBattleResultView:setView()
	-- dump(self.m_params, "AllianceDuelBattleResultView:setView", 10);
	self.m_startTime = tonumber(self.m_params.start)
	self.m_duration = tonumber(self.m_params.duration)
	self:update(1)
	self.ui.m_lblSelfPoints:setString(getLang("623946", self.m_params.sumScore))
	local sprResult = ""
	local isWin = 0
	
	if self.m_isInFight then -- 战斗期战斗提前结束后可以看到每场的战况
		if self.m_params.beWin == "1" then
			sprResult = "alliance_duel_victory.png"
			isWin = 1
		else
			sprResult = "alliance_duel_defeated.png"
			isWin = 0
		end

		local info = self.m_params.info
		if info then
			local sourceData = {
				{type = 1, lnum = info.lNum, rnum = info.rNum, maxNum = 24,},-- 人数
				{type = 2, lnum = info.wLNum, rnum = info.wRNum, maxNum = 48,},-- 胜场
				{type = 3, lnum = info.cwLNum, rnum = info.cwRNum, maxNum = 8,},-- 连胜
				{type = 4, lnum = info.rLNum, rnum = info.rRNum, maxNum = 3,} -- 线路
			}
			if self.m_params.myside == "1" then
				for i=1, #sourceData do
					local temp = sourceData[i].lnum
					sourceData[i].lnum = sourceData[i].rnum
					sourceData[i].rnum = temp
				end
			end
			self:setResutlInfo(self.m_params.beWin, sourceData[4])
			self.ui:setTableViewDataSource("m_listTableView", sourceData)
		end
		self:getRewardData()
	else -- 结算期整个三场战斗结束，对比结果
		local sourceData, winTimes = self.adCtrl:getAllBattleResultData(self.m_params)
		local awardTxt1,awardTxt2 = self.adCtrl:getWinTimesAwardDes(winTimes)
		self.ui.m_lblAwardDes2:setString(getLang(awardTxt1))
		self.ui.m_layerFinalInfo:setVisible(true)
		self.ui.m_nodeReward:setVisible(false)
		self.ui.m_nodePlayBack:setVisible(false)
		self.ui.m_layerInfo:setVisible(false)
		self.ui.m_lblResultDes:setVisible(false)
		self.ui:setTableViewDataSource("m_listFinalTableView", sourceData)

		if winTimes >= 2 then
			sprResult = "alliance_duel_victory.png"
			isWin = 1
		else
			sprResult = "alliance_duel_defeated.png"
			isWin = 0
		end
	end

	self.ui.m_sprResult:setSpriteFrame(CCLoadSprite:call("loadResource", sprResult))
	self:setCityParticleAni(isWin)
	self:addAllianceFlag()
end

function AllianceDuelBattleResultView:setCityParticleAni(isWin)
	self.ui.m_nodeResultAni:removeAllChildren()
	local animationName = "deffat"
	local battle_result_par_name1 = "deffat_lizi1.plist"
	local battle_result_par_name2 = "deffat_lizi2.plist"
	local scale1 = 1
	local scale2 = 1.5

	if isWin == 1 then -- 赢了
		animationName = "victory" 
		battle_result_par_name1 = "victory_lizi1.plist"
		battle_result_par_name2 = "victory_lizi2.plist"
		scale1 = 0.7
		scale2 = 1
	end

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local battle_result_par_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name1)
	local battle_result_par_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/" .. battle_result_par_name2)
	battle_result_par_1:setPosition(0, 0)
	battle_result_par_1:setScale(scale1)
	battle_result_par_2:setPosition(0, 0)
	battle_result_par_2:setScale(scale2)
	self.ui.m_nodeResultAni:addChild(battle_result_par_2)

	local json = "lianmengjiesuan.json"
	local atlas = "sk_lianmengjiesuan.atlas"
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, animationName, false)
			animationObj:setPosition(0, 0)
			self.ui.m_nodeResultAni:addChild(animationObj)
		end
	end

	self.ui.m_nodeResultAni:addChild(battle_result_par_1)
end

function AllianceDuelBattleResultView:addAllianceFlag()
	local myAllianceFlag = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():getCurrentFlag()
	local flag = AllianceFlagPar:call("create", myAllianceFlag)
	flag = tolua.cast(flag, "cc.Node")
	flag:setScale(0.8)
	self.ui.m_nodeFlag:addChild(flag)
end

function AllianceDuelBattleResultView:setResutlInfo(isWin, lineData)
	local str = ""
	if math.abs(tonumber(lineData.lnum) - tonumber(lineData.rnum)) == 3 then 
		if isWin == "1" then 
			str = "623938"
		else
			str = "623941"
		end
	else
		if isWin == "1" then 
			str = "623939"
		else
			str = "623940"
		end
	end
	self.ui.m_lblResultDes:setString(getLang(str))
end

function AllianceDuelBattleResultView:onEnter()
	UIComponent:call("showPopupView", 1)
	
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelBattleResultView:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end

	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelBattleResultView:update(dt)
	if self.m_startTime and self.m_duration then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = self.m_duration - now + self.m_startTime
		if timeLeft > 0 then
			local str = "624018"
			if self.m_isInFight == true then
				str = self.adCtrl:getFightPeriodDes("uff_fight")
			end
			self.ui.m_lblTime:setString(getLang(str, CC_SECTOA(timeLeft/1000)))
		else
			self.adCtrl:closeViewAndOpenNew(self, timeLeft)
		end
	end
end

function AllianceDuelBattleResultView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

-- tv功能
function AllianceDuelBattleResultView:onTipBtnClick()
	local view = Drequire("game.AllianceDuel.AllianceDuelTVView"):create()
	PopupViewController:addPopupInView(view)
end

-- 回放
function AllianceDuelBattleResultView:onClickPlayBack()
	local params = {
		period = self.adCtrl.m_battlePeriod.playBack,
		round = self.adCtrl.m_curRound
	}
	self.adCtrl:requestData(self.adCtrl:getMsgStr("view"), params)
end

-- 战报列表
function AllianceDuelBattleResultView:onClickReport()
	local view = Drequire("game.AllianceDuel.AllianceDuelBattlesView"):create(-1)
	PopupViewController:addPopupInView(view)
end

-- 封赏
function AllianceDuelBattleResultView:onClickGiveReward()
	local params = "uf_award"
	if self.m_isInFight == true then
		params = "uff_fight"
	end
	local view = Drequire("game.AllianceDuel.AllianceDuelKingGiftListView"):create(params)
	PopupViewController:addPopupInView(view)
end

function AllianceDuelBattleResultView:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:getRewardData()
	end
end

function AllianceDuelBattleResultView:getRewardData()
	self.rewardId = self.adCtrl:getPersonalPointRewardId(tonumber(self.m_params.sumScore))
	-- self.rewardId = "249319"
	local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    self.m_rewardData = arrayToLuaTable(rwd)
    local count = #self.m_rewardData
	if count == 0 then
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	else
		self:addRewardTable()
	end
end

function AllianceDuelBattleResultView:addRewardTable()
	self.ui.m_nodeTable:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeTable:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
	self.ui.m_nodeTable:addChild(scrollView)
	
	local lineRwNum = 8
	local cellHeight = 70
	local rewardLayer = cc.Layer:create()
	local cellNum = #self.m_rewardData
	local heightNum = math.ceil(cellNum /lineRwNum)
	rewardLayer:setContentSize(cc.size(cellHeight * lineRwNum, cellHeight * heightNum))

	local function creatRewardIcon(data)
		local itemId = data.value.id
		local num = data.value.num
		local type = data.type
		local node = cc.Node:create()
		local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
		node:addChild(spr_bg)
		local goodsNode = cc.Node:create()
		node:addChild(goodsNode)
		local itemData = {}
		if tonumber(type) == RewardTypeConfig.R_EQUIP then
			itemData.type = 1 --装备
		elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
			itemData.type = 2 --龙技能
		else
			itemData.type = 0 --道具
		end
		itemData.itemId = itemId
		itemData.desScale = 1
		itemData.num = num
		LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
			
		local label_spr = CCLoadSprite:createSprite("frame_03.png")
		label_spr:setFlipX(true)   
		label_spr:setAnchorPoint(ccp(1,0))
		label_spr:setPosition(ccp(45,-45))
		CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
		node:addChild(label_spr)
	
		local label1 = CCLabelIF:call("create","")
		label1:call("setString",tostring(num))
		label1:call("setFontSize",20)
		label1:setAnchorPoint(ccp(1,0))
		label1:setPosition(ccp(43,-45))
		node:addChild(label1)
		node:setScale(0.65)
	
		return node
	end

	local dis_x = 45
    local dis_y = rewardLayer:getContentSize().height + cellHeight/2
	for i=1, cellNum  do
		local v = self.m_rewardData[i]
        if i % lineRwNum == 1 then
            dis_x = 45
            dis_y = dis_y - cellHeight 
        end
        local node = creatRewardIcon(v)        
        rewardLayer:addChild(node)
        node:setAnchorPoint(ccp(0, 0))
        node:setScale(0.65)
        node:setPositionX(dis_x)
        node:setPositionY(dis_y)
        dis_x = dis_x + cellHeight   
	end
	
    scrollView:addChild(rewardLayer)
    scrollView:setContentSize(rewardLayer:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - rewardLayer:getContentSize().height))
end

return AllianceDuelBattleResultView
