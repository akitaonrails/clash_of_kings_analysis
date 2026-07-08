----------------------------
-- Author: Elex
-- Date: 2020-01-15 Wednesday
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
local OpenGranaryHistoryView_ui = class("OpenGranaryHistoryView_ui")

--#ui propertys


--#function
function OpenGranaryHistoryView_ui:create(owner, viewType, paramTable)
	local ret = OpenGranaryHistoryView_ui.new()
	CustomUtility:LoadUi("OpenGranaryHistoryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OpenGranaryHistoryView_ui:initLang()
end

function OpenGranaryHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OpenGranaryHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OpenGranaryHistoryView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function OpenGranaryHistoryView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.OpenGranary.OpenGranaryHistoryCell", 1, 4, "OpenGranaryHistoryCell")
end

function OpenGranaryHistoryView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OpenGranaryHistoryView_ui

