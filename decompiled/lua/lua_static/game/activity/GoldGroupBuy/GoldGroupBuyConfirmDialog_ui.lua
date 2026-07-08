----------------------------
-- Author: Elex
-- Date: 2017-08-29 10:20:50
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
local GoldGroupBuyConfirmDialog_ui = class("GoldGroupBuyConfirmDialog_ui")

--#ui propertys


--#function
function GoldGroupBuyConfirmDialog_ui:create(owner, viewType)
	local ret = GoldGroupBuyConfirmDialog_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("GoldGroupBuyConfirmDialog.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function GoldGroupBuyConfirmDialog_ui:initLang()
end

function GoldGroupBuyConfirmDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldGroupBuyConfirmDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldGroupBuyConfirmDialog_ui:onSubButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubButtonClick", pSender, event)
end

function GoldGroupBuyConfirmDialog_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function GoldGroupBuyConfirmDialog_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function GoldGroupBuyConfirmDialog_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function GoldGroupBuyConfirmDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.GoldGroupBuy.GoldGroupBuyConfirmDialogCell", 1, 5, "GoldGroupBuyConfirmDialogCell")
end

function GoldGroupBuyConfirmDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GoldGroupBuyConfirmDialog_ui

