----------------------------
-- Author: Elex
-- Date: 2025-08-11 Monday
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
local HolyLandBPTab1Cell_ui = class("HolyLandBPTab1Cell_ui")

--#ui propertys


--#function
function HolyLandBPTab1Cell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPTab1Cell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HolyLandBPTab1Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HolyLandBPTab1Cell_ui:initLang()
end

function HolyLandBPTab1Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPTab1Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBPTab1Cell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.BlessingNew.ActivityBlessingRewardCell", 0, 10, "ActivityBlessingRewardCell")
end

function HolyLandBPTab1Cell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HolyLandBPTab1Cell_ui

