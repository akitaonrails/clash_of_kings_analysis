----------------------------
-- Author: Elex
-- Date: 2021-09-24 Friday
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
local NCPetListView_ui = class("NCPetListView_ui")

--#ui propertys


--#function
function NCPetListView_ui:create(owner, viewType, paramTable)
	local ret = NCPetListView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetListView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52236982")
end

function NCPetListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function NCPetListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function NCPetListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function NCPetListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function NCPetListView_ui:onClickAttribute(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttribute", pSender, event)
end

return NCPetListView_ui

