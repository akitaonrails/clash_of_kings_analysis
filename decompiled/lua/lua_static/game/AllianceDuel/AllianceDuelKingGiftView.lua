-- 联盟对决盟主封赏界面
local AllianceDuelKingGiftView = class("AllianceDuelKingGiftView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDuelKingGiftView.__index = AllianceDuelKingGiftView

function AllianceDuelKingGiftView:create(params)
	local view = AllianceDuelKingGiftView.new()
	Drequire("game.AllianceDuel.AllianceDuelKingGiftView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelKingGiftView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.ui.m_titleTxt:setString(getLang(params[1].name_new))
	self.ui.m_btnRecord:setEnabled(params[1].curState == "uf_award" or params[1].curState == "uf_wait")
	self.m_showData = params
	self:setViewByTab()
	return true
end

-- 结算期可封赏
function AllianceDuelKingGiftView:sendCmdGetData()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("viewAward"))
end

function AllianceDuelKingGiftView:setViewByTab()
	table.sort( self.m_showData, function(a, b) return tonumber(a.quality) > tonumber(b.quality) end )
	-- dump(self.m_showData, "AllianceDuelKingGiftView:updateView3", 10)
	self:createRewardLayer()
end

function AllianceDuelKingGiftView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgAllianceDuelViewAwardCommand")

	registerScriptObserver(self, self.sendCmdGetData, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelKingGiftView:onExit()
	unregisterScriptObserver(self, "MsgAllianceDuelViewAwardCommand")
	unregisterScriptObserver(self, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelKingGiftView:updateView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelKingGiftView:updateView1", 10)
	if tbl.rewardAry then
		for i=1, #self.m_showData do
			local v = self.m_showData[i]
			for i=1, #tbl.rewardAry do
				if v.id == tbl.rewardAry[i].id then
					v.curNum = tonumber(tbl.rewardAry[i].num) or 0
					if v.curNum >= tonumber(v.limitNum) then
						v.active = 0 
					end
				end
			end
		end		
	end
	self:setViewByTab()
end

function AllianceDuelKingGiftView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function AllianceDuelKingGiftView:onClickRecord()
	local view = Drequire("game.AllianceDuel.AllianceDuelGiveRewardRecordView"):create()
	PopupViewController:addPopupView(view)
end

function AllianceDuelKingGiftView:onClickRule()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9200846") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function AllianceDuelKingGiftView:createRewardLayer()
	self.ui.m_layerReward:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerReward:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
	self.ui.m_layerReward:addChild(scrollView)
	
	local layerCell = cc.Layer:create()
	local addHeight = 0
	for i=1, #self.m_showData do
		local cell = Drequire("game.AllianceDuel.AllianceDuelKingGiftCell"):create()
		cell:refreshCell(self.m_showData[i], i)
		cell:setPositionY(addHeight)
		layerCell:addChild(cell)
		addHeight = addHeight + 10 + cell:getCellHeight()
	end
	layerCell:setContentSize(viewSize.width, addHeight)
	scrollView:addChild(layerCell)
    scrollView:setContentSize(layerCell:getContentSize())
	scrollView:setContentOffset(cc.p(0, viewSize.height - layerCell:getContentSize().height))
end

return AllianceDuelKingGiftView
