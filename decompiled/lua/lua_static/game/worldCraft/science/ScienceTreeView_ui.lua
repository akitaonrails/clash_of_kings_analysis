----------------------------
-- Author: Elex
-- Date: 2020-05-13 Wednesday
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
local ScienceTreeView_ui = class("ScienceTreeView_ui")

--#ui propertys


--#function
function ScienceTreeView_ui:create(owner, viewType, paramTable)
	local ret = ScienceTreeView_ui.new()
	CustomUtility:LoadUi("WorldCraftTreeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceTreeView_ui:initLang()
end

function ScienceTreeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceTreeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ScienceTreeView_ui

