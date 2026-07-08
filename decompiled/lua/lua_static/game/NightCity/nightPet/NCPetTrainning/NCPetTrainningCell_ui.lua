----------------------------
-- Author: Elex
-- Date: 2021-09-09 Thursday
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
local NCPetTrainningCell_ui = class("NCPetTrainningCell_ui")

--#ui propertys


--#function
function NCPetTrainningCell_ui:create(owner, viewType, paramTable)
	local ret = NCPetTrainningCell_ui.new()
	CustomUtility:LoadUi("NCPetTrainningCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetTrainningCell_ui:initLang()
	LabelSmoker:setText(self.m_lbFree, "52237029")
	LabelSmoker:setText(self.m_lb2, "9700208")
	LabelSmoker:setText(self.m_lb1, "52236992")
	LabelSmoker:setText(self.m_lbFinish, "103673")
	LabelSmoker:setText(self.m_lbExp, "103673")
end

function NCPetTrainningCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTrainningCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetTrainningCell_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function NCPetTrainningCell_ui:onClickBtnUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUnlock", pSender, event)
end

function NCPetTrainningCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return NCPetTrainningCell_ui

