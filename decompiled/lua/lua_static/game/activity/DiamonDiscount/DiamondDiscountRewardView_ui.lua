----------------------------
-- Author: Elex
-- Date: 2018-08-30 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local DiamondDiscountRewardView_ui = class("DiamondDiscountRewardView_ui")

--#ui propertys


--#function
function DiamondDiscountRewardView_ui:create(owner, viewType, paramTable)
	local ret = DiamondDiscountRewardView_ui.new()
	CustomUtility:LoadUi("DiamondDiscountRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DiamondDiscountRewardView_ui:initLang()
end

function DiamondDiscountRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondDiscountRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DiamondDiscountRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DiamondDiscountRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.DiamonDiscount.DiamondDiscountRewardCell", 1, 5, "DiamondDiscountRewardCell")
end

function DiamondDiscountRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DiamondDiscountRewardView_ui

