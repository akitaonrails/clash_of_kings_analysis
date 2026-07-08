----------------------------
-- Author: Elex
-- Date: 2021-08-27 Friday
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
local NCPetTrainningPetCell_ui = class("NCPetTrainningPetCell_ui")

--#ui propertys


--#function
function NCPetTrainningPetCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetTrainningPetCell_ui.new()
	CustomUtility:LoadUi("NCPetTrainningPetCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetTrainningPetCell_ui:initLang()
end

function NCPetTrainningPetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTrainningPetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCPetTrainningPetCell_ui

