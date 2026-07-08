----------------------------
-- Author: Elex
-- Date: 2019-01-23 Wednesday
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
local VoidBattlefieldRankView_ui = class("VoidBattlefieldRankView_ui")

--#ui propertys


--#function
function VoidBattlefieldRankView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldRankView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldRankView_ui:initLang()
end

function VoidBattlefieldRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldRankCell", 1, 3, "VoidBattlefieldRankCell")
end

function VoidBattlefieldRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldRankView_ui

