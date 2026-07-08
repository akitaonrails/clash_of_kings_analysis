----------------------------
-- Author: Elex
-- Date: 2024-11-27 Wednesday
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
local ElfMoorEnemyHeadCell_ui = class("ElfMoorEnemyHeadCell_ui")

--#ui propertys


--#function
function ElfMoorEnemyHeadCell_ui:create(owner, viewType, paramTable)
	local ret = ElfMoorEnemyHeadCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ElfMoorEnemyHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ElfMoorEnemyHeadCell_ui:initLang()
end

function ElfMoorEnemyHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ElfMoorEnemyHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ElfMoorEnemyHeadCell_ui

