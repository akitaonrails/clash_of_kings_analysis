----------------------------
-- Author: Elex
-- Date: 2018-05-22 Tuesday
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
local DragonTalentCell_v2_ui = class("DragonTalentCell_v2_ui")

--#ui propertys


--#function
function DragonTalentCell_v2_ui:create(owner, viewType)
	local ret = DragonTalentCell_v2_ui.new()
	CustomUtility:LoadUi("DragonTalentCell_v2.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTalentCell_v2_ui:initLang()
end

function DragonTalentCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonTalentCell_v2_ui

