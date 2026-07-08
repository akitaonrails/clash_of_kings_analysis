----------------------------
-- Author: Elex
-- Date: 2023-01-11 Wednesday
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
local FTNewLuckDrawView_ui = class("FTNewLuckDrawView_ui")

--#ui propertys


--#function
function FTNewLuckDrawView_ui:create(owner, viewType, paramTable)
	local ret = FTNewLuckDrawView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewLuckDrawView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewLuckDrawView_ui:initLang()
	LabelSmoker:setText(self.m_lblFreeN, "9711906")
	LabelSmoker:setText(self.m_pLabelTTF100, "683248")
	MarqueeSmoker:setText(self.m_lblPoolTip, "9711905")
	MarqueeSmoker:setText(self.m_lblAutoBreak, "9712327")
	MarqueeSmoker:setText(self.m_lblAuction, "6000001")
end

function FTNewLuckDrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewLuckDrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewLuckDrawView_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function FTNewLuckDrawView_ui:onClickAutoBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoBreak", pSender, event)
end

function FTNewLuckDrawView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function FTNewLuckDrawView_ui:onClickAuction(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuction", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBtnNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal", pSender, event)
end

function FTNewLuckDrawView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBtnSenior(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBoxFree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxFree", pSender, event)
end

function FTNewLuckDrawView_ui:onClickBtnRecruit100(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecruit100", pSender, event)
end

function FTNewLuckDrawView_ui:onBtnShowLibao(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnShowLibao", pSender, event)
end

return FTNewLuckDrawView_ui

