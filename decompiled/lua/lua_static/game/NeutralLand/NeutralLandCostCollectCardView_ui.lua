----------------------------
-- Author: Elex
-- Date: 2020-02-26 Wednesday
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
local NeutralLandCostCollectCardView_ui = class("NeutralLandCostCollectCardView_ui")

--#ui propertys


--#function
function NeutralLandCostCollectCardView_ui:create(owner, viewType, paramTable)
	local ret = NeutralLandCostCollectCardView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NeutralLandCostCollectCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeutralLandCostCollectCardView_ui:initLang()
	LabelSmoker:setText(self.m_labelContent, "5530003")
	ButtonSmoker:setText(self.m_btnCancel, "cancel_btn_label")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function NeutralLandCostCollectCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeutralLandCostCollectCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeutralLandCostCollectCardView_ui:onClickBtnCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCancel", pSender, event)
end

function NeutralLandCostCollectCardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return NeutralLandCostCollectCardView_ui

