----------------------------
-- Author: Elex
-- Date: 2023-11-30 Thursday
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
local TerritoryFamousCityView_ui = class("TerritoryFamousCityView_ui")

--#ui propertys


--#function
function TerritoryFamousCityView_ui:create(owner, viewType, paramTable)
	local ret = TerritoryFamousCityView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritoryFamousCityView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritoryFamousCityView_ui:initLang()
end

function TerritoryFamousCityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritoryFamousCityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritoryFamousCityView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TerritoryFamousCityView_ui:onButtonExit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonExit", pSender, event)
end

function TerritoryFamousCityView_ui:onBuffOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuffOpen", pSender, event)
end

function TerritoryFamousCityView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function TerritoryFamousCityView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function TerritoryFamousCityView_ui:onApply(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApply", pSender, event)
end

function TerritoryFamousCityView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function TerritoryFamousCityView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return TerritoryFamousCityView_ui

