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
local NCPetAtlasPet_ui = class("NCPetAtlasPet_ui")

--#ui propertys


--#function
function NCPetAtlasPet_ui:create(owner, viewType, paramTable)
	local ret = NCPetAtlasPet_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("NCPetAtlasPet.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetAtlasPet_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton37, "52237439")
	ButtonSmoker:setText(self.m_btnActivate, "119062")
end

function NCPetAtlasPet_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetAtlasPet_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetAtlasPet_ui:onClickBtnPro(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPro", pSender, event)
end

function NCPetAtlasPet_ui:onClickBtnActivate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActivate", pSender, event)
end

return NCPetAtlasPet_ui

