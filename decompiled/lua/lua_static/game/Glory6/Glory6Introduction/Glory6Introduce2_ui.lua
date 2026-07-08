----------------------------
-- Author: Elex
-- Date: 2017-04-18 20:18:00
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
local Glory6Introduce2_ui = class("Glory6Introduce2_ui")

--#ui propertys


--#function
function Glory6Introduce2_ui:create(owner, viewType)
	local ret = Glory6Introduce2_ui.new()
	CustomUtility:LoadUi("Glory6Introduce2.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce2_ui:initLang()
end

function Glory6Introduce2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce2_ui:onNameButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton1", pSender, event)
end

function Glory6Introduce2_ui:onNameButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton2", pSender, event)
end

function Glory6Introduce2_ui:onNameButton3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton3", pSender, event)
end

function Glory6Introduce2_ui:onNameButton4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton4", pSender, event)
end

function Glory6Introduce2_ui:onNameButton5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButton5", pSender, event)
end

return Glory6Introduce2_ui

