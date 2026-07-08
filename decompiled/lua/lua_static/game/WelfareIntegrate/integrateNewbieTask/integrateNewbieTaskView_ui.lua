----------------------------
-- Author: Elex
-- Date: 2019-01-22 Tuesday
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
local integrateNewbieTaskView_ui = class("integrateNewbieTaskView_ui")

--#ui propertys


--#function
function integrateNewbieTaskView_ui:create(owner, viewType, paramTable)
	local ret = integrateNewbieTaskView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("integrateNewbieTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateNewbieTaskView_ui:initLang()
end

function integrateNewbieTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateNewbieTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateNewbieTaskView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function integrateNewbieTaskView_ui:onClickTagListBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTagListBtn", pSender, event)
end

return integrateNewbieTaskView_ui

