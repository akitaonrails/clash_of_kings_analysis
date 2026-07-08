----------------------------
-- Author: Elex
-- Date: 2018-12-26 Wednesday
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
local integrateCreatorHeroCell_ui = class("integrateCreatorHeroCell_ui")

--#ui propertys


--#function
function integrateCreatorHeroCell_ui:create(owner, viewType, paramTable)
	local ret = integrateCreatorHeroCell_ui.new()
	CustomUtility:LoadUi("integrateCreatorHeroCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateCreatorHeroCell_ui:initLang()
end

function integrateCreatorHeroCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateCreatorHeroCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateCreatorHeroCell_ui:onGoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoBtnClick", pSender, event)
end

function integrateCreatorHeroCell_ui:onCheckBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckBtnClick", pSender, event)
end

function integrateCreatorHeroCell_ui:onDisagreeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDisagreeBtnClick", pSender, event)
end

function integrateCreatorHeroCell_ui:onControlButton5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton5", pSender, event)
end

return integrateCreatorHeroCell_ui

