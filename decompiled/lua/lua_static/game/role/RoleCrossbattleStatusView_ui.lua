----------------------------
-- Author: Elex
-- Date: 2018-08-24 Friday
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
local RoleCrossbattleStatusView_ui = class("RoleCrossbattleStatusView_ui")

--#ui propertys


--#function
function RoleCrossbattleStatusView_ui:create(owner, viewType, paramTable)
	local ret = RoleCrossbattleStatusView_ui.new()
	CustomUtility:LoadUi("RoleCrossbattleStatusView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoleCrossbattleStatusView_ui:initLang()
end

function RoleCrossbattleStatusView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleCrossbattleStatusView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleCrossbattleStatusView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView23", "game.role.RoleCrossbattleStatusCell", 1, 8, "RoleCrossbattleStatusCell")
end

function RoleCrossbattleStatusView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoleCrossbattleStatusView_ui

