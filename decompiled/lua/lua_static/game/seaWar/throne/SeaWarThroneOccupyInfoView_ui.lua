----------------------------
-- Author: Elex
-- Date: 2022-03-10 Thursday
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
local SeaWarThroneOccupyInfoView_ui = class("SeaWarThroneOccupyInfoView_ui")

--#ui propertys


--#function
function SeaWarThroneOccupyInfoView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarThroneOccupyInfoView_ui.new()
	CustomUtility:LoadUi("SeaWarThroneOccupyInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaWarThroneOccupyInfoView_ui:initLang()
end

function SeaWarThroneOccupyInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarThroneOccupyInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarThroneOccupyInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SeaWarThroneOccupyInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.seaWar.throne.SeaWarThroneOccupyInfoCell", 1, 20, "SeaWarThroneOccupyInfoCell")
end

function SeaWarThroneOccupyInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaWarThroneOccupyInfoView_ui

