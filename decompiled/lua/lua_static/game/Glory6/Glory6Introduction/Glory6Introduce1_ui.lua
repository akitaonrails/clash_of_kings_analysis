----------------------------
-- Author: Elex
-- Date: 2017-04-18 20:08:23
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
local Glory6Introduce1_ui = class("Glory6Introduce1_ui")

--#ui propertys


--#function
function Glory6Introduce1_ui:create(owner, viewType)
	local ret = Glory6Introduce1_ui.new()
	CustomUtility:LoadUi("Glory6Introduce1.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce1_ui:initLang()
end

function Glory6Introduce1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce1_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return Glory6Introduce1_ui

