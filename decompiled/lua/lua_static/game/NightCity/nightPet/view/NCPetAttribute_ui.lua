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
local NCPetAttribute_ui = class("NCPetAttribute_ui")

--#ui propertys


--#function
function NCPetAttribute_ui:create(owner, viewType, paramTable)
	local ret = NCPetAttribute_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetAttribute.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetAttribute_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "5600234")
end

function NCPetAttribute_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAttribute_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAttribute_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return NCPetAttribute_ui

