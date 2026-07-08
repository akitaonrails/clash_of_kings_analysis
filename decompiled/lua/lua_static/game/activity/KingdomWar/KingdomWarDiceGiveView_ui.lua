----------------------------
-- Author: Elex
-- Date: 2019-12-17 Tuesday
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
local KingdomWarDiceGiveView_ui = class("KingdomWarDiceGiveView_ui")

--#ui propertys


--#function
function KingdomWarDiceGiveView_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDiceGiveView_ui.new()
	CustomUtility:LoadUi("KingdomWarDiceGiveView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomWarDiceGiveView_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "550102")
	LabelSmoker:setText(self.m_listLabel, "550108")
	LabelSmoker:setText(self.m_nullLabel, "550107")
	ButtonSmoker:setText(self.m_confirmButton, "550104")
end

function KingdomWarDiceGiveView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDiceGiveView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarDiceGiveView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function KingdomWarDiceGiveView_ui:onConfirmButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmButtonClick", pSender, event)
end

function KingdomWarDiceGiveView_ui:onSearchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchButtonClick", pSender, event)
end

function KingdomWarDiceGiveView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.activity.KingdomWar.KingdomWarDiceGiveCell", 1, 6, "KingdomWarDiceGiveCell")
end

function KingdomWarDiceGiveView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomWarDiceGiveView_ui

