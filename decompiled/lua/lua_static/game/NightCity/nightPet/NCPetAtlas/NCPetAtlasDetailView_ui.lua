----------------------------
-- Author: Elex
-- Date: 2021-11-01 Monday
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
local NCPetAtlasDetailView_ui = class("NCPetAtlasDetailView_ui")

--#ui propertys


--#function
function NCPetAtlasDetailView_ui:create(owner, viewType, paramTable)
	local ret = NCPetAtlasDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetAtlasDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetAtlasDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52237147")
	LabelSmoker:setText(self.m_lb1, "52237446")
end

function NCPetAtlasDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAtlasDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAtlasDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function NCPetAtlasDetailView_ui:onControlButton65(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton65", pSender, event)
end

return NCPetAtlasDetailView_ui

