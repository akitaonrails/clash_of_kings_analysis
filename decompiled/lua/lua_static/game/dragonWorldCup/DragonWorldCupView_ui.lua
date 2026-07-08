----------------------------
-- Author: Elex
-- Date: 2021-07-28 Wednesday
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
local DragonWorldCupView_ui = class("DragonWorldCupView_ui")

--#ui propertys


--#function
function DragonWorldCupView_ui:create(owner, viewType, paramTable)
	local ret = DragonWorldCupView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(506, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupView_ui:initLang()
	LabelSmoker:setText(self.m_battleProgress, "52133188")
	LabelSmoker:setText(self.m_lblTimeYesChoose, "52133122")
	LabelSmoker:setText(self.m_lblDes3, "52133153")
	LabelSmoker:setText(self.m_lblDes4, "52133124")
	LabelSmoker:setText(self.m_lblDes5, "52133122")
	ButtonSmoker:setText(self.m_btnKnockOutSign, "52133134")
	ButtonSmoker:setText(self.m_btnKnockOut, "52133136")
	ButtonSmoker:setText(self.m_btnSureChoose, "52133116")
end

function DragonWorldCupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWorldCupView_ui:onClickRuleDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRuleDes", pSender, event)
end

function DragonWorldCupView_ui:onClickEngage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEngage", pSender, event)
end

function DragonWorldCupView_ui:onClickEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEnter", pSender, event)
end

function DragonWorldCupView_ui:onClickSignUpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSignUpBtn", pSender, event)
end

function DragonWorldCupView_ui:onClickSelectTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectTime", pSender, event)
end

function DragonWorldCupView_ui:onClickTimeYesChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTimeYesChoose", pSender, event)
end

function DragonWorldCupView_ui:onClickKnockOutSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKnockOutSign", pSender, event)
end

function DragonWorldCupView_ui:onBoxButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick", pSender, event)
end

function DragonWorldCupView_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function DragonWorldCupView_ui:onClickBP(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBP", pSender, event)
end

function DragonWorldCupView_ui:onWarRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWarRankClick", pSender, event)
end

function DragonWorldCupView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DragonWorldCupView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DragonWorldCupView_ui:onHistoryClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHistoryClick", pSender, event)
end

function DragonWorldCupView_ui:onClickManager(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickManager", pSender, event)
end

function DragonWorldCupView_ui:onClickKnockOut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKnockOut", pSender, event)
end

function DragonWorldCupView_ui:onClickShowChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowChoose", pSender, event)
end

function DragonWorldCupView_ui:onControlButton33(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton33", pSender, event)
end

function DragonWorldCupView_ui:onClickChooseJob(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseJob", pSender, event)
end

function DragonWorldCupView_ui:onClickHideChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHideChoose", pSender, event)
end

function DragonWorldCupView_ui:onClickSureChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSureChoose", pSender, event)
end

function DragonWorldCupView_ui:onBtnJobInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnJobInfo", pSender, event)
end

function DragonWorldCupView_ui:onClickJobYesChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJobYesChoose", pSender, event)
end

return DragonWorldCupView_ui

