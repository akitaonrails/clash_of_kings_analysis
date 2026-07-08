----------------------------
-- Author: Elex
-- Date: 2022-08-11 Thursday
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
local TerritorialWarBuildingResetView_ui = class("TerritorialWarBuildingResetView_ui")

--#ui propertys


--#function
function TerritorialWarBuildingResetView_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarBuildingResetView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarBuildingResetView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerritorialWarBuildingResetView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525340")
end

function TerritorialWarBuildingResetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarBuildingResetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarBuildingResetView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TerritorialWarBuildingResetView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.territorialWar.battleview.reset.TerritorialWarBuildingResetCell", 1, 5, "TerritorialWarBuildingResetCell")
end

function TerritorialWarBuildingResetView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerritorialWarBuildingResetView_ui

