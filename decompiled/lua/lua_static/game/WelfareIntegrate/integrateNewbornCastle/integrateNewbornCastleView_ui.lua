----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local integrateNewbornCastleView_ui = class("integrateNewbornCastleView_ui")

--#ui propertys


--#function
function integrateNewbornCastleView_ui:create(owner, viewType, paramTable)
	local ret = integrateNewbornCastleView_ui.new()
	CustomUtility:LoadUi("integrateNewbornCastleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateNewbornCastleView_ui:initLang()
end

function integrateNewbornCastleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateNewbornCastleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateNewbornCastleView_ui

