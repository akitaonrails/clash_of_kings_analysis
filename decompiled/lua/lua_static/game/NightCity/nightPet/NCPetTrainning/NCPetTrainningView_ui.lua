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
local NCPetTrainningView_ui = class("NCPetTrainningView_ui")

--#ui propertys


--#function
function NCPetTrainningView_ui:create(owner, viewType, paramTable)
	local ret = NCPetTrainningView_ui.new()
	CustomUtility:LoadUi("NCPetTrainningView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NCPetTrainningView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52236985")
end

function NCPetTrainningView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetTrainningView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetTrainningView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetTrainningView_ui:onClickSlot(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSlot", pSender, event)
end

function NCPetTrainningView_ui:onClickSlot(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSlot", pSender, event)
end

function NCPetTrainningView_ui:onClickSlot(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSlot", pSender, event)
end

function NCPetTrainningView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbSpine", "game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetSpine", 0, 4, "NCPetTrainningPetSpine")
	TableViewSmoker:createView(self, "m_tbSlot", "game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCell", 1, 5, "NCPetTrainningCell")
end

function NCPetTrainningView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NCPetTrainningView_ui

