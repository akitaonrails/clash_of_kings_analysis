-- 竞猜主界面 view
local QuizBetMainView = class("QuizBetMainView",
	function()
		return PopupBaseView:create()
	end
)
QuizBetMainView.__index = QuizBetMainView
local Utils = Drequire('game.formationTrain.utils.Utils')

function QuizBetMainView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "QuizBet_face")
	CCLoadSprite:call("loadDynamicResourceByName", "QuizBet2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local view = QuizBetMainView.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetMainView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function QuizBetMainView:initView()
	self.m_data = {}
	self.qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()
	self.m_tab = 0
	self.endTime = 0
	self:initUi()
	self.initTab = self:getTabByTime()
	self:updateTabTable(self.initTab)

	return true
end

function QuizBetMainView:getTabByTime()
	local tab = 1
	local now = LuaController:call("getWorldTime")
	local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", now)
	local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    local year = tonumber(vec[1])
	local getTime = function (v)
		local month = string.split(v, ".")[1]
		local day = string.split(v, ".")[2]
		local extTime = os.time({year=year,month=month,day=day,hour=0,min=0,sec=0})
		return extTime
	end
	for k, v in ipairs(self.qbCtrl.betDateTbl) do
		local preTime = getTime(v)
		if now < preTime or k == #self.qbCtrl.betDateTbl then
			return k
		else
			local nextTime = getTime(self.qbCtrl.betDateTbl[k+1])
			if now > preTime and now < nextTime then
				return k
			end
		end
	end
	return tab
end

function QuizBetMainView:initUi()
	self.dialogTbl = self.qbCtrl.betDialogTbl[1] or {}
	if not table.isNilOrEmpty(self.dialogTbl) then
		self.ui.m_labelTitle:setString(getLang(self.dialogTbl[1]))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBet, getLang(self.dialogTbl[2]))
	end
	-- self.ui.m_nodeRank:setVisible(self.qbCtrl.betType ~= 2)
	self.ui.m_nodeRank:setVisible(false)
	self.qbCtrl:setItemIcon(self.ui.m_sprCoin, 40)
	self.ui.m_lblItemNum:setString(0)

	self.ani = Utils.createSpine( 'jingcai_title', 'animation' )
	if  self.ani then
		self.ui.m_nodeAni:addChild( self.ani)
	end
end

function QuizBetMainView:updateTabTable(tab)
	if tab == self.m_tab then
		return 
	end
	self.m_tab = tab
	self.perNum = 0
	self.m_choosed = {}
	local betDateTbl = {}
	for k, v in ipairs(self.qbCtrl.betDateTbl) do
		local tmp = {
			dialog = v,
			isChoosed = k == tab,
			isOpenBet = k <= self.initTab,
		}
		table.insert(betDateTbl, tmp)
	end
	if 106 * tab > 640 then
		local offset = ccp(320 - 106 * tab, 0)
		self.ui:setTableViewDataSource("m_tabTableView1", betDateTbl)
		self.ui.m_tabTableView1:setContentOffset(offset)
	else
		self.ui:setTableViewDataSource("m_tabTableView1", betDateTbl)
	end
	
	
	self.qbCtrl:reqGameGambleData(tab)
end

function QuizBetMainView:sucessBet()
	self.qbCtrl:reqGameGambleData(self.m_tab)
end

function QuizBetMainView:updateMainView(tbl)
	self.m_data = tbl.data or {}
	local now = WorldController:call("getInstance"):call("getTime")
	self.canBet = not table.isNilOrEmpty(self.m_data)
	local num = 0
	for k, v in ipairs (self.m_data) do
		if self.initTab == self.m_tab then
			self.endTime = atoi(v.betEndTime)
		end
		self.canBet = self.canBet 
					and now >= atoi(v.gambleStartTime) 
					and now < atoi(v.betEndTime) 
					and v.choose == "-1"
		if v.choose ~= "-1" then
			num = num + 1
		end
	end
	
	for k, v in ipairs (self.m_data) do
		v.canBet = self.canBet
	end
	self.getNum = self.qbCtrl:getItemNumByBets(num)
	self.ui.m_lblItemNum:setString(CC_CMDITOA(self.getNum))
	self.ui.m_btnBet:setEnabled(self.canBet)
	if num > 0 and not self.canBet then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBet, getLang(self.dialogTbl[7]))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBet, getLang(self.dialogTbl[2]))
	end
	self.ui:setTableViewDataSource("m_listTableView2", self.m_data)
end

function QuizBetMainView:updateQuestionView(tbl)
	self.m_choosed[tbl.key] = tbl
	for _, value in pairs(self.m_choosed) do
		for k, v in ipairs(self.m_data) do
			if k == value.key then
				v.choose = value.choose
			end
		end
	end
	local num = table.countKey(self.m_choosed,function ( cur )
		return cur.choose ~= 0 and cur.choose ~=-1
	end)

	self.getNum = self.qbCtrl:getItemNumByBets(num)
	self:showNumAni(self.perNum, self.getNum)
	self.perNum = self.getNum
	local offset = self.ui.m_listTableView2:getContentOffset()
	self.ui:setTableViewDataSource("m_listTableView2", self.m_data)
	self.ui.m_listTableView2:setContentOffset(offset)
end

function QuizBetMainView:showNumAni(num1, num2)
	local circleTime = 10 
	local actionList = {}
	local bN= math.floor((num2 - num1)/(circleTime+1))
	for k=1, circleTime do
		local callBack = function ()
			local str = k == circleTime and num2 or num1 + bN*k
			self.ui.m_lblItemNum:setString(CC_CMDITOA(str))
		end
		local callfunc = cc.CallFunc:create(callBack)
		table.insert(actionList, callfunc)
		table.insert(actionList, cc.DelayTime:create(0.1/2))
	end
	local seq = cc.Sequence:create(unpack(actionList))
	self:stopAllActions()
	self:runAction(seq)
end

function QuizBetMainView:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", self.qbCtrl.betFaqId)
end

function QuizBetMainView:updateTime()
	local now = LuaController:call("getWorldTime")
    local leftTime = self.endTime/1000 - now 
    if leftTime > 0 then
        self.ui.m_nodeTime:setVisible(true)
        self.ui.m_lblTime:setString(getLang("52575089") .. CC_SECTOA(leftTime))
    else
        self.ui.m_nodeTime:setVisible(false)
    end
end

function QuizBetMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgQuizBetMainData", self.updateMainView, self)
	gNotifierCenter:listen("MsgQuizBetMainTabCellSelected", self.updateTabTable, self)
	gNotifierCenter:listen("MsgQuizBetMainQuestionCellSelected", self.updateQuestionView, self)
	gNotifierCenter:listen("MsgQuizBetMainSucessBet", self.sucessBet, self)
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function QuizBetMainView:onExit()
	gNotifierCenter:ignoreScope(self)
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function QuizBetMainView:onClickHistory()
	local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetHistoryView"):create()
	PopupViewController:addPopupView(view)
end

function QuizBetMainView:onClickRank()
	local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetRankView"):create()
	PopupViewController:addPopupView(view)
end

function QuizBetMainView:onClickBet()
	if not table.isNilOrEmpty(self.m_choosed) then
		local function confirm()
			self.qbCtrl:reqGameGambleBet(self.m_choosed)
		end

		local name = CCCommonUtilsForLua:getPropByIdGroup("goods", self.qbCtrl.betItemId, "name")
		local des = getLang(self.dialogTbl[3])
		local view = Drequire("game.CommonPopup.QuizBet.view.QuizBetBetConfirm"):create(confirm, des, getLang(self.dialogTbl[4]), getLang(self.dialogTbl[5]))
		local spr = cc.Sprite:create()
		self.qbCtrl:setItemIcon(spr,40)
		view:setRewardIcon(self.getNum, spr)
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(self.dialogTbl[6]))
	end	
end

return QuizBetMainView
