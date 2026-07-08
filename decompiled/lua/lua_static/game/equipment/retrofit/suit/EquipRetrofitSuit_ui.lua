----------------------------
-- Author: Elex
-- Date: 2022-02-11 Friday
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
local EquipRetrofitSuit_ui = class("EquipRetrofitSuit_ui")

--#ui propertys


--#function
function EquipRetrofitSuit_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitSuit_ui.new()
	CustomUtility:LoadUi("EquipRetrofitSuit.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitSuit_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52376249")
end

function EquipRetrofitSuit_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitSuit_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitSuit_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function EquipRetrofitSuit_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

return EquipRetrofitSuit_ui

