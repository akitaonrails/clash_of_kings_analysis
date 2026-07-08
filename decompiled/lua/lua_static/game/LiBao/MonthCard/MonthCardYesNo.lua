local YesNoDialogSuper = require("game.CommonPopup.YesNoDialog2")
local MonthCardYesNo = class("YesNoDialog_MultiplyGiftView",YesNoDialogSuper)
function MonthCardYesNo.create(title, content, okCallback, libaoId)
	local view = MonthCardYesNo.new()
	Drequire("game.CommonPopup.YesNoDialog2_ui"):create(view, 0)

	view:initView(title, content, okCallback, libaoId)
  	return view
end

function MonthCardYesNo:onClickBtnCancel(  )
	self:closeSelf()

	if not self:getMgrIns():accessOpenViewFlag() then
		local params = {}
		params.firstViewKey = "integrateMonthCard"
		local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
		PopupViewController:addPopupInView(view)
	end
end

function MonthCardYesNo:getMgrIns(  )
	return require("game.LiBao.MonthCard.MonthCardController").getInstance()
end

function MonthCardYesNo:initView(title, content, okCallback, libaoId)
	YesNoDialogSuper.initView(self,title, content, okCallback)

	local r = {
		{self.ui.m_btnCancel,{self.ui.m_btnOK:getPosition()},getLang("350392")},
		{self.ui.m_btnOK,{self.ui.m_btnCancel:getPosition()},getLang("350391")},
	}

	for _,v in ipairs(r) do
		v[1]:setPosition(cc.p(v[2][1],v[2][2]))
		CCCommonUtilsForLua:setButtonTitle(v[1], v[3])
	end

	local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)

	-- self.m_data
    local itemTblList = LibaoCommonFunc.getGoldItemList(itemData, true)

	local itemStoneData = self:getMgrIns():getReturnPerStoneData()

	local stoneData = table.find(itemTblList, function ( cur )
        if cur.itemId == itemStoneData.itemId then
            return cur
        end
    end)

	local textArr = {
        table.concat({"<s 24><c FFFFFFFF>" , getLang("350385")}),
        table.concat({"<s 24><c FFFFFFFF>" , getLang("350387",""),"<s 24><c 59E142FF>" ,'\n', string.format("%.3f",itemStoneData.returnPer * 100) ,"%"}),
        table.concat({"<s 24><c FFFFFFFF>" , getLang("350388",""),"<s 24><c 59E142FF>" , tostring(math.ceil(stoneData.num*itemStoneData.returnPer))}),
        table.concat({"<s 24><c FFFFFFFF>" , getLang("350390")}),
    }
    local ts = self.ui.m_labelContent:getContentSize()
    self.ui.m_labelContent:setVisible(false)
    local tDescLabel = IFHyperlinkText:call("create",table.concat(textArr,'\n'),ts, true, false)
    self.ui.m_okNode:addChild(tDescLabel)
    tDescLabel:setPositionY(200)
end

return MonthCardYesNo