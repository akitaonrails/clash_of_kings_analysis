----------------------------
-- Author: Elex
-- Date: 2019-09-25 Wednesday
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
local EquipUpgradeCarnivalView_ui = class("EquipUpgradeCarnivalView_ui")

--#ui propertys


--#function
function EquipUpgradeCarnivalView_ui:create(owner, viewType, paramTable)
	local ret = EquipUpgradeCarnivalView_ui.new()
	CustomUtility:LoadUi("EquipUpgradeCarnivalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipUpgradeCarnivalView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9461029")
end

function EquipUpgradeCarnivalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipUpgradeCarnivalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipUpgradeCarnivalView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return EquipUpgradeCarnivalView_ui

