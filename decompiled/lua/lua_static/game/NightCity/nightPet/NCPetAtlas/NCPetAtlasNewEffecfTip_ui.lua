----------------------------
-- Author: Elex
-- Date: 2021-10-28 Thursday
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
local NCPetAtlasNewEffecfTip_ui = class("NCPetAtlasNewEffecfTip_ui")

--#ui propertys


--#function
function NCPetAtlasNewEffecfTip_ui:create(owner, viewType, paramTable)
	local ret = NCPetAtlasNewEffecfTip_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCPetAtlasNewEffecfTip.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetAtlasNewEffecfTip_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "150335")
end

function NCPetAtlasNewEffecfTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAtlasNewEffecfTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAtlasNewEffecfTip_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return NCPetAtlasNewEffecfTip_ui

