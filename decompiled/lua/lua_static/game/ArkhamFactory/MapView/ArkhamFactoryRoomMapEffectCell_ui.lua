----------------------------
-- Author: Elex
-- Date: 2023-12-11 Monday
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
local ArkhamFactoryRoomMapEffectCell_ui = class("ArkhamFactoryRoomMapEffectCell_ui")

--#ui propertys


--#function
function ArkhamFactoryRoomMapEffectCell_ui:create(owner, viewType, paramTable)
	local ret = ArkhamFactoryRoomMapEffectCell_ui.new()
	CustomUtility:LoadUi("ArkhamFactoryRoomMapEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArkhamFactoryRoomMapEffectCell_ui:initLang()
end

function ArkhamFactoryRoomMapEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamFactoryRoomMapEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArkhamFactoryRoomMapEffectCell_ui

