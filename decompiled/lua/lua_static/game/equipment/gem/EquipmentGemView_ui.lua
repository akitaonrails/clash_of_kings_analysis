----------------------------
-- Author: Elex
-- Date: 2020-10-16 Friday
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
local EquipmentGemView_ui = class("EquipmentGemView_ui")

--#ui propertys


--#function
function EquipmentGemView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentGemView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "221261")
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
	ButtonSmoker:setText(self.m_btnInlay, "221265")
	ButtonSmoker:setText(self.m_btnGemOk, "101274")
end

function EquipmentGemView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemView_ui:onClickBtnInlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInlay", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemFilter", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor1", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor2", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor3", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor4", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor5", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemColor6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor6", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemType1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType1", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemType2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType2", pSender, event)
end

function EquipmentGemView_ui:onClickBtnAllGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAllGem", pSender, event)
end

function EquipmentGemView_ui:onClickBtnGemOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemOk", pSender, event)
end

function EquipmentGemView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemCell", 1, 5, "EquipmentGemCell")
end

function EquipmentGemView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemView_ui

