----------------------------
-- Author: Elex
-- Date: 2021-01-19 Tuesday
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
local EquipmentGemChangeView_ui = class("EquipmentGemChangeView_ui")

--#ui propertys


--#function
function EquipmentGemChangeView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemChangeView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EquipmentGemChangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemChangeView_ui:initLang()
	LabelSmoker:setText(self.m_labelEmpty, "52034870")
	LabelSmoker:setText(self.m_gemFilterColor, "221054")
	LabelSmoker:setText(self.m_labelGemColor0, "221293")
	LabelSmoker:setText(self.m_labelGemColor1, "221294")
	LabelSmoker:setText(self.m_labelGemColor2, "221295")
	LabelSmoker:setText(self.m_labelGemColor3, "221296")
	LabelSmoker:setText(self.m_labelGemColor4, "221297")
	LabelSmoker:setText(self.m_labelGemColor5, "221298")
	LabelSmoker:setText(self.m_gemFilterType, "115232")
	LabelSmoker:setText(self.m_labelGemType0, "128000")
	LabelSmoker:setText(self.m_labelGemType1, "128001")
	LabelSmoker:setText(self.m_labelGemAll, "102145")
	ButtonSmoker:setText(self.m_btnGemOk, "101274")
end

function EquipmentGemChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemChangeView_ui:onClickBtnGemFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemFilter", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor1", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor2", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor3", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor4", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor5", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemColor6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor6", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemType1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType1", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemType2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType2", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnAllGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAllGem", pSender, event)
end

function EquipmentGemChangeView_ui:onClickBtnGemOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemOk", pSender, event)
end

function EquipmentGemChangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemChangeCell", 1, 5, "EquipmentGemChangeCell")
end

function EquipmentGemChangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemChangeView_ui

