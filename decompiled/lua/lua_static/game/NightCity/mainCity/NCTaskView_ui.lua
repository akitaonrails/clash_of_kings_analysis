----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local NCTaskView_ui = class("NCTaskView_ui")

--#ui propertys


--#function
function NCTaskView_ui:create(owner, viewType, paramTable)
	local ret = NCTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCTaskView_ui:initLang()
	LabelSmoker:setText(self.m_noDataText, "52226962")
	LabelSmoker:setText(self.m_titleText, "52226922")
end

function NCTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCTaskView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.NightCity.mainCity.NCTaskCell", 1, 6, "NCTaskCell")
end

function NCTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCTaskView_ui

