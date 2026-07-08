----------------------------
-- Author: Elex
-- Date: 2025-09-08 Monday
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
local PreferredGiftItemCell_ui = class("PreferredGiftItemCell_ui")

--#ui propertys


--#function
function PreferredGiftItemCell_ui:create(owner, viewType, paramTable)
	local ret = PreferredGiftItemCell_ui.new()
	CustomUtility:LoadUi("PreferredGiftItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PreferredGiftItemCell_ui:initLang()
end

function PreferredGiftItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PreferredGiftItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PreferredGiftItemCell_ui

