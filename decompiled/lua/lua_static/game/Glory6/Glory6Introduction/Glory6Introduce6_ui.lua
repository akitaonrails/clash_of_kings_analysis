----------------------------
-- Author: Elex
-- Date: 2017-04-18 20:47:21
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
local Glory6Introduce6_ui = class("Glory6Introduce6_ui")

--#ui propertys


--#function
function Glory6Introduce6_ui:create(owner, viewType)
	local ret = Glory6Introduce6_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("Glory6Introduce6.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce6_ui:initLang()
end

function Glory6Introduce6_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce6_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce6_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return Glory6Introduce6_ui

