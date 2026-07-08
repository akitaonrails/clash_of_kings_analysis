----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local RaceSettingMidCell_ui = class("RaceSettingMidCell_ui")

--#ui propertys


--#function
function RaceSettingMidCell_ui:create(owner, viewType, paramTable)
	local ret = RaceSettingMidCell_ui.new()
	CustomUtility:DoRes(518, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingMidCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RaceSettingMidCell_ui:initLang()
end

function RaceSettingMidCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingMidCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RaceSettingMidCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.raceSetting.RaceSettingCell", 1, 2, "RaceSettingCell")
end

function RaceSettingMidCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RaceSettingMidCell_ui

