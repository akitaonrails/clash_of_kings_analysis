local AllianceDuelBattleFieldView = class("AllianceDuelBattleFieldView",
	function()
		return PopupBaseView:create()
	end
)

AllianceDuelBattleFieldView.__index = AllianceDuelBattleFieldView

function AllianceDuelBattleFieldView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_face")
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_1_face")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local view = AllianceDuelBattleFieldView.new()
	Drequire("game.AllianceDuel.AllianceDuelBattleFieldView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelBattleFieldView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_params = params
	self.st = 0
	self.m_secDetectCd = 0
	self.can_op_castle = "1"
	self.can_exchange = false
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_duel_tv") then
        self.ui.m_tipBtn:setVisible(true)
    end
	self:updateView(params)
	return true
end

function AllianceDuelBattleFieldView:addMapView(params)
	self.ui.m_layerChatMap:removeAllChildren()
	self.ui.m_layerNoInfoMap:removeAllChildren()
	local mapParent = self.ui.m_layerChatMap
	if params.battlePeriod == self.adCtrl.m_battlePeriod.preMarch then
		mapParent = self.ui.m_layerNoInfoMap
	end
	self.ui.m_nodeChat:setVisible(true)
	
	local scrollViewSize = mapParent:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	scrollView:setBounceable(false)
	mapParent:addChild(scrollView)

	self.m_mapNode = Drequire("game.AllianceDuel.AllianceDuelBattleFieldMapNode"):create(params)
	local scrollContentHeight = self.m_mapNode:getContentSize().height
	local offsetY = scrollContentHeight/2 + 200

	-- 提前布局期只能看到自己半场，战场布局期和战争准备期用云遮挡
	if params.battlePeriod == self.adCtrl.m_battlePeriod.preMarch then 
		scrollContentHeight = offsetY
	else
		offsetY = scrollContentHeight/2
	end
	
	scrollView:addChild(self.m_mapNode)
	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height/2 - offsetY))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end
	self.enemyViewOffsetY = scrollViewSize.height - scrollContentHeight
	self.scrollView = scrollView
end

function AllianceDuelBattleFieldView:updateView(tbl)
	self:addMapView(tbl)
	if tbl.battlePeriod < self.adCtrl.m_battlePeriod.calc then
		self.ui.m_nodeDataCompare:setVisible(false)
		if tbl.phase == "uff_march" then -- 战场布局期
			self.m_updateStr = self.adCtrl:getFightPeriodDes("uff_march")
			self.ui.m_nodeDetect:setVisible(tbl.inspect == "1")
			self.ui.m_nodeDetectCd:setVisible(true)
			self.ui.m_nodePlayBack:setVisible(true)
		elseif tbl.phase == "uff_simulate" then -- 战争准备期
			self.ui.m_nodeReport:setVisible(false)
			self.m_updateStr = self.adCtrl:getFightPeriodDes("uff_simulate")
		elseif tbl.phase == "uff_fight" then -- 战争期
			self.m_updateStr = self.adCtrl:getFightPeriodDes("uff_fight")
			self.ui.m_nodeDataCompare:setVisible(true)
		end 
		
		self.m_startTime = tonumber(tbl.start) or 0
		self.m_duration = tonumber(tbl.duration) or 0
		self:update(1)
	elseif tbl.battlePeriod == self.adCtrl.m_battlePeriod.playBack then -- 回放
		self.ui.m_nodeDataCompare:setVisible(true)
		self.ui.m_nodeSpeed:setVisible(true)
		self.m_speedTime = 0
		self.m_battleAniSpeed = 1

		self.bmLabel = cc.LabelBMFont:create('x', "pve_fnt_title.fnt")
		self.bmLabel:setColor(cc.c3b(255,255,255))
		self.bmLabel:setScale(0.6)
		self.ui.m_nodeSpeed:addChild(self.bmLabel)
		self:setSpeedInfo()
	end

	self.ui.m_lblBattleRound:setString(getLang("140268", self.adCtrl.m_curRound))

	-- 提前布局期没有对战信息
	if tbl.battlePeriod == self.adCtrl.m_battlePeriod.preMarch then 
		self.ui.m_nodeReport:setVisible(false)
		self.ui.m_layerNoInfoMap:setVisible(true)
		self.ui.m_nodePreMarch:setVisible(true)
		self.ui.m_nodeVsInfo:setVisible(false)
		self.ui.m_layerChatMap:setVisible(false)
	else
		self:setVsInfo(tbl)
	end

	-- tv期屏蔽按钮
	if tbl.tvPeriod and tbl.tvPeriod == 1 then
		self.ui.m_nodeReport:setVisible(false)
		self.ui.m_tipBtn:setVisible(false)
	end
end

-- 设置对战信息
function AllianceDuelBattleFieldView:setVsInfo(tbl)
	local vsConfig = {
		{name = "COK_ROBBOT", banner = "", castleNum = 24, killNum = 0, sid = 1},
		{name = "COK_ROBBOT", banner = "", castleNum = 24, killNum = 0, sid = 1},
	}
	if tbl.m_aInfo and tbl.m_aInfo ~= "" then
		local data = utils.jsonDecode(tbl.m_aInfo)
		vsConfig[1].name = data.name
		vsConfig[1].banner = data.cty
		vsConfig[1].sid = math.max(0, tonumber(tbl.m_sid) or 1)
	end
	if tbl.o_aInfo and tbl.o_aInfo ~= "" then
		local data = utils.jsonDecode(tbl.o_aInfo)
		vsConfig[2].name = data.name
		vsConfig[2].banner = data.cty
		vsConfig[2].sid = math.max(0, tonumber(tbl.o_sid) or 1)
	end
	for i=1, #vsConfig do
		local name = string.format("%s(#%s)", vsConfig[i].name, vsConfig[i].sid)
		self.ui["m_lblAllianceName" .. i]:setString(name)
		self.ui["m_lblKill" .. i]:setString(vsConfig[i].killNum or "")
		-- 国旗
		local banner = vsConfig[i].banner
		if banner == nil or banner == "" or banner == "8000" then
			banner = "UN"
		end
		banner = banner .. ".png"
		local cf = CCLoadSprite:call("getSF",banner)
        if nil ~= cf then
			self.ui["m_sprBanner" .. i]:initWithSpriteFrame(cf);
		end

		self:updateOccupyCastleNum(vsConfig[i].castleNum, self.ui["m_progress" .. i])
	end

	if tbl.record then
		self.origin_data = {
			lc = 0, rc = 0, lcw = 0, rcw = 0, lw = 0, rw = 0, lr = 0, rr = 0, lk = 0, rk = 0,
		}
		self.info_tbl = utils.jsonDecode(tbl.record) or {}

	end
end

-- 战斗期和回放期更新要塞数量和杀敌数量
function AllianceDuelBattleFieldView:updateFightPeriodVsInfo(params)
	local tbl = dictToLuaTable(params)
	if tbl and tbl.st then 
		self.st = tonumber(tbl.st)
		if self.st and self.st > 0 then 
			local isGet = false
			for i=1, #self.info_tbl do
				local v = self.info_tbl[i]
				if isGet == false and self.st >= v.st then
					for k, t in pairs (v) do
				        self.origin_data[k] = t
			        end
				end
				if v.st == self.st then
					isGet = true
				end
			end
		end
	end
	self:setKillAndCaslteNum()
end

function AllianceDuelBattleFieldView:setKillAndCaslteNum()
	if self.m_params.myside == "0" then
		self.ui.m_lblKill1:setString(self.origin_data.lk)
		self.ui.m_lblKill2:setString(self.origin_data.rk)
		self:updateOccupyCastleNum(self.origin_data.lc, self.ui.m_progress1)
		self:updateOccupyCastleNum(self.origin_data.rc, self.ui.m_progress2)
	else
		self.ui.m_lblKill1:setString(self.origin_data.rk)
		self.ui.m_lblKill2:setString(self.origin_data.lk)
		self:updateOccupyCastleNum(self.origin_data.rc, self.ui.m_progress1)
		self:updateOccupyCastleNum(self.origin_data.lc, self.ui.m_progress2)
	end
end

-- 更新占领城堡数进度条
function AllianceDuelBattleFieldView:updateOccupyCastleNum(castleNum, sprProgress)
	sprProgress:setScaleX(math.min(2, tonumber(castleNum)/24))
end

-- 设置加速按钮显示
function AllianceDuelBattleFieldView:setSpeedInfo()
	local speedArr = self.adCtrl:getSpeedConfigArr()
	local arrIndex = self.m_speedTime % #speedArr + 1
	self.m_battleAniSpeed = tonumber(speedArr[arrIndex]) or 1
	self.bmLabel:setString("x" .. self.m_battleAniSpeed)
	if self.m_mapNode then
		self.m_mapNode:setAniSpeed(speedArr[arrIndex])
		local dictInfo = CCDictionary:create()
		dictInfo:setObject(CCString:create(self.m_battleAniSpeed), "speed")
		CCSafeNotificationCenter:postNotification("MsgAllianceDuelSpeedUp", dictInfo)
	end
end

-- 侦查动画放完后开始倒计时
function AllianceDuelBattleFieldView:detectEnemyAniCallBack()
	self.m_secDetectCd = self.adCtrl:getDetectiveCd()
	if self.detectBmLabel == nil then 
		self.detectBmLabel = cc.LabelBMFont:create(tostring(self.m_secDetectCd), "pve_fnt_title.fnt")
		self.detectBmLabel:setColor(cc.c3b(255,255,255))
		self.detectBmLabel:setScale(0.6)
		self.ui.m_nodeDetectCd:addChild(self.detectBmLabel)
	else
		self.detectBmLabel:setVisible(true)
	end
end

function AllianceDuelBattleFieldView:setCaslteOpStatus(params)
	local tbl = dictToLuaTable(params)
	self.can_op_castle = tbl.can_op_castle
end

function AllianceDuelBattleFieldView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.updateFightPeriodVsInfo, "MsgAllianceDuelUpdateVsInfoInFight")
	registerScriptObserver(self, self.detectEnemyAniCallBack, "MsgAllianceDuelAfterDetectAni")
	registerScriptObserver(self, self.setCaslteOpStatus, "MsgOpCastle")
	registerScriptObserver(self, self.updateExchangeTroopsStatus, "msgAllianceDuelExchangeTroops")
end

function AllianceDuelBattleFieldView:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	unregisterScriptObserver(self, "MsgAllianceDuelUpdateVsInfoInFight")
	unregisterScriptObserver(self, "MsgAllianceDuelAfterDetectAni")
	unregisterScriptObserver(self, "MsgOpCastle")
	unregisterScriptObserver(self, "msgAllianceDuelExchangeTroops")
end

function AllianceDuelBattleFieldView:update(dt)
	if self.m_startTime and self.m_duration and self.m_updateStr then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = self.m_duration - now + self.m_startTime
		if timeLeft > 0 then
			self.ui.m_lblTime:setString(getLang(self.m_updateStr, CC_SECTOA(timeLeft/1000)))
		else
			if self.m_params.battlePeriod ~= self.adCtrl.m_battlePeriod.playBack 
			and self.m_params.battlePeriod ~= self.adCtrl.m_battlePeriod.preMarch  then
				self.adCtrl:closeViewAndOpenNew(self, timeLeft)
			end
		end
	end

	-- 开始侦查倒计时
	if self.m_secDetectCd and self.detectBmLabel then
		self.m_secDetectCd = self.m_secDetectCd - 1
		if self.m_secDetectCd > 0 then 
			self.detectBmLabel:setString(tostring(self.m_secDetectCd))
		else
			self.detectBmLabel:setVisible(false)
			CCSafeNotificationCenter:postNotification("MsgAllianceDuelDetectEnemyArrangeFinish", nil)
		end
	end
end

function AllianceDuelBattleFieldView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

-- 更新换防状态
function AllianceDuelBattleFieldView:updateExchangeTroopsStatus(params)
	local tbl = dictToLuaTable(params)
	self.can_exchange = (tbl.isBegin == "1")
	self.ui.m_nodeExchangTips:setVisible(self.can_exchange)
	-- 换防时显示的按钮：战报、玩法规则、聊天、侦查、回放、tv，不能点击
end

-- 数据对比
function AllianceDuelBattleFieldView:onClickDataCompare()
	local view = Drequire("game.AllianceDuel.AllianceDuelDataComparisonView"):create(self.m_params, self.st)
	PopupViewController:addPopupView(view)
end

-- 战报
function AllianceDuelBattleFieldView:onClickReport()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	local view = Drequire("game.AllianceDuel.AllianceDuelBattlesView"):create(self.st)
	PopupViewController:addPopupInView(view)
end

-- 玩法规则
function AllianceDuelBattleFieldView:onBtnInfo()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	local params = {}
	params.title = getLang("102271")
	local k9 = self.adCtrl:getAttackAttenuation()
	local k11,k12 = self.adCtrl:getAllianceMemberConfig()
    params.info = getLang("623989", k11, k12, k9) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 聊天
function AllianceDuelBattleFieldView:onClickChat()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	ChatController:call("openChatViewUI", 2)
end

-- 加速
function AllianceDuelBattleFieldView:onClickSpeed()
	self.m_speedTime = self.m_speedTime + 1
	self:setSpeedInfo()
end

-- 侦查
function AllianceDuelBattleFieldView:onClickDetect()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	if self.can_op_castle == "1" then -- 操作己方部队时不能侦查
		local function confirm()
			self.ui.m_nodeDetect:setVisible(false)
			if self.scrollView and self.enemyViewOffsetY then
				self.scrollView:setContentOffset(cc.p(0, self.enemyViewOffsetY))
			end
			self.adCtrl:requestData(self.adCtrl:getMsgStr("enemyArrange"))
		end
		YesNoDialog:show(getLang("624047"), confirm)
	end
end

-- 回放
function AllianceDuelBattleFieldView:onClickPlayBack()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	local view = Drequire("game.AllianceDuel.AllianceDuelBattlesView"):create(-1, 1)
	PopupViewController:addPopupInView(view)
end

-- tv功能
function AllianceDuelBattleFieldView:onTipBtnClick()
	if self.can_exchange then
		LuaController:flyHint("", "", getLang("624063"))   --请点击城池换防
		return 
	end
	local view = Drequire("game.AllianceDuel.AllianceDuelTVView"):create()
	PopupViewController:addPopupInView(view)
end

return AllianceDuelBattleFieldView
