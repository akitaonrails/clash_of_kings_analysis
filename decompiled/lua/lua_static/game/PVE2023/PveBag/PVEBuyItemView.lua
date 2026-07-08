local PVEBuyItemView = class("PVEBuyItemView", function() 
		return PopupBaseView:create()
	end
)

function PVEBuyItemView:create()
	local view = PVEBuyItemView.new()
	Drequire("game.PVE2023.PveBag.PVEBuyItemView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function PVEBuyItemView:initView()
	self:setTitleName(getLang("52631201"))
	self:refreshView()
	return true
end

function PVEBuyItemView:refreshView()
	local itemData = PVEDataCtl:getPveGameItemIdKey()
	local data = {}
	for k, v in ipairs (itemData or {}) do
		local tmp = {
			itemId = v[2]
		}
		table.insert(data, tmp)
	end
	self.ui:setTableViewDataSource("m_tableList", data)
end

function PVEBuyItemView:onEnter()
	registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
end

function PVEBuyItemView:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function PVEBuyItemView:updateUI()
	
end

function PVEBuyItemView:onPopupReturnClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

return PVEBuyItemView