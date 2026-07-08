local TournamentControllerInst = TournamentControllerInst
local RacingExchange = class("RacingExchange", function()
    return PopupBaseView:create()
end)

function RacingExchange:ctor()

end
   
function RacingExchange:create(switchIdx,ctr)
	TournamentControllerInst = ctr
    local view = RacingExchange.new()
    Drequire("game.tournament.RacingExchange_ui"):create(view, 0)
    if view:initView(switchIdx) then return view end
end

function RacingExchange:updateView()
	local curCoin = TournamentControllerInst:getCurrentRaceData("curCoin")
	self.ui.m_text1:setString(CC_CMDITOA(atoi(curCoin)))
end

function RacingExchange:playClickEffect()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingExchange:onEnter()
	self:setTitleName(getLang("620048"))
	registerScriptObserver(self, self.updateView, "ladder_data_change")
	registerScriptObserver(self, self.updateStoreCd, "ladder_data_store_cd_change")
	if GlobalDataCtr.checkIsGreenServer() then
		self:onEnterFrame()
		self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
	end
end

function RacingExchange:onExit()
	unregisterScriptObserver(self, "ladder_data_change")
	if GlobalDataCtr.checkIsGreenServer() then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
end

function RacingExchange:onEnterFrame()
	if GlobalDataCtr.checkIsGreenServer() 
	and self.storeCd > 0 
	and self.tab == 1 then
		local leftTime = math.max(self.storeCd - getTimeStamp(), 0)
		self.ui.m_timeLabel:setString(getLang("102164") .. CC_SECTOA(leftTime))
	end
end

function RacingExchange:updateStoreCd()
	self.storeCd = self.storeNode:getRefreshTime()
end

function RacingExchange:initView(switchIdx)
	self.viewSize = self.ui.m_listNode:getContentSize()
	self.tab = 0
	self.storeCd = 0

	self:updateView()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_storeBtn, getLang("620075"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_skillBtn, getLang("620076"))

	switchIdx = switchIdx or 1
	if switchIdx == 1 then
		self:onClickStore()
	else
		self:onClickSkill()
	end
    return true
end

function RacingExchange:onClickStore()
	self:playClickEffect()
	self.tab = 1
	self.ui.m_timeLabel:setVisible(GlobalDataCtr.checkIsGreenServer())
	if self.storeNode then
		self.storeNode:setVisible(true)
	else
		self.storeNode = Drequire("game.tournament.RacingExchangeStoreNode"):create(self.viewSize, TournamentControllerInst, {fromRacingExchange = true})
		self.ui.m_listNode:addChild(self.storeNode)
	end

	if self.skillNode then self.skillNode:setVisible(false) end
	self.ui.m_storeBtn:setEnabled(false)
	self.ui.m_skillBtn:setEnabled(true)
end

function RacingExchange:onClickSkill()
	self:playClickEffect()
	self.tab = 2
	self.ui.m_timeLabel:setVisible(false)
	if self.skillNode then
		self.skillNode:setVisible(true)
	else
		self.skillNode = Drequire("game.tournament.RacingExchangeSkillNode"):create(self.viewSize,TournamentControllerInst)
		self.ui.m_listNode:addChild(self.skillNode)
	end

	if self.storeNode then self.storeNode:setVisible(false) end
	self.ui.m_storeBtn:setEnabled(true)
	self.ui.m_skillBtn:setEnabled(false)
end

return RacingExchange