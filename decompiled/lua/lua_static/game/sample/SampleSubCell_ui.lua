----------------------------
-- Author: Elex
-- Date: 2017-03-29 21:30:07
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
local SampleSubCell_ui = class("SampleSubCell_ui")

--#ui propertys


--#function
function SampleSubCell_ui:create(owner, viewType)
	local ret = SampleSubCell_ui.new()
	CustomUtility:LoadUi("SampleSubCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SampleSubCell_ui:initLang()
end

function SampleSubCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SampleSubCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SampleSubCell_ui

