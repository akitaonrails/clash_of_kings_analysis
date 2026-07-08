----------------------------
-- Author: Elex
-- Date: 2017-11-15 Wednesday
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
local NewbieTaskTask_ui = class("NewbieTaskTask_ui")

--#ui propertys


--#function
function NewbieTaskTask_ui:create(owner, viewType)
	local ret = NewbieTaskTask_ui.new()
	CustomUtility:LoadUi("NewbieTaskTask.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewbieTaskTask_ui:initLang()
end

function NewbieTaskTask_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbieTaskTask_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewbieTaskTask_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

return NewbieTaskTask_ui

