----------------------------
-- Author: Elex
-- Date: 2021-11-11 Thursday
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
local NCPetHeroList_ui = class("NCPetHeroList_ui")

--#ui propertys


--#function
function NCPetHeroList_ui:create(owner, viewType, paramTable)
	local ret = NCPetHeroList_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetHeroList.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetHeroList_ui:initLang()
	LabelSmoker:setText(self.m_lblBtn1, "102137")
	LabelSmoker:setText(self.m_lblBtn2, "102137")
end

function NCPetHeroList_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetHeroList_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetHeroList_ui:onClickInfor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfor", pSender, event)
end

function NCPetHeroList_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function NCPetHeroList_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function NCPetHeroList_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return NCPetHeroList_ui

