----------------------------
-- Author: Elex
-- Date: 2018-11-08 Thursday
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
local OneKeyBuffShowCell_ui = class("OneKeyBuffShowCell_ui")

--#ui propertys


--#function
function OneKeyBuffShowCell_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffShowCell_ui.new()
	CustomUtility:LoadUi("OneKeyBuffShowCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OneKeyBuffShowCell_ui:initLang()
end

function OneKeyBuffShowCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffShowCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OneKeyBuffShowCell_ui

