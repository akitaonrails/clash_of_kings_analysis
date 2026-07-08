----------------------------
-- Author: Elex
-- Date: 2020-10-20 Tuesday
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
local GoldDigTreasureLoterryView_ui = class("GoldDigTreasureLoterryView_ui")

--#ui propertys


--#function
function GoldDigTreasureLoterryView_ui:create(owner, viewType, paramTable)
	local ret = GoldDigTreasureLoterryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GoldDigTreasureLotteryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldDigTreasureLoterryView_ui:initLang()
	LabelSmoker:setText(self.m_btnLvUpLabel, "9461199")
	ButtonSmoker:setText(self.m_OpenLvUp, "4200154")
	ButtonSmoker:setText(self.m_HoeMaxButton, "121987")
end

function GoldDigTreasureLoterryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldDigTreasureLoterryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldDigTreasureLoterryView_ui:onClickRewardPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPreview", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onBtnOpenLvUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOpenLvUp", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onLotteryBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn1", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onLotteryBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLotteryBtn2", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onControlButton28(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton28", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onBtnLvUpClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLvUpClose", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onHoeLvUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHoeLvUpClick", pSender, event)
end

function GoldDigTreasureLoterryView_ui:onHoeMaxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHoeMaxClick", pSender, event)
end

return GoldDigTreasureLoterryView_ui

