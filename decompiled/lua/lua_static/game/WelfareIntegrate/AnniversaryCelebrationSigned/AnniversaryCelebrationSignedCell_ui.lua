----------------------------
-- Author: Elex
-- Date: 2019-07-18 Thursday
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
local AnniversaryCelebrationSignedCell_ui = class("AnniversaryCelebrationSignedCell_ui")

--#ui propertys


--#function
function AnniversaryCelebrationSignedCell_ui:create(owner, viewType, paramTable)
	local ret = AnniversaryCelebrationSignedCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("AnniversaryCelebrationSignedCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AnniversaryCelebrationSignedCell_ui:initLang()
end

function AnniversaryCelebrationSignedCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnniversaryCelebrationSignedCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AnniversaryCelebrationSignedCell_ui

