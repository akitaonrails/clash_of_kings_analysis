----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local KillBoxTaskView_ui = class("KillBoxTaskView_ui")

--#ui propertys


--#function
function KillBoxTaskView_ui:create(owner, viewType, paramTable)
	local ret = KillBoxTaskView_ui.new()
	CustomUtility:LoadUi("KillBoxTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KillBoxTaskView_ui:initLang()
end

function KillBoxTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KillBoxTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KillBoxTaskView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function KillBoxTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.KillBox.KillBoxPolishTaskCell", 1, 20, "KillBoxPolishTaskCell")
end

function KillBoxTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KillBoxTaskView_ui

