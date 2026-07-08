----------------------------
-- Author: Elex
-- Date: 2022-01-12 Wednesday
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
local SW_MainInfoDetailView_ui = class("SW_MainInfoDetailView_ui")

--#ui propertys


--#function
function SW_MainInfoDetailView_ui:create(owner, viewType, paramTable)
	local ret = SW_MainInfoDetailView_ui.new()
	CustomUtility:LoadUi("SW_MainInfoDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SW_MainInfoDetailView_ui:initLang()
end

function SW_MainInfoDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_MainInfoDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SW_MainInfoDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SW_MainInfoDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.seaWar.SW_MainInfoDetailCell", 1, 3, "SW_MainInfoDetailCell")
end

function SW_MainInfoDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SW_MainInfoDetailView_ui

