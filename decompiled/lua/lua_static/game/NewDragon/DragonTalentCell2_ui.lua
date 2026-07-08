----------------------------
-- Author: Elex
-- Date: 2018-03-30 Friday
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
local DragonTalentCell2_ui = class("DragonTalentCell2_ui")

--#ui propertys


--#function
function DragonTalentCell2_ui:create(owner, viewType, paramTable)
	local ret = DragonTalentCell2_ui.new()
	CustomUtility:LoadUi("DragonTalentCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTalentCell2_ui:initLang()
end

function DragonTalentCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonTalentCell2_ui

