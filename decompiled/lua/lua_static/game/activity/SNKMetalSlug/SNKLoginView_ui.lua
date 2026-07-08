----------------------------
-- Author: Elex
-- Date: 2018-11-09 Friday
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
local SNKLoginView_ui = class("SNKLoginView_ui")

--#ui propertys


--#function
function SNKLoginView_ui:create(owner, viewType, paramTable)
	local ret = SNKLoginView_ui.new()
	CustomUtility:LoadUi("SNKLoginView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SNKLoginView_ui:initLang()
end

function SNKLoginView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKLoginView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SNKLoginView_ui

