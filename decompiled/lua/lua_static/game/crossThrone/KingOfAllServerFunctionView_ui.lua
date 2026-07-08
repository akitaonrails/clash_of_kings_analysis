----------------------------
-- Author: Elex
-- Date: 2017-09-20 14:34:42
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
local KingOfAllServerFunctionView_ui = class("KingOfAllServerFunctionView_ui")

--#ui propertys


--#function
function KingOfAllServerFunctionView_ui:create(owner, viewType)
	local ret = KingOfAllServerFunctionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingOfAllServerFunctionView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerFunctionView_ui:initLang()
end

function KingOfAllServerFunctionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerFunctionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerFunctionView_ui

