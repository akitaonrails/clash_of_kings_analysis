----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local GreenServerNewPlayerLoginBp2026Cell_ui = class("GreenServerNewPlayerLoginBp2026Cell_ui")

--#ui propertys


--#function
function GreenServerNewPlayerLoginBp2026Cell_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewPlayerLoginBp2026Cell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenServerNewPlayerLoginBp2026Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerNewPlayerLoginBp2026Cell_ui:initLang()
end

function GreenServerNewPlayerLoginBp2026Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewPlayerLoginBp2026Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerNewPlayerLoginBp2026Cell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView2", "game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026RewardCell", 0, 1, "GreenServerNewPlayerLoginBp2026RewardCell")
	TableViewSmoker:createView(self, "m_tableView1", "game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026RewardCell", 0, 1, "GreenServerNewPlayerLoginBp2026RewardCell")
end

function GreenServerNewPlayerLoginBp2026Cell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerNewPlayerLoginBp2026Cell_ui

