-- 联盟对决主界面，包含休战期，报名期，匹配期，等待期
local AllianceDuelMainView = class("AllianceDuelMainView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDuelMainView.__index = AllianceDuelMainView

function AllianceDuelMainView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_face")
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_1_face")
	CCLoadSprite:call("doResourceByCommonIndex", 509, true)
	local view = AllianceDuelMainView.new()
	Drequire("game.AllianceDuel.AllianceDuelMainView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelMainView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_curState = ""
	self:reloadInfo(params)
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_duel_tv") then
        self.ui.m_tipBtn:setVisible(true)
    end
	self:addAnimationAndParticle()
	
	return true
end

function AllianceDuelMainView:addAnimationAndParticle()
	-- 闪电动画
	local ani = cc.Node:create()
    self.ui.m_nodeAni:addChild(ani)
    local dt = 0.4
    local frameTable = {}
    for i=1,6 do
        local frame = CCLoadSprite:call("loadResource", "ActTrialsAtkLighting_"..tostring(i)..".png")
        frameTable[i] = frame
    end
	local spr = CCLoadSprite:call("createSprite", "ActTrialsAtkLighting_1.png")
	spr:setScale(1.5)
    ani:addChild(spr)
    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, dt)
	local frameAnimate = cc.Animate:create(frameAnimation)
	local seq = cc.Sequence:create(frameAnimate, frameAnimate)
	spr:runAction(seq)
	
	-- 火焰粒子
	require "game.particle.ParticleFireAni"
	local par1 = ParticleFireAni:create()
    self.ui.m_fireNode1:addChild(par1)
    
    local par2 = ParticleFireAni:create()
	self.ui.m_fireNode2:addChild(par2)
end

function AllianceDuelMainView:sendCmdGetData()
	-- GameController:call("getInstance"):call("showWaitInterface")
	self.adCtrl:requestData(self.adCtrl:getMsgStr("info"))
end

-- 添加规则文本
function AllianceDuelMainView:addRuleContent(ruleStr)
	self.ui.m_layerRuleContent:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerRuleContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerRuleContent:addChild(scrollView)

	local k9 = self.adCtrl:getAttackAttenuation()
	local k11,k12 = self.adCtrl:getAllianceMemberConfig()
    local ruleContent = cc.Label:createWithSystemFont(getLang(ruleStr, k11, k12, k9), "Helvetica", 22, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function AllianceDuelMainView:addAllianceInfo(tbl)
	local sourceData = {{has = tbl.m_power or "0", total = tbl.c_power or "0", dialog = "623997"}, -- 联盟战力
						{has = tbl.m_activity or "0", total = tbl.c_activity or "0", dialog = "623998"}, -- 活跃人数
						{has = tbl.m_num or "0", total = tbl.c_num or "0", dialog = "623999"},} -- 联盟人数
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceDuelMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	local function callback1(params)
		self:reloadInfo(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgAllianceDuelInfoCommand")

	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function AllianceDuelMainView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgAllianceDuelInfoCommand")

	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function AllianceDuelMainView:reloadInfo(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelMainView:reloadInfo", 10)
	self.m_curState = tbl.phase
	if self.m_curState == "uf_sleep" then -- 休战期
		self.m_updateStr = "623919"
	elseif self.m_curState == "uf_prepare" then -- 集结期
		self.m_updateStr = "623913"
		self.ui.m_btnFormation:setEnabled(true)
		if tbl.apply == "1" then -- 已报名
			self.ui.m_btnSign:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSign, _lang("623903"))
			CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnSign, ccc3(255, 255, 0))
		else
			self.ui.m_btnSign:setEnabled(true)
		end
	elseif self.m_curState == "uf_match" then -- 匹配期
		self.m_updateStr = "623914"
		self.ui.m_btnFormation:setEnabled(true)
		if tbl.apply == "1" then -- 已报名
			CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnSign, ccc3(255, 255, 0))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSign, _lang("623903"))
		else
			CCCommonUtilsForLua:call('setButtonTitleColor', self.ui.m_btnSign, ccc3(255, 0, 0))
			self.ui.m_lblUnSigned:setVisible(true)
			self.ui.m_lblUnSigned:setString(getLang("623928")) -- 未报名
		end
		if self.adCtrl:isAllianceLeader() then -- 盟主可操作
			self.ui.m_btnSign:setPositionY(95)
			self.ui.m_btnFormation:setPositionY(95)
			self.ui.m_btnNotice:setVisible(true)
			if tbl.canNotice and tbl.canNotice == "1" then
				self.ui.m_btnNotice:setEnabled(true)
			else
				self.ui.m_btnNotice:setEnabled(false)
			end
		end
	elseif self.m_curState == "uf_wait" and tbl.apply == "1" then -- 等待期
		self.ui.m_layerRule:setVisible(false)
		self.ui.m_nodeBtnOp:setVisible(false)
		self.ui.m_layerAllianceInfo:setVisible(false)
		self.ui.m_nodeSelfReward:setVisible(false)
		self.ui.m_nodeReport:setVisible(true)
		self.ui.m_layerFinalInfo:setVisible(true)

		local sourceData, winTimes = self.adCtrl:getAllBattleResultData(tbl)
		local awardTxt1,awardTxt2 = self.adCtrl:getWinTimesAwardDes(winTimes)
		self.ui.m_lblAwardDes2:setString(getLang(awardTxt1))
		self.ui:setTableViewDataSource("m_listFinalTableView", sourceData)

		self.ui.m_sprTxtWin1:setVisible(winTimes>=2)
		self.ui.m_sprTxtLose1:setVisible(winTimes<2)
		self.ui.m_sprTxtWin2:setVisible(winTimes<2)
		self.ui.m_sprTxtLose2:setVisible(winTimes>=2)
		self.m_updateStr = "624048"
	else					
		local updateStrArr = {
			uff_march = self.adCtrl:getFightPeriodDes("uff_march"),
			uff_simulate = self.adCtrl:getFightPeriodDes("uff_simulate"),
			uff_fight = self.adCtrl:getFightPeriodDes("uff_fight"),
			uf_award = "624018",
			uf_wait = "624048",
		}
		self.m_updateStr = updateStrArr[tbl.phase]
		self.m_curState = "uf_sleep"
		self.ui.m_lblUnSigned:setVisible(true)
		self.ui.m_lblUnSigned:setString(getLang("623928")) -- 未报名
	end 

	self:addRuleContent("623989")
	self:addAllianceInfo(tbl)
	self:setAllianceFlag(tbl)
	self.m_startTime = tonumber(tbl.start) or 0
	self.m_duration = tonumber(tbl.duration) or 0
	self:update(1)
end

function AllianceDuelMainView:setAllianceFlag(tbl)
	local myAllianceFlag = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():getCurrentFlag()
	local flag = AllianceFlagPar:call("create", myAllianceFlag)
	flag = tolua.cast(flag, "cc.Node")
	flag:setScale(150/flag:getContentSize().width)
	self.ui.m_nodeFlag1:addChild(flag)

	if tbl and tbl.o_aInfo and tbl.o_aInfo ~= "" then --他人的联盟
		local icon = self:getAllianceIcon(tbl.o_aInfo)
		local flag = AllianceFlagPar:call("create", icon .. ".png")
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(150/flag:getContentSize().width)
		self.ui.m_nodeFlag2:addChild(flag)
	else
		local flag = CCLoadSprite:call("createSprite", "icon_gray_alliance_flag.png")
		self.ui.m_nodeFlag2:addChild(flag)
	end
end

function AllianceDuelMainView:getAllianceIcon(infoStr)
	local icon = "Allance_flay"
	if infoStr ~= "" then
		local tbl = utils.jsonDecode(infoStr)
		icon = tbl.icon
	end
	if icon == "" then
		icon = "Allance_flay"
	end
	return icon
end

function AllianceDuelMainView:removeWaitInterface()
	GameController:call("getInstance"):call("removeWaitInterface")
end

function AllianceDuelMainView:update(dt)
	if self.m_startTime and self.m_duration and self.m_updateStr then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = self.m_duration - now + self.m_startTime
		if timeLeft > 0 then
			self.ui.m_lblTime:setString(getLang(self.m_updateStr, CC_SECTOA(timeLeft/1000)))
		else
			self.adCtrl:closeViewAndOpenNew(self, timeLeft)
		end
	end
end

function AllianceDuelMainView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

-- tv功能
function AllianceDuelMainView:onTipBtnClick()
	local view = Drequire("game.AllianceDuel.AllianceDuelTVView"):create()
	PopupViewController:addPopupInView(view)
end

-- 报名
function AllianceDuelMainView:onClickSign()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("apply"))
end

-- 邮件提醒
function AllianceDuelMainView:onClickNotice()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("notify"))
	-- self.ui.m_btnNotice:setEnabled(false)
end

-- 个人奖励
function AllianceDuelMainView:onClickSelfReward()
	local view = Drequire("game.AllianceDuel.AllianceDuelPersonalRewardView"):create()
	PopupViewController:addPopupView(view)
end

-- 封赏奖励
function AllianceDuelMainView:onClickGiveReward()
	local view = Drequire("game.AllianceDuel.AllianceDuelKingGiftListView"):create(self.m_curState)
	PopupViewController:addPopupInView(view)
end

-- 布阵
function AllianceDuelMainView:onClickFormation()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("march"))
end

-- 战报列表
function AllianceDuelMainView:onClickReport()
	local view = Drequire("game.AllianceDuel.AllianceDuelBattlesView"):create(-1)
	PopupViewController:addPopupInView(view)
end

return AllianceDuelMainView
