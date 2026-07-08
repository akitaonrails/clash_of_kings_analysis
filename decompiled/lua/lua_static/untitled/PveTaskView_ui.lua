----------------------------
-- Author: Elex
-- Date: 2023-12-18 Monday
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
local PveTaskView_ui = class("PveTaskView_ui")

--#ui propertys


--#function
function PveTaskView_ui:create(owner, viewType, paramTable)
	local ret = PveTaskView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("PveTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskView_ui:initLang()
end

function PveTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PveTaskView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

return PveTaskView_ui

