----------------------------
-- Author: Elex
-- Date: 2020-03-10 Tuesday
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
local integrateCreatorHeroView_ui = class("integrateCreatorHeroView_ui")

--#ui propertys


--#function
function integrateCreatorHeroView_ui:create(owner, viewType, paramTable)
	local ret = integrateCreatorHeroView_ui.new()
	CustomUtility:LoadUi("IntegrateCreatorHeroView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateCreatorHeroView_ui:initLang()
end

function integrateCreatorHeroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateCreatorHeroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateCreatorHeroView_ui:onSignBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSignBtnClick", pSender, event)
end

function integrateCreatorHeroView_ui:onShareBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareBtnClick", pSender, event)
end

return integrateCreatorHeroView_ui

