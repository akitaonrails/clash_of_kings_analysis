----------------------------
-- Author: Elex
-- Date: 2022-06-01 Wednesday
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
local EquipRetrofitAttribute_ui = class("EquipRetrofitAttribute_ui")

--#ui propertys


--#function
function EquipRetrofitAttribute_ui:create(owner, viewType, paramTable)
	local ret = EquipRetrofitAttribute_ui.new()
	CustomUtility:LoadUi("EquipRetrofitAttribute.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipRetrofitAttribute_ui:initLang()
	LabelSmoker:setText(self.m_lblTab1, "52376263")
	LabelSmoker:setText(self.m_lblTab2, "52376264")
	LabelSmoker:setText(self.m_lblNone, "52376265")
	LabelSmoker:setText(self.m_lblBottomTitle, "52376327")
	LabelSmoker:setText(self.m_titleTxt, "52376248")
	ButtonSmoker:setText(self.m_btnUp, "52376269")
	MarqueeSmoker:setText(self.m_lblDes1, "52376266")
	MarqueeSmoker:setText(self.m_lblDes2, "52376267")
	MarqueeSmoker:setText(self.m_lblDes3, "52376268")
end

function EquipRetrofitAttribute_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipRetrofitAttribute_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipRetrofitAttribute_ui:onClickPros1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPros1", pSender, event)
end

function EquipRetrofitAttribute_ui:onClickPros2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPros2", pSender, event)
end

function EquipRetrofitAttribute_ui:onClickRules(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRules", pSender, event)
end

function EquipRetrofitAttribute_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

function EquipRetrofitAttribute_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function EquipRetrofitAttribute_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return EquipRetrofitAttribute_ui

