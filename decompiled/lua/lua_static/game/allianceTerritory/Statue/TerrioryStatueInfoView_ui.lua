----------------------------
-- Author: Elex
-- Date: 2020-06-29 Monday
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
local TerrioryStatueInfoView_ui = class("TerrioryStatueInfoView_ui")

--#ui propertys


--#function
function TerrioryStatueInfoView_ui:create(owner, viewType, paramTable)
	local ret = TerrioryStatueInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerrioryStatueInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerrioryStatueInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblProcessDes1, "624859")
	LabelSmoker:setText(self.m_lblCallDes1, "624840")
	LabelSmoker:setText(self.m_lblCallDes2, "624858")
	LabelSmoker:setText(self.m_lblCallDes3, "624840")
	LabelSmoker:setText(self.m_lblVisitDes1, "624863")
	LabelSmoker:setText(self.m_lblVisitDes2, "624864")
	LabelSmoker:setText(self.m_lblVisitDes3, "624865")
	LabelSmoker:setText(self.m_lblPrayDes1, "624860")
	LabelSmoker:setText(self.m_lblPrayDes3, "624861")
	LabelSmoker:setText(self.m_lblPrayDes4, "624862")
	LabelSmoker:setText(self.m_lblPrayDes5, "624870")
	LabelSmoker:setText(self.m_lblPrayDes6, "624871")
	LabelSmoker:setText(self.m_lblPrayDes7, "624872")
	LabelSmoker:setText(self.m_lblPrayDes8, "624868")
	LabelSmoker:setText(self.m_labelTitle, "624856")
	ButtonSmoker:setText(self.m_btnCall, "624869")
	ButtonSmoker:setText(self.m_visitBtn, "624855")
end

function TerrioryStatueInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerrioryStatueInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerrioryStatueInfoView_ui:onClickCallBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCallBtn", pSender, event)
end

function TerrioryStatueInfoView_ui:onClickVisitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickVisitBtn", pSender, event)
end

function TerrioryStatueInfoView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function TerrioryStatueInfoView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return TerrioryStatueInfoView_ui

