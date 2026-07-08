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
local NCPetTrainningPetSpine_ui = class("NCPetTrainningPetSpine_ui")

--#ui propertys


--#function
function NCPetTrainningPetSpine_ui:create(owner, viewType, paramTable)
	local ret = NCPetTrainningPetSpine_ui.new()
	CustomUtility:LoadUi("NCPetTrainningPetSpine.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetTrainningPetSpine_ui:initLang()
	LabelSmoker:setText(self.m_lbText, "52237043")
end

function NCPetTrainningPetSpine_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTrainningPetSpine_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetTrainningPetSpine_ui:onClickSpine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpine", pSender, event)
end

return NCPetTrainningPetSpine_ui

