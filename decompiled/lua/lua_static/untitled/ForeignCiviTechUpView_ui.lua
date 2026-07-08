----------------------------
-- Author: Elex
-- Date: 2024-11-29 Friday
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
local ForeignCiviTechUpView_ui = class("ForeignCiviTechUpView_ui")

--#ui propertys


--#function
function ForeignCiviTechUpView_ui:create(owner, viewType, paramTable)
	local ret = ForeignCiviTechUpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ForeignCiviTechUpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ForeignCiviTechUpView_ui:initLang()
end

function ForeignCiviTechUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ForeignCiviTechUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ForeignCiviTechUpView_ui:onClickInstanteResearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInstanteResearchBtn", pSender, event)
end

function ForeignCiviTechUpView_ui:onClickResearchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResearchBtn", pSender, event)
end

function ForeignCiviTechUpView_ui:onClickGoldCDBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoldCDBtn", pSender, event)
end

function ForeignCiviTechUpView_ui:onClickGoodsCDBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoodsCDBtn", pSender, event)
end

function ForeignCiviTechUpView_ui:onClickMoreInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreInfo", pSender, event)
end

return ForeignCiviTechUpView_ui

