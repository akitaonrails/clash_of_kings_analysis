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
local NCPetTrainningPetView_ui = class("NCPetTrainningPetView_ui")

--#ui propertys


--#function
function NCPetTrainningPetView_ui:create(owner, viewType, paramTable)
	local ret = NCPetTrainningPetView_ui.new()
	CustomUtility:LoadUi("NCPetTrainningPetView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetTrainningPetView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "选择宠物")
	LabelSmoker:setText(self.m_lb1, "52237114")
	LabelSmoker:setText(self.m_lb5, "52237386")
	LabelSmoker:setText(self.m_lb2, "52027127")
	ButtonSmoker:setText(self.m_btnTrain, "102131")
end

function NCPetTrainningPetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTrainningPetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetTrainningPetView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetTrainningPetView_ui:onClickBtnTrain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTrain", pSender, event)
end

function NCPetTrainningPetView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbPet", "game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetCell", 1, 4, "NCPetTrainningPetCell")
end

function NCPetTrainningPetView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetTrainningPetView_ui

