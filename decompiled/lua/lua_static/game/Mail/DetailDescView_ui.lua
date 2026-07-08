----------------------------
-- Author: Elex
-- Date: 2019-04-12 Friday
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
local DetailDescView_ui = class("DetailDescView_ui")

--#ui propertys


--#function
function DetailDescView_ui:create(owner, viewType, paramTable)
	local ret = DetailDescView_ui.new()
	CustomUtility:LoadUi("DetailDescView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DetailDescView_ui:initLang()
end

function DetailDescView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DetailDescView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DetailDescView_ui

