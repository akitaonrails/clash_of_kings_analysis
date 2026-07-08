----------------------------
-- Author: Elex
-- Date: 2025-09-15 Monday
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
local BattleBookMainView_ui = class("BattleBookMainView_ui")

--#ui propertys


--#function
function BattleBookMainView_ui:create(owner, viewType, paramTable)
	local ret = BattleBookMainView_ui.new()
	CustomUtility:LoadUi("BattleBookMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattleBookMainView_ui:initLang()
end

function BattleBookMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.BattleBook.BattleBookMainCell", 1, 10, "BattleBookMainCell")
end

function BattleBookMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattleBookMainView_ui

