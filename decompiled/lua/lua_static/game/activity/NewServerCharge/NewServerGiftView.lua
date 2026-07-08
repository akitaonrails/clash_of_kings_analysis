local NewServerGiftView = class("NewServerGiftView", Drequire("game.WelfareIntegrate.BigRebate.BigRebatePopView"))
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function NewServerGiftView:initView(exchangeId, rwdData)
    self:registerTouchFuncs()
    self.ui.m_desLabel:setString(getLang('52092008'))
    self.ui.m_TipNode:setVisible(false)
    self.ui.m_immedLabel:setString(getLang('350112'))

    if not table.isNilOrEmpty(rwdData) then
        self:initTableView()
        self:setTableViewDataSource("m_listNode", rwdData)
    end

    local mgr = require("game.activity.NewServerCharge.NewServerChargeMgr").getInstance()
    local configData = mgr:getGiftConfig(exchangeId)
    self.ui.m_titleLabel:setString(getLang(configData.dialog))
end

function NewServerGiftView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_listNode", 
		"game.WelfareIntegrate.BigRebate.BigRebatePopViewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "BigRebatePopViewCell")
end

return NewServerGiftView