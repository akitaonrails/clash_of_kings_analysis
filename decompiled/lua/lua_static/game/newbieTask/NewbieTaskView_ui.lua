----------------------------
-- Author: Elex
-- Date: 2017-12-06 Wednesday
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
local NewbieTaskView_ui = class("NewbieTaskView_ui")

--#ui propertys


--#function
function NewbieTaskView_ui:create(owner, viewType)
	local ret = NewbieTaskView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewbieTaskView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewbieTaskView_ui:initLang()
end

function NewbieTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbieTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewbieTaskView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NewbieTaskView_ui:onClickTagListBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTagListBtn", pSender, event)
end

return NewbieTaskView_ui

