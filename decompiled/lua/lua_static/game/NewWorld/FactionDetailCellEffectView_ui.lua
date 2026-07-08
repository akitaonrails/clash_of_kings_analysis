----------------------------
-- Author: Elex
-- Date: 2025-02-09 Sunday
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
local FactionDetailCellEffectView_ui = class("FactionDetailCellEffectView_ui")

--#ui propertys


--#function
function FactionDetailCellEffectView_ui:create(owner, viewType, paramTable)
	local ret = FactionDetailCellEffectView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionDetailCellEffectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionDetailCellEffectView_ui:initLang()
end

function FactionDetailCellEffectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionDetailCellEffectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionDetailCellEffectView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function FactionDetailCellEffectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_effectList", "game.NewWorld.FactionDetailCellEffectViewCell", 1, 10, "FactionDetailCellEffectViewCell")
end

function FactionDetailCellEffectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionDetailCellEffectView_ui

